import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/export.dart';
import '../../core/icons.dart';
import '../../core/links.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/providers.dart';
import '../../models/habit.dart';
import '../../services/analytics.dart';
import '../../services/premium_service.dart';
import '../../services/review_service.dart';
import '../../services/share_service.dart';
import '../../services/support_service.dart';
import '../../widgets/ui.dart';
import '../premium/paywall_screen.dart';
import 'settings_pages.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  String _version = '';
  final _exportKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    Analytics.instance.screen('settings');
    SupportService.versionLabel().then((v) {
      if (mounted) setState(() => _version = v);
    });
  }

  void _push(Widget page) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));

  void _paywall(String source) => Navigator.of(context).push(MaterialPageRoute(fullscreenDialog: true, builder: (_) => PaywallScreen(source: source)));

  Future<void> _theme() async {
    final s = S.of(context);
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => Consumer(builder: (ctx, ref, _) {
        final current = ref.watch(settingsProvider).accent, pro = ref.watch(isPremiumProvider);
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(ctx).padding.bottom),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const SheetGrab(),
            Text(s.t('theme'), style: PixiText.title()),
            const SizedBox(height: 14),
            for (var i = 0; i < PixiColors.accents.length; i++)
              PCard(
                radius: 18,
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                onTap: () {
                  if (i > 0 && !pro) {
                    Navigator.of(ctx).pop();
                    _paywall('theme');
                    return;
                  }
                  ref.read(appProvider.notifier).updateSettings((x) => x.copyWith(accent: i));
                },
                child: Row(children: [
                  Container(width: 26, height: 26, decoration: BoxDecoration(color: PixiColors.accents[i], shape: BoxShape.circle)),
                  const SizedBox(width: 12),
                  Expanded(child: Text(s.t(PixiColors.accentNames[i]), style: PixiText.w(15.5, 600))),
                  if (i == current)
                    PixiIcon('check', size: 19, stroke: 2.6, color: PixiColors.accents[i])
                  else if (i > 0 && !pro)
                    PixiIcon('lock', size: 17, color: PixiColors.faint),
                ]),
              ),
          ]),
        );
      }),
    );
  }

  Future<void> _export() async {
    final s = S.of(context);
    final kind = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(ctx).padding.bottom),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SheetGrab(),
          Text(s.t('export_data'), style: PixiText.title()),
          const SizedBox(height: 14),
          for (final k in const ['csv', 'json'])
            PCard(
              radius: 18,
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.fromLTRB(16, 13, 14, 13),
              onTap: () => Navigator.of(ctx).pop(k),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(s.t('export_$k'), style: PixiText.w(15.5, 600)),
                    Text(s.t('export_${k}_sub'), style: PixiText.label()),
                  ]),
                ),
                PixiIcon('fwd', size: 15, stroke: 2.2, color: PixiColors.faint),
              ]),
            ),
        ]),
      ),
    );
    if (kind == null || !mounted) return;
    final data = ref.read(appProvider);
    try {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/pixi_export.$kind');
      await file.writeAsString(kind == 'csv' ? exportCsv(data) : const JsonEncoder.withIndent('  ').convert(data.toJson()), flush: true);
      Analytics.instance.track('data_exported', {'kind': kind});
      await ShareService.shareFile(file.path, mimeType: kind == 'csv' ? 'text/csv' : 'application/json', origin: _exportKey.currentContext);
    } catch (e) {
      debugPrint('Export failed: $e');
      if (mounted) showPixiSnack(context, s.t('export_failed'));
    }
  }

  Future<void> _import() async {
    final s = S.of(context);
    AppData? data;
    try {
      final res = await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: const ['json']);
      final path = res?.files.single.path;
      if (path == null) return;
      final raw = jsonDecode(await File(path).readAsString()) as Map<String, dynamic>;
      if (raw['habits'] is! List) throw const FormatException('not a Pixi backup');
      data = AppData.fromJson(raw);
    } catch (e) {
      debugPrint('Import failed: $e');
      if (mounted) showPixiSnack(context, s.t('import_failed'));
      return;
    }
    if (!mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.t('import_title'), style: PixiText.title(size: 18)),
        content: Text(s.t('import_body', {'n': '${data!.habits.length}'}), style: PixiText.label(size: 14.5)),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(s.t('cancel'), style: PixiText.w(15, 700, color: PixiColors.muted))),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text(s.t('import_go'), style: PixiText.w(15, 700))),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    ref.read(appProvider.notifier).importData(data);
    Analytics.instance.track('data_imported');
    showPixiSnack(context, s.t('import_done'));
  }

  Future<void> _restore() async {
    final s = S.of(context);
    final ok = await PremiumService.instance.restore();
    Analytics.instance.track('restore_tapped', {'restored': ok});
    if (!mounted) return;
    if (ok) ref.read(appProvider.notifier).updateSettings((x) => x.copyWith(premium: true));
    showPixiSnack(context, s.t(ok ? 'restore_ok' : 'restore_none'));
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context), data = ref.watch(appProvider), set = data.settings, accent = ref.watch(accentProvider);
    final reminders = data.active.where((h) => h.reminders.isNotEmpty).length + (set.checkIn ? 1 : 0);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          TopBar(title: s.t('settings')),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(16, 6, 16, 24 + MediaQuery.of(context).padding.bottom),
              children: [
                if (!set.premium)
                  GestureDetector(
                    onTap: () => _paywall('settings'),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(18, 16, 14, 16),
                      decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(24)),
                      child: Row(children: [
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('Pixi Pro', style: PixiText.w(19, 800, color: Colors.white)),
                            const SizedBox(height: 2),
                            Text(s.t('pro_banner'), style: PixiText.w(13, 500, color: Colors.white.withValues(alpha: .94), height: 1.25)),
                          ]),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          height: 40,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                          alignment: Alignment.center,
                          child: Text(s.t('see_plans'), style: PixiText.w(14, 700, color: PixiLight.ink)),
                        ),
                      ]),
                    ),
                  )
                else
                  PCard(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                    child: Row(children: [
                      IconTile('star', color: accent, ground: accent.tint(.15)),
                      const SizedBox(width: 12),
                      Expanded(child: Text(s.t('pro_active'), style: PixiText.w(15.5, 600))),
                    ]),
                  ),
                _Group([
                  _Row('palette', s.t('theme'), onTap: _theme, trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    for (var i = 0; i < PixiColors.accents.length; i++)
                      Container(
                        width: 14,
                        height: 14,
                        margin: const EdgeInsets.only(left: 4),
                        decoration: BoxDecoration(
                          color: PixiColors.accents[i],
                          shape: BoxShape.circle,
                          boxShadow: i == set.accent ? [BoxShadow(color: PixiColors.accents[i], spreadRadius: 2.5), BoxShadow(color: PixiColors.card, spreadRadius: 1.5)] : null,
                        ),
                      ),
                  ])),
                  _Row('moon', s.t('look'), value: s.t('look_${set.look}'), onTap: () {
                    final next = (set.look + 1) % 3;
                    ref.read(appProvider.notifier).updateSettings((x) => x.copyWith(look: next));
                    Analytics.instance.track('appearance_changed', {'look': const ['auto', 'light', 'dark'][next]});
                  }),
                  _Row('cal', s.t('week_starts'), value: s.weekdaysLong[set.weekStart - 1], onTap: () {
                    ref.read(appProvider.notifier).updateSettings((x) => x.copyWith(weekStart: x.weekStart == 1 ? 7 : 1));
                  }),
                ]),
                _Group([
                  _Row('bell', s.t('reminders'), value: reminders == 0 ? s.t('off') : s.t('n_active', {'n': '$reminders'}), onTap: () => _push(const RemindersPage())),
                  _Row('list', s.t('reorder'), onTap: () => _push(const ReorderPage())),
                  _Row('grid', s.t('categories'), value: data.categories.isEmpty ? '' : '${data.categories.length}', onTap: () => _push(const CategoriesPage())),
                  _Row('archive', s.t('archive_title'), value: data.archived.isEmpty ? '' : s.n('habits', data.archived.length), onTap: () => _push(const ArchivePage())),
                ]),
                _Group([
                  _Row('share', s.t('export_data'), key: _exportKey, onTap: _export),
                  _Row('import', s.t('import_data'), onTap: _import),
                ]),
                _Group([
                  _Row('pen', s.t('send_feedback'), onTap: () => SupportService.sendFeedback()),
                  _Row('star', s.t('rate_pixi'), onTap: ReviewService.openStore),
                  _Row('repeat', s.t('restore'), onTap: _restore),
                  _Row('shield', s.t('privacy'), onTap: () => launchUrl(Uri.parse(Links.privacy), mode: LaunchMode.externalApplication)),
                  _Row('book', s.t('terms'), onTap: () => launchUrl(Uri.parse(Links.terms), mode: LaunchMode.externalApplication)),
                  _Row('book', s.t('licenses'), onTap: () => showLicensePage(context: context, applicationName: 'Pixi')),
                ]),
                if (kDebugMode)
                  _Group([
                    _Row('spark', 'Debug: Pro', trailing: PToggle(value: set.premium, color: accent, onChanged: (v) => ref.read(appProvider.notifier).updateSettings((x) => x.copyWith(premium: v)))),
                  ]),
                Padding(
                  padding: const EdgeInsets.only(top: 18),
                  child: Text(_version.isEmpty ? 'Pixi' : 'Pixi $_version', textAlign: TextAlign.center, style: PixiText.label(size: 12.5, color: PixiColors.faint)),
                ),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group(this.rows);
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => PCard(
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        child: Column(children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: PixiColors.line),
            rows[i],
          ],
        ]),
      );
}

class _Row extends StatelessWidget {
  const _Row(this.icon, this.label, {super.key, this.value = '', this.onTap, this.trailing});
  final String icon, label, value;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          height: 52,
          child: Row(children: [
            IconTile(icon),
            const SizedBox(width: 12),
            Expanded(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.w(15.5, 600))),
            if (value.isNotEmpty) Text(value, style: PixiText.w(14.5, 600, color: PixiColors.muted)),
            if (trailing != null) trailing!,
            if (onTap != null && trailing is! PToggle) ...[const SizedBox(width: 6), PixiIcon('fwd', size: 15, stroke: 2.2, color: PixiColors.faint)],
          ]),
        ),
      );
}

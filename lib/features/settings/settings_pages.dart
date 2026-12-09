import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/icons.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/providers.dart';
import '../../models/habit.dart';
import '../../services/notification_service.dart';
import '../../widgets/reminder_editor.dart';
import '../../widgets/ui.dart';

class _Page extends StatelessWidget {
  const _Page({required this.title, required this.children, this.empty});
  final String title;
  final List<Widget> children;
  final String? empty;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            TopBar(title: title),
            Expanded(
              child: children.isEmpty && empty != null
                  ? Center(child: Padding(padding: const EdgeInsets.fromLTRB(40, 0, 40, 80), child: Text(empty!, textAlign: TextAlign.center, style: PixiText.label(size: 15))))
                  : ListView(padding: EdgeInsets.fromLTRB(16, 6, 16, 24 + MediaQuery.of(context).padding.bottom), children: children),
            ),
          ]),
        ),
      );
}

class _HabitRow extends StatelessWidget {
  const _HabitRow(this.h, {this.sub, this.trailing = const []});
  final Habit h;
  final String? sub;
  final List<Widget> trailing;

  @override
  Widget build(BuildContext context) {
    final c = Color(h.color);
    return PCard(
      radius: 18,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Row(children: [
        IconTile(h.icon, color: c, ground: c.tint(.15)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(h.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.w(15.5, 600)),
            if (sub != null) Text(sub!, maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.label(size: 12.5)),
          ]),
        ),
        ...trailing,
      ]),
    );
  }
}

/// The daily check-in, and every habit with its reminders.
class RemindersPage extends ConsumerStatefulWidget {
  const RemindersPage({super.key});

  @override
  ConsumerState<RemindersPage> createState() => _RemindersPageState();
}

class _RemindersPageState extends ConsumerState<RemindersPage> {
  final _text = TextEditingController();
  bool _filled = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _toggleCheckIn(bool on) async {
    final s = S.of(context);
    if (on && !await NotificationService.instance.requestPermission()) {
      if (mounted) showPixiSnack(context, s.t('notif_denied'));
      return;
    }
    ref.read(appProvider.notifier).updateSettings((x) => x.copyWith(checkIn: on));
  }

  Future<void> _pickCheckInTime(Settings set, Color accent) async {
    final edit = await ReminderSheet.show(context, reminder: Reminder(hour: set.checkInHour, minute: set.checkInMinute), color: accent, title: S.of(context).t('checkin'), showDays: false);
    final r = edit?.reminder;
    if (r != null) ref.read(appProvider.notifier).updateSettings((x) => x.copyWith(checkInHour: r.hour, checkInMinute: r.minute));
  }

  void _openHabit(Habit habit) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      barrierColor: PixiColors.ink.withValues(alpha: .18),
      builder: (ctx) => Consumer(builder: (ctx, ref, _) {
        final h = ref.watch(appProvider).habits.where((x) => x.id == habit.id).firstOrNull ?? habit;
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(ctx).padding.bottom),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const SheetGrab(),
            Text(h.name, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.title()),
            const SizedBox(height: 14),
            RemindersEditor(
              reminders: h.reminders,
              color: Color(h.color),
              defaultDays: h.reminderDays,
              quietHint: !h.quit,
              onChanged: (list) => ref.read(appProvider.notifier).updateHabit(h.copyWith(reminders: list)),
            ),
          ]),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context), habits = ref.watch(habitsProvider), set = ref.watch(settingsProvider), accent = ref.watch(accentProvider);
    if (!_filled) {
      // the default text can be edited like one's own
      _text.text = set.checkInText.isEmpty ? s.t('checkin_default') : set.checkInText;
      _filled = true;
    }
    return _Page(title: s.t('reminders'), children: [
      PCard(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            IconTile('clock', color: accent, ground: accent.tint(.15), iconSize: 19),
            const SizedBox(width: 12),
            Expanded(child: Text(s.t('checkin'), maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.w(15.5, 600))),
            PToggle(value: set.checkIn, color: accent, onChanged: _toggleCheckIn),
          ]),
          Padding(padding: const EdgeInsets.fromLTRB(2, 9, 2, 0), child: Text(s.t('checkin_sub'), style: PixiText.label())),
          if (set.checkIn) ...[
            const Padding(padding: EdgeInsets.only(top: 12), child: Divider(height: 1, thickness: 1, color: PixiColors.line)),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _pickCheckInTime(set, accent),
              child: SizedBox(
                height: 48,
                child: Row(children: [
                  const SizedBox(width: 2),
                  Expanded(child: Text(s.t('checkin_time'), style: PixiText.w(15.5, 600))),
                  Text(s.time(set.checkInHour, set.checkInMinute), style: PixiText.w(15.5, 700)),
                  const SizedBox(width: 6),
                  const PixiIcon('fwd', size: 15, stroke: 2.2, color: PixiColors.faint),
                ]),
              ),
            ),
            Container(
              decoration: BoxDecoration(color: PixiColors.soft, borderRadius: BorderRadius.circular(16)),
              padding: const EdgeInsets.fromLTRB(14, 11, 12, 11),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Padding(padding: EdgeInsets.only(top: 1), child: PixiIcon('pen', size: 17, stroke: 1.7, color: PixiColors.muted)),
                const SizedBox(width: 9),
                Expanded(
                  child: TextField(
                    controller: _text,
                    minLines: 1,
                    maxLines: 3,
                    textCapitalization: TextCapitalization.sentences,
                    inputFormatters: [LengthLimitingTextInputFormatter(110)],
                    // the default text is not stored, so it follows the language
                    onChanged: (v) => ref.read(appProvider.notifier).updateSettings((x) => x.copyWith(checkInText: v.trim() == s.t('checkin_default') ? '' : v.trim())),
                    style: PixiText.w(14.5, 500, height: 1.3),
                    decoration: InputDecoration(isCollapsed: true, border: InputBorder.none, hintText: s.t('checkin_text_hint'), hintStyle: PixiText.w(14.5, 500, color: PixiColors.muted, height: 1.3)),
                  ),
                ),
              ]),
            ),
          ],
        ]),
      ),
      if (habits.isNotEmpty) CapsLabel(s.t('rem_per_habit')),
      for (final h in habits)
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _openHabit(h),
          child: _HabitRow(h, sub: s.rhythm(h), trailing: [
            const SizedBox(width: 8),
            Text(
              h.reminders.isEmpty ? s.t('off') : h.reminders.map((r) => s.time(r.hour, r.minute)).join(', '),
              style: PixiText.w(15, 700, color: h.reminders.isEmpty ? PixiColors.muted : PixiColors.ink),
            ),
            const SizedBox(width: 6),
            const PixiIcon('fwd', size: 15, stroke: 2.2, color: PixiColors.faint),
          ]),
        ),
    ]);
  }
}

class ReorderPage extends ConsumerWidget {
  const ReorderPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context), habits = ref.watch(habitsProvider);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          TopBar(title: s.t('reorder')),
          Expanded(
            child: ReorderableListView.builder(
              padding: EdgeInsets.fromLTRB(16, 6, 16, 24 + MediaQuery.of(context).padding.bottom),
              buildDefaultDragHandles: false,
              proxyDecorator: (child, _, __) => Material(color: Colors.transparent, child: child),
              itemCount: habits.length,
              onReorderItem: ref.read(appProvider.notifier).reorder,
              itemBuilder: (context, i) => ReorderableDelayedDragStartListener(
                key: ValueKey(habits[i].id),
                index: i,
                child: _HabitRow(habits[i], trailing: [
                  ReorderableDragStartListener(index: i, child: const Padding(padding: EdgeInsets.all(8), child: PixiIcon('list', size: 20, color: PixiColors.faint))),
                ]),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class ArchivePage extends ConsumerWidget {
  const ArchivePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context), data = ref.watch(appProvider), notifier = ref.read(appProvider.notifier);
    return _Page(title: s.t('archive_title'), empty: s.t('archive_empty'), children: [
      for (final h in data.archived)
        _HabitRow(h, sub: s.n('days_done_n', data.doneOf(h.id).length), trailing: [
          _TextBtn(s.t('restore_habit'), onTap: () {
            if (!notifier.canAddHabit) {
              showPixiSnack(context, s.t('limit_snack'));
              return;
            }
            notifier.archive(h.id, false);
          }),
          _TextBtn(s.t('delete'), color: PixiColors.danger, onTap: () => notifier.deleteHabit(h.id)),
        ]),
    ]);
  }
}

class CategoriesPage extends ConsumerWidget {
  const CategoriesPage({super.key});

  Future<void> _rename(BuildContext context, WidgetRef ref, String cat) async {
    final s = S.of(context), ctrl = TextEditingController(text: cat);
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.t('rename'), style: PixiText.title(size: 18)),
        content: TextField(controller: ctrl, autofocus: true, maxLength: 18, style: PixiText.w(16, 600), decoration: const InputDecoration(counterText: '')),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(s.t('cancel'), style: PixiText.w(15, 700, color: PixiColors.muted))),
          TextButton(onPressed: () => Navigator.of(ctx).pop(ctrl.text.trim()), child: Text(s.t('save'), style: PixiText.w(15, 700))),
        ],
      ),
    );
    if (name != null && name.isNotEmpty && name != cat) ref.read(appProvider.notifier).renameCategory(cat, name);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context), data = ref.watch(appProvider);
    return _Page(title: s.t('categories'), empty: s.t('categories_empty'), children: [
      for (final c in data.categories)
        PCard(
          radius: 18,
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(c, style: PixiText.w(15.5, 600)),
                Text(s.n('habits', data.active.where((h) => h.category == c).length), style: PixiText.label(size: 12.5)),
              ]),
            ),
            _TextBtn(s.t('rename'), onTap: () => _rename(context, ref, c)),
            _TextBtn(s.t('remove'), color: PixiColors.danger, onTap: () => ref.read(appProvider.notifier).renameCategory(c, '')),
          ]),
        ),
    ]);
  }
}

class _TextBtn extends StatelessWidget {
  const _TextBtn(this.label, {required this.onTap, this.color = PixiColors.ink});
  final String label;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10), child: Text(label, style: PixiText.w(14, 700, color: color))),
      );
}

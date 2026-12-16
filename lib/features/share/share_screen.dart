import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/icons.dart';
import '../../core/stats.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/providers.dart';
import '../../models/habit.dart';
import '../../services/analytics.dart';
import '../../services/share_service.dart';
import '../../widgets/ui.dart';
import '../../widgets/year_mosaic.dart';
import 'review_entry.dart';

/// The year of a habit as a picture: story, square or poster.
class ShareScreen extends ConsumerStatefulWidget {
  const ShareScreen({super.key, required this.habitId});
  final String habitId;

  @override
  ConsumerState<ShareScreen> createState() => _ShareScreenState();
}

class _ShareScreenState extends ConsumerState<ShareScreen> {
  final _key = GlobalKey(), _shareKey = GlobalKey();
  int _format = 1; // 0 story, 1 square, 2 poster
  bool _busy = false;

  static const _sizes = [Size(360, 640), Size(360, 360), Size(360, 450)];

  @override
  void initState() {
    super.initState();
    Analytics.instance.screen('share');
  }

  Future<void> _run(bool save) async {
    if (_busy) return;
    setState(() => _busy = true);
    final s = S.of(context), name = ref.read(appProvider).habits.firstWhere((h) => h.id == widget.habitId).name;
    Analytics.instance.track('year_shared', {'how': save ? 'save' : 'share', 'format': const ['story', 'square', 'poster'][_format]});
    final bytes = await ShareService.capture(_key);
    var ok = bytes != null;
    if (bytes != null) {
      ok = save ? await ShareService.saveToPhotos(bytes) : await ShareService.sharePng(bytes, fileName: 'pixi_$name.png', origin: _shareKey.currentContext);
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) {
      showPixiSnack(context, s.t(save ? 'save_failed' : 'share_failed'));
    } else if (save) {
      showPixiSnack(context, s.t('saved_to_photos'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context), data = ref.watch(appProvider), today = ref.watch(todayProvider);
    final Habit? h = data.habits.where((x) => x.id == widget.habitId).firstOrNull;
    if (h == null) return const Scaffold(body: SizedBox.shrink());
    final c = Color(h.color), numbers = data.settings.shareNumbers, size = _sizes[_format];

    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          TopBar(title: s.t('share_title'), close: true),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 6, 22, 0),
              child: FittedBox(
                child: Container(
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(28), boxShadow: kCardShadow),
                  clipBehavior: Clip.antiAlias,
                  child: RepaintBoundary(
                    key: _key,
                    child: YearPoster(habit: h, done: data.doneOf(h.id), levels: data.levelsOf(h.id), today: today, size: size, numbers: numbers),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 14, 22, 0),
            child: Seg(options: [s.t('fmt_story'), s.t('fmt_square'), s.t('fmt_poster')], index: _format, onChanged: (i) => setState(() => _format = i)),
          ),
          PCard(
            margin: const EdgeInsets.fromLTRB(22, 10, 22, 0),
            radius: 18,
            padding: const EdgeInsets.fromLTRB(16, 10, 14, 10),
            child: Row(children: [
              Expanded(child: Text(s.t('show_numbers'), style: PixiText.w(15, 600))),
              PToggle(value: numbers, color: c, onChanged: (v) => ref.read(appProvider.notifier).updateSettings((x) => x.copyWith(shareNumbers: v))),
            ]),
          ),
          // the whole year of all habits as a story
          ReviewEntry(year: today.year, compact: true, margin: const EdgeInsets.fromLTRB(22, 10, 22, 0)),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 12, 22, 12),
            child: Row(children: [
              Expanded(child: PrimaryBtn(label: s.t('save_image'), color: c, ghost: true, icon: 'image', onTap: _busy ? null : () => _run(true))),
              const SizedBox(width: 10),
              Expanded(child: PrimaryBtn(key: _shareKey, label: s.t('share'), color: c, icon: 'share', onTap: _busy ? null : () => _run(false))),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// The picture itself. Laid out at a fixed logical size and captured at 3x.
class YearPoster extends StatelessWidget {
  const YearPoster({super.key, required this.habit, required this.done, this.levels = const {}, required this.today, required this.size, this.numbers = true});

  final Habit habit;
  final Set<String> done;

  /// Light (1) and medium (2) days by their key, for the shades.
  final Map<String, int> levels;
  final DateTime today;
  final Size size;
  final bool numbers;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context), c = Color(habit.color), ground = c.tint(.16, Colors.white), year = today.year;
    final all = habitStats(habit, done, today: today), yearly = habitStats(habit, done, today: today, year: year);
    final tall = size.height > 500, square = size.height < 400;
    final circle = square ? 232.0 : (tall ? 312.0 : 262.0);
    return Container(
      width: size.width,
      height: size.height,
      color: ground,
      padding: EdgeInsets.fromLTRB(18, tall ? 34 : (square ? 14 : 18), 18, tall ? 30 : (square ? 10 : 16)),
      child: Column(children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(habit.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.w(tall ? 25 : 21, 700, color: PixiLight.ink, spacing: -.2)),
              Text(s.t('my_year', {'year': '$year'}), style: PixiText.label(size: 13, color: PixiLight.muted)),
            ]),
          ),
          Padding(padding: const EdgeInsets.only(top: 3), child: Text('pixi', style: PixiText.w(14, 800, color: PixiLight.ink, spacing: -.3))),
        ]),
        const Spacer(),
        YearMosaic.poster(
          year: year,
          states: yearStates(habit, done, year, today: today),
          strength: yearStrength(done, levels, year),
          color: c,
          months: s.monthsUpper,
          size: circle,
          numbers: false,
          ground: ground,
          core: ground,
          center: numbers
              ? Column(mainAxisSize: MainAxisSize.min, children: [
                  Text('${yearly.total}', style: PixiText.heavy(square ? 24 : 27, color: PixiLight.ink)),
                  Text(s.n('unit_days', yearly.total), style: PixiText.label(size: 11.5, color: PixiLight.muted)),
                ])
              : PixiIcon(habit.icon, size: 30, stroke: 1.7, color: c),
        ),
        const Spacer(),
        if (numbers && !square)
          Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            _Num('${all.current}', s.t('current_streak')),
            _Num('${all.best}', s.t('best_streak_l')),
            _Num('${(yearly.rate * 100).round()}%', s.t('completed_l')),
          ]),
      ]),
    );
  }
}

class _Num extends StatelessWidget {
  const _Num(this.value, this.label);
  final String value, label;

  @override
  Widget build(BuildContext context) => Column(mainAxisSize: MainAxisSize.min, children: [
        Text(value, style: PixiText.heavy(21, color: PixiLight.ink)),
        const SizedBox(height: 2),
        Text(label, style: PixiText.label(size: 11.5, color: PixiLight.muted)),
      ]);
}

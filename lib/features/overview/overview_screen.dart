import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/icons.dart';
import '../../core/stats.dart';
import '../../core/stats_more.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/providers.dart';
import '../../models/habit.dart';
import '../../services/analytics.dart';
import '../../widgets/level_picker.dart';
import '../../widgets/ui.dart';
import '../../widgets/year_mosaic.dart';
import '../share/review_cards.dart' show groupDigits;
import '../share/review_entry.dart';
import 'month_curve.dart';

/// Statistics: all habits together or one habit, year by year. The year
/// circle in the middle, four numbers, the way into the year in review, the
/// months as a curve, the weekdays as bars.
class OverviewScreen extends ConsumerStatefulWidget {
  const OverviewScreen({super.key, this.habitId});

  /// Habit to open on; without one the screen opens on all habits.
  final String? habitId;

  @override
  ConsumerState<OverviewScreen> createState() => _OverviewScreenState();
}

class _OverviewScreenState extends ConsumerState<OverviewScreen> {
  int? _year;
  late String? _habit = widget.habitId;
  final _scroll = ScrollController();
  final _chipKeys = <String, GlobalKey>{};

  @override
  void initState() {
    super.initState();
    Analytics.instance.screen('overview');
    // opened for one habit: its chip may lie outside the row
    if (widget.habitId != null) WidgetsBinding.instance.addPostFrameCallback((_) => _showChip(widget.habitId));
  }

  void _showChip(String? id, {Duration duration = Duration.zero}) {
    final ctx = _chipKeys[id ?? '']?.currentContext;
    if (ctx != null && ctx.mounted) Scrollable.ensureVisible(ctx, duration: duration, alignment: .5);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// [id] null is "all habits".
  void _select(String? id, {bool toTop = false}) {
    if (id == _habit) return;
    HapticFeedback.selectionClick();
    setState(() => _habit = id);
    if (toTop && _scroll.hasClients) _scroll.animateTo(0, duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
    WidgetsBinding.instance.addPostFrameCallback((_) => _showChip(id, duration: const Duration(milliseconds: 220)));
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context), data = ref.watch(appProvider), today = ref.watch(todayProvider), accent = ref.watch(accentProvider);
    final habits = data.active, years = dataYears(data, today);
    final year = years.contains(_year) ? _year! : today.year, end = yearEnd(year, today), running = year == today.year;
    final Habit? sel = habits.where((h) => h.id == _habit).firstOrNull;
    final color = sel == null ? accent : PixiColors.hue(sel.color);
    final pill = years.length > 1 ? 116.0 : 82.0;

    // ---------- the numbers of what is chosen ----------
    final List<_TileData> tiles;
    final List<int> months;
    final List<double?> monthRate;
    final List<double> wdRate;
    final List<bool> wdPlanned;
    final Widget circle;
    final List<Color> shades;
    AllYear? all;
    if (sel == null) {
      final a = all = allYear(data, year, today: end), streak = activeStreak(data, end, endIsToday: running);
      shades = [accent.tint(.3, PixiColors.paper), accent.tint(.52, PixiColors.paper), accent.tint(.76, PixiColors.paper), accent];
      tiles = [
        _TileData(groupDigits(a.checkins, de: s.isDe), s.t('checkins')),
        _TileData('${(a.rate * 100).round()}%', s.t('completed')),
        _TileData('${streak.current}', s.t(running ? 'st_current' : 'st_year_end'), unit: s.n('unit_days', streak.current)),
        _TileData('${streak.best}', s.t('best_streak'), unit: s.n('unit_days', streak.best)),
      ];
      months = a.months;
      monthRate = a.monthRate;
      wdRate = a.weekdayRate;
      wdPlanned = a.weekdayPlanned;
      circle = YearMosaic.poster(
        year: year,
        states: a.levels,
        color: accent,
        levels: shades,
        months: s.monthsUpper,
        size: 226,
        r0: 36,
        numbers: false,
        ground: PixiColors.paper,
        center: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('$year', style: PixiText.serif(23)),
          const SizedBox(height: 1),
          Text(s.t('all_habits'), style: PixiText.label(size: 11)),
        ]),
      );
    } else {
      final done = data.doneOf(sel.id), st = habitStats(sel, done, today: end, year: year);
      final unit = sel.quit || sel.period == GoalPeriod.day ? 'unit_days' : (sel.period == GoalPeriod.week ? 'unit_weeks' : 'unit_months');
      shades = [for (var l = 1; l <= 3; l++) levelShade(color, l, PixiColors.paper)];
      tiles = [
        _TileData('${st.total}', s.t(sel.quit ? 'quit_days_total' : 'days_done')),
        _TileData('${(st.rate * 100).round()}%', s.t('completed')),
        _TileData('${st.current}', s.t(running ? 'st_current' : 'st_year_end'), unit: s.n(unit, st.current)),
        _TileData('${st.best}', s.t('best_streak'), unit: s.n(unit, st.best)),
      ];
      months = monthCounts(done, year);
      monthRate = monthRates(sel, done, year, today: end);
      wdRate = [for (var i = 0; i < 7; i++) st.weekdayPoss[i] == 0 ? 0 : st.weekdayDone[i] / st.weekdayPoss[i]];
      wdPlanned = [for (var i = 0; i < 7; i++) st.weekdayPoss[i] > 0];
      circle = YearMosaic.poster(
        year: year,
        states: yearStates(sel, done, year, today: end),
        strength: yearStrength(done, data.levelsOf(sel.id), year),
        color: color,
        months: s.monthsUpper,
        size: 226,
        r0: 36,
        numbers: false,
        ground: PixiColors.paper,
        center: Column(mainAxisSize: MainAxisSize.min, children: [
          PixiIcon(sel.icon, size: 21, stroke: 1.8, color: color),
          const SizedBox(height: 3),
          Text('$year', style: PixiText.serif(19)),
        ]),
      );
    }

    String readout(int m) {
      final count = sel == null ? s.n('st_checks', months[m]) : s.n('days', months[m]), rate = monthRate[m];
      return rate == null ? count : '$count, ${(rate * 100).round()}%';
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          TopBar(
            title: s.t('st_title'),
            leading: Row(mainAxisSize: MainAxisSize.min, children: [RoundBtn('back', stroke: 2.2, onTap: () => Navigator.of(context).maybePop()), SizedBox(width: pill - 40)]),
            trailing: _YearPill(year: year, years: years, width: pill, onChanged: (y) => setState(() => _year = y)),
          ),
          if (habits.isEmpty)
            Expanded(child: Center(child: Padding(padding: const EdgeInsets.all(40), child: Text(s.t('no_habits'), textAlign: TextAlign.center, style: PixiText.label(size: 15)))))
          else
            Expanded(
              child: ListView(
                controller: _scroll,
                padding: EdgeInsets.only(top: 6, bottom: 24 + MediaQuery.of(context).padding.bottom),
                children: [
                  // ---------- which habit ----------
                  SizedBox(
                    height: 44,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                      children: [
                        _Chip(key: _chipKeys.putIfAbsent('', GlobalKey.new), label: s.t('st_all'), color: PixiColors.ink, selected: sel == null, onTap: () => _select(null)),
                        for (final h in habits)
                          _Chip(key: _chipKeys.putIfAbsent(h.id, GlobalKey.new), label: h.name, icon: h.icon, color: PixiColors.hue(h.color), selected: sel?.id == h.id, onTap: () => _select(h.id)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  // ---------- the year ----------
                  Center(child: circle),
                  // a quit habit has no strength levels to explain
                  if (sel == null || !sel.quit) Padding(padding: const EdgeInsets.only(top: 6), child: Center(child: _Legend(shades: shades))) else const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                    child: Column(children: [
                      Row(children: [Expanded(child: _Tile(tiles[0])), const SizedBox(width: 10), Expanded(child: _Tile(tiles[1]))]),
                      const SizedBox(height: 10),
                      Row(children: [Expanded(child: _Tile(tiles[2])), const SizedBox(width: 10), Expanded(child: _Tile(tiles[3]))]),
                    ]),
                  ),
                  ReviewEntry(year: year, margin: const EdgeInsets.fromLTRB(16, 10, 16, 0)),
                  // ---------- the months ----------
                  PCard(
                    margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                    child: MonthCurve(
                      title: s.t('st_per_month'),
                      values: months,
                      color: color,
                      initials: [for (final m in s.monthsShort) m.substring(0, 1)],
                      monthNames: s.monthsLong,
                      readout: readout,
                      lastMonth: running ? today.month - 1 : 11,
                      markMonth: running ? today.month - 1 : null,
                    ),
                  ),
                  // ---------- the weekdays ----------
                  if (wdRate.any((r) => r > 0)) _WeekdayCard(rate: wdRate, planned: wdPlanned, color: color, weekStart: data.settings.weekStart),
                  // ---------- how strongly (one habit) or every habit's share (all) ----------
                  if (sel != null)
                    _StrengthCard(counts: strengthCounts(data.doneOf(sel.id), data.levelsOf(sel.id), year), color: color)
                  else
                    PCard(
                      margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                      child: Column(children: [
                        Row(children: [
                          Expanded(child: Text(s.t('st_habits'), style: PixiText.w(15, 700))),
                          if (all != null && all.perfectDays > 0) Text(s.n('st_perfect', all.perfectDays), style: PixiText.label(size: 12.5)),
                        ]),
                        const SizedBox(height: 4),
                        for (final h in habits) _HabitRow(habit: h, rate: habitStats(h, data.doneOf(h.id), today: end, year: year).rate, onTap: () => _select(h.id, toTop: true)),
                      ]),
                    ),
                ],
              ),
            ),
        ]),
      ),
    );
  }
}

// -----------------------------------------------------------------------------

/// Year with arrows: back to older years that have data, forward up to this one.
class _YearPill extends StatelessWidget {
  const _YearPill({required this.year, required this.years, required this.width, required this.onChanged});
  final int year;

  /// Newest first.
  final List<int> years;
  final double width;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final many = years.length > 1, older = years.contains(year - 1), newer = years.contains(year + 1);
    Widget arrow(String icon, bool on, int to) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: on
              ? () {
                  HapticFeedback.selectionClick();
                  onChanged(to);
                }
              : null,
          child: SizedBox(width: 34, height: 40, child: Center(child: PixiIcon(icon, size: 15, stroke: 2.4, color: on ? PixiColors.ink : PixiColors.faint.withValues(alpha: .55)))),
        );
    return Container(
      width: width,
      height: 40,
      decoration: BoxDecoration(color: PixiColors.card, borderRadius: BorderRadius.circular(20), boxShadow: kCardShadow),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        if (many) arrow('back', older, year - 1),
        Text('$year', style: PixiText.w(14, 700)),
        if (many) arrow('fwd', newer, year + 1),
      ]),
    );
  }
}

/// One entry of the switcher: "All", or a habit as its icon. The chosen one
/// opens up, takes its colour and shows its name.
class _Chip extends StatelessWidget {
  const _Chip({super.key, required this.label, required this.color, required this.selected, required this.onTap, this.icon});
  final String label;
  final String? icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  Color get _on => color == PixiColors.ink ? PixiColors.onInk : Colors.white;

  @override
  Widget build(BuildContext context) {
    final text = icon == null || selected;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 40,
          constraints: const BoxConstraints(minWidth: 40, maxWidth: 190),
          padding: EdgeInsets.symmetric(horizontal: text ? (icon == null ? 17 : 13) : 0),
          decoration: BoxDecoration(color: selected ? color : PixiColors.card, borderRadius: BorderRadius.circular(20), boxShadow: selected ? null : kCardShadow),
          child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
            if (icon != null) PixiIcon(icon!, size: 19, stroke: 1.9, color: selected ? _on : color),
            if (icon != null && text) const SizedBox(width: 7),
            if (text) Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.w(14, 700, color: selected ? _on : PixiColors.ink))),
          ]),
        ),
      ),
    );
  }
}

/// "Less ▢▢▢ More" under the circle.
class _Legend extends StatelessWidget {
  const _Legend({required this.shades});
  final List<Color> shades;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context), style = PixiText.label(size: 12);
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Text(s.t('less'), style: style),
      const SizedBox(width: 7),
      for (final c in shades) Container(width: 11, height: 11, margin: const EdgeInsets.symmetric(horizontal: 1.5), decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(3.5))),
      const SizedBox(width: 7),
      Text(s.t('more'), style: style),
    ]);
  }
}

class _TileData {
  const _TileData(this.value, this.label, {this.unit});
  final String value, label;

  /// Small, after the number: "days", "weeks".
  final String? unit;
}

class _Tile extends StatelessWidget {
  const _Tile(this.d);
  final _TileData d;

  @override
  Widget build(BuildContext context) => PCard(
        radius: 20,
        padding: const EdgeInsets.fromLTRB(15, 12, 10, 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
              Text(d.value, style: PixiText.heavy(25)),
              if (d.unit != null) ...[const SizedBox(width: 5), Text(d.unit!, style: PixiText.w(13, 700, color: PixiColors.inkSoft))],
            ]),
          ),
          const SizedBox(height: 3),
          Text(d.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.label(size: 12.5)),
        ]),
      );
}

/// Seven bars, the best weekday in full colour. A weekday the habit is not
/// planned for stays a flat stub.
class _WeekdayCard extends StatelessWidget {
  const _WeekdayCard({required this.rate, required this.planned, required this.color, required this.weekStart});

  /// Monday first.
  final List<double> rate;
  final List<bool> planned;
  final Color color;

  /// 1 Monday, 7 Sunday.
  final int weekStart;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    var bestDay = 0;
    for (var i = 1; i < 7; i++) {
      if (rate[i] > rate[bestDay]) bestDay = i;
    }
    final on = [for (var i = 0; i < 7; i++) if (planned[i]) rate[i]];
    final best = on.isEmpty ? 0.0 : on.reduce(max), low = on.isEmpty ? 0.0 : on.reduce(min);
    final order = [for (var k = 0; k < 7; k++) (weekStart - 1 + k) % 7];
    return PCard(
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(children: [
        Row(children: [
          Expanded(child: Text(s.t('by_weekday'), style: PixiText.w(15, 700))),
          Text(s.t('best_weekday', {'day': s.weekdaysLong[bestDay]}), style: PixiText.label(size: 12.5)),
        ]),
        const SizedBox(height: 8),
        SizedBox(
          height: 70,
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            for (final i in order)
              Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  width: 26,
                  height: !planned[i] ? 6 : (best <= low ? 30 : 10 + 38 * (rate[i] - low) / (best - low)),
                  decoration: BoxDecoration(color: !planned[i] ? PixiColors.neutral : (i == bestDay ? color : color.tint(.38)), borderRadius: BorderRadius.circular(planned[i] ? 9 : 3)),
                ),
                const SizedBox(height: 6),
                Text(s.weekdays1[i], style: PixiText.w(11.5, 700, color: PixiColors.muted)),
              ]),
          ]),
        ),
      ]),
    );
  }
}

/// How strongly the done days were done: light, medium, full as one bar.
/// Stays away while every day was a full one.
class _StrengthCard extends StatelessWidget {
  const _StrengthCard({required this.counts, required this.color});

  /// light, medium, full
  final List<int> counts;
  final Color color;

  /// Whole per cents that add up to 100.
  static List<int> _percents(List<int> counts) {
    final sum = counts.fold<int>(0, (a, b) => a + b);
    if (sum == 0) return [0, 0, 0];
    final raw = [for (final c in counts) c * 100 / sum], out = [for (final r in raw) r.floor()];
    final order = [0, 1, 2]..sort((a, b) => (raw[b] - out[b]).compareTo(raw[a] - out[a]));
    for (var k = 0; k < 100 - out.fold<int>(0, (a, b) => a + b); k++) {
      out[order[k % 3]]++;
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    if (counts[0] + counts[1] == 0) return const SizedBox.shrink();
    final s = S.of(context), pct = _percents(counts);
    return PCard(
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(s.t('st_strength'), style: PixiText.w(15, 700)),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(7),
          child: SizedBox(
            height: 14,
            child: Row(children: [
              for (var l = 0; l < 3; l++)
                if (counts[l] > 0) Expanded(flex: counts[l], child: Container(margin: EdgeInsets.only(left: l > 0 && counts.sublist(0, l).any((c) => c > 0) ? 2 : 0), color: levelShade(color, l + 1))),
            ]),
          ),
        ),
        const SizedBox(height: 10),
        Row(children: [
          for (var l = 0; l < 3; l++)
            Expanded(
              child: Row(children: [
                Container(width: 10, height: 10, decoration: BoxDecoration(color: levelShade(color, l + 1), borderRadius: BorderRadius.circular(3.5))),
                const SizedBox(width: 6),
                Flexible(child: Text(s.t('level_${l + 1}'), maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.label(size: 12.5))),
                const SizedBox(width: 5),
                Text('${pct[l]}%', style: PixiText.w(12.5, 700)),
              ]),
            ),
        ]),
      ]),
    );
  }
}

/// One habit in the list under "all habits": its share of planned days done.
/// A tap shows that habit's statistics.
class _HabitRow extends StatelessWidget {
  const _HabitRow({required this.habit, required this.rate, required this.onTap});
  final Habit habit;
  final double rate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = PixiColors.hue(habit.color);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: 34,
        child: Row(children: [
          Container(width: 10, height: 10, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
          const SizedBox(width: 10),
          SizedBox(width: 108, child: Text(habit.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.w(14, 600))),
          const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(value: rate, minHeight: 8, backgroundColor: PixiColors.soft, color: c, borderRadius: BorderRadius.circular(4)),
            ),
          ),
          SizedBox(width: 44, child: Text('${(rate * 100).round()}%', textAlign: TextAlign.right, style: PixiText.w(14, 700))),
        ]),
      ),
    );
  }
}

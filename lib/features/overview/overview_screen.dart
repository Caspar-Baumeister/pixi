import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/icons.dart';
import '../../core/stats.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/providers.dart';
import '../../services/analytics.dart';
import '../../widgets/ui.dart';
import '../../widgets/year_mosaic.dart';
import '../habit/habit_screen.dart';

/// All habits of a year in one circle: the fuller a day, the stronger its colour.
class OverviewScreen extends ConsumerStatefulWidget {
  const OverviewScreen({super.key});

  @override
  ConsumerState<OverviewScreen> createState() => _OverviewScreenState();
}

class _OverviewScreenState extends ConsumerState<OverviewScreen> {
  int? _year;

  @override
  void initState() {
    super.initState();
    Analytics.instance.screen('overview');
  }

  /// Years that have data, newest first.
  List<int> _years(WidgetRef ref) {
    final data = ref.read(appProvider), now = ref.read(todayProvider).year;
    var first = now;
    for (final h in data.active) {
      first = min(first, firstDay(h, data.doneOf(h.id)).year);
    }
    return [for (var y = now; y >= first; y--) y];
  }

  Future<void> _pickYear() async {
    final years = _years(ref);
    if (years.length < 2) return;
    final picked = await showModalBottomSheet<int>(
      context: context,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(ctx).padding.bottom),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SheetGrab(),
          for (final y in years)
            PCard(
              radius: 18,
              margin: const EdgeInsets.only(bottom: 8),
              onTap: () => Navigator.of(ctx).pop(y),
              child: Center(child: Text('$y', style: PixiText.w(17, 700))),
            ),
        ]),
      ),
    );
    if (picked != null && mounted) setState(() => _year = picked);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context), data = ref.watch(appProvider), today = ref.watch(todayProvider), accent = ref.watch(accentProvider);
    final year = _year ?? today.year, o = overview(data, year, today: today), stats = ref.watch(statsProvider);
    final best = o.weekdayRate.reduce(max), low = o.weekdayRate.reduce(min), bestDay = o.bestWeekday;
    final many = _years(ref).length > 1;
    final yearStats = {for (final h in data.active) h.id: year == today.year ? null : habitStats(h, data.doneOf(h.id), today: today, year: year)};

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          TopBar(
            title: s.t('overview'),
            leading: Row(mainAxisSize: MainAxisSize.min, children: [RoundBtn('back', stroke: 2.2, onTap: () => Navigator.of(context).maybePop()), const SizedBox(width: 42)]),
            trailing: GestureDetector(
              onTap: _pickYear,
              child: Container(
                width: 82,
                height: 40,
                decoration: BoxDecoration(color: PixiColors.card, borderRadius: BorderRadius.circular(20), boxShadow: kCardShadow),
                alignment: Alignment.center,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text('$year', style: PixiText.w(14, 700)),
                  if (many) ...[const SizedBox(width: 4), const PixiIcon('down', size: 14, stroke: 2.4)],
                ]),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.only(bottom: 24 + MediaQuery.of(context).padding.bottom),
              children: [
                Center(
                  child: YearMosaic.poster(
                    year: year,
                    states: o.levels,
                    color: accent,
                    levels: [accent.tint(.3, PixiColors.paper), accent.tint(.52, PixiColors.paper), accent.tint(.76, PixiColors.paper), accent],
                    months: s.monthsUpper,
                    size: 214,
                    r0: 36,
                    numbers: false,
                    ground: PixiColors.paper,
                    center: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text('${(o.rate * 100).round()}%', style: PixiText.heavy(26)),
                      Text(s.t('all_habits'), style: PixiText.label(size: 11.5)),
                    ]),
                  ),
                ),
                StatTiles([
                  (_nf(o.checkins), s.t('checkins')),
                  ('${o.perfectDays}', s.t('perfect_days')),
                  ('${o.bestStreak}', s.t('best_streak')),
                ]),
                if (o.checkins > 0)
                  PCard(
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
                          for (var i = 0; i < 7; i++)
                            Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                              Container(
                                width: 26,
                                height: best <= low ? 30 : 10 + 38 * (o.weekdayRate[i] - low) / (best - low),
                                decoration: BoxDecoration(color: i == bestDay ? accent : accent.tint(.38), borderRadius: BorderRadius.circular(9)),
                              ),
                              const SizedBox(height: 6),
                              Text(s.weekdays1[i], style: PixiText.w(11.5, 700, color: PixiColors.muted)),
                            ]),
                        ]),
                      ),
                    ]),
                  ),
                if (data.active.isNotEmpty)
                  PCard(
                    margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Column(children: [
                      for (final h in data.active)
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => HabitScreen(habitId: h.id))),
                          child: SizedBox(
                            height: 34,
                            child: Builder(builder: (context) {
                              final rate = (yearStats[h.id] ?? stats[h.id] ?? const HabitStats()).rate, c = Color(h.color);
                              return Row(children: [
                                Container(width: 10, height: 10, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
                                const SizedBox(width: 10),
                                SizedBox(width: 108, child: Text(h.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.w(14, 600))),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(value: rate, minHeight: 8, backgroundColor: PixiColors.soft, color: c, borderRadius: BorderRadius.circular(4)),
                                  ),
                                ),
                                SizedBox(width: 44, child: Text('${(rate * 100).round()}%', textAlign: TextAlign.right, style: PixiText.w(14, 700))),
                              ]);
                            }),
                          ),
                        ),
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

/// 1129 -> "1,129"
String _nf(int n) => n.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},');

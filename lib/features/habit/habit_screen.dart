import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/stats.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/providers.dart';
import '../../models/habit.dart';
import '../../services/analytics.dart';
import '../../widgets/level_picker.dart';
import '../../widgets/month_calendar.dart';
import '../../widgets/ui.dart';
import '../../widgets/year_mosaic.dart';
import '../share/share_screen.dart';
import 'edit_days_screen.dart';
import 'habit_sheet.dart';

/// One habit: the year as the big Pixi wheel, the streak in its middle,
/// three numbers and the month as a calendar.
class HabitScreen extends ConsumerStatefulWidget {
  const HabitScreen({super.key, required this.habitId});
  final String habitId;

  @override
  ConsumerState<HabitScreen> createState() => _HabitScreenState();
}

class _HabitScreenState extends ConsumerState<HabitScreen> {
  DateTime? _month;

  @override
  void initState() {
    super.initState();
    Analytics.instance.screen('habit');
  }

  void _edit(DateTime day) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => EditDaysScreen(habitId: widget.habitId, day: day)));
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context), data = ref.watch(appProvider), today = ref.watch(todayProvider);
    final Habit? h = data.habits.where((x) => x.id == widget.habitId).firstOrNull;
    if (h == null) return const Scaffold(body: SizedBox.shrink()); // deleted from the edit sheet
    final c = Color(h.color), done = data.doneOf(h.id), month = _month ?? today, year = month.year;
    final all = ref.watch(statsProvider)[h.id] ?? const HabitStats();
    final yearly = habitStats(h, done, today: today, year: year);
    final size = min(322.0, MediaQuery.of(context).size.width - 56);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          TopBar(
            title: h.name,
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              RoundBtn('share', iconSize: 19, stroke: 1.8, onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ShareScreen(habitId: h.id)))),
              const SizedBox(width: 8),
              RoundBtn('edit', iconSize: 19, stroke: 1.8, onTap: () => HabitSheet.show(context, ref, habit: h)),
            ]),
            leading: Row(mainAxisSize: MainAxisSize.min, children: [
              RoundBtn('back', stroke: 2.2, onTap: () => Navigator.of(context).maybePop()),
              const SizedBox(width: 48),
            ]),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.only(top: 2, bottom: 24 + MediaQuery.of(context).padding.bottom),
              children: [
                Center(
                  child: YearMosaic.poster(
                    year: year,
                    states: yearStates(h, done, year, today: today),
                    strength: yearStrength(done, data.levelsOf(h.id), year),
                    color: c,
                    months: s.monthsUpper,
                    size: size,
                    ground: PixiColors.paper,
                    onTapDay: (d) => d.isAfter(today) ? null : _edit(d),
                    center: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text('${all.current}', style: PixiText.heavy(36)),
                      Text(s.n(h.quit ? 'quit_unit' : (h.period == GoalPeriod.day ? 'unit_days' : (h.period == GoalPeriod.week ? 'unit_weeks' : 'unit_months')), all.current), textAlign: TextAlign.center, style: PixiText.label(size: 12.5)),
                    ]),
                  ),
                ),
                // a quit habit has no strength levels to explain
                if (!h.quit) Padding(padding: const EdgeInsets.only(top: 4), child: Center(child: LevelLegend(color: c))),
                StatTiles([
                  ('${yearly.total}', s.t(h.quit ? 'quit_days_total' : 'days_done')),
                  ('${all.best}', s.t('best_streak')),
                  ('${(yearly.rate * 100).round()}%', s.t('completed')),
                ]),
                PCard(
                  margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
                  child: MonthCalendar(
                    habit: h,
                    done: done,
                    levels: data.levelsOf(h.id),
                    month: month,
                    today: today,
                    weekStart: data.settings.weekStart,
                    onMonth: (m) => setState(() => _month = m),
                    onTap: _edit,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                  child: Text(s.t(h.quit ? 'quit_tap_day_hint' : 'tap_day_hint'), textAlign: TextAlign.center, style: PixiText.label()),
                ),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

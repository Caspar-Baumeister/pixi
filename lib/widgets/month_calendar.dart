import 'package:flutter/material.dart';

import '../core/dates.dart';
import '../core/icons.dart';
import '../core/stats.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import '../models/habit.dart';

/// One month of a habit: filled circles for done days, tinted ones for open
/// days, plain numbers for days that do not count.
class MonthCalendar extends StatelessWidget {
  const MonthCalendar({
    super.key,
    required this.habit,
    required this.done,
    required this.month,
    required this.today,
    this.weekStart = 1,
    this.levels = const {},
    this.selected,
    this.onTap,
    this.cell = 30,
    this.onMonth,
  });

  final Habit habit;
  final Set<String> done;

  /// Light (1) and medium (2) days by their key; every other done day is full.
  final Map<String, int> levels;

  /// Any day of the month to show.
  final DateTime month;
  final DateTime today;
  final int weekStart;
  final DateTime? selected;
  final ValueChanged<DateTime>? onTap;
  final double cell;

  /// Shows the header with arrows and reports the new month.
  final ValueChanged<DateTime>? onMonth;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context), c = PixiColors.hue(habit.color), first = DateTime(month.year, month.month), n = Dates.daysInMonth(month.year, month.month);
    final lead = (first.weekday - weekStart + 7) % 7, start = firstDay(habit, done);
    final canFwd = DateTime(month.year, month.month + 1).isBefore(DateTime(today.year, today.month + 1));
    final cells = <Widget>[
      for (var i = 0; i < 7; i++)
        Center(child: Padding(padding: const EdgeInsets.only(bottom: 4), child: Text(s.weekdays2[(weekStart - 1 + i) % 7], style: PixiText.w(11, 700, color: PixiColors.muted.withValues(alpha: .8))))),
      for (var i = 0; i < lead; i++) const SizedBox.shrink(),
      for (var d = 1; d <= n; d++) _day(DateTime(month.year, month.month, d), c, start),
    ];
    return Column(mainAxisSize: MainAxisSize.min, children: [
      if (onMonth != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 0, 0, 8),
          child: Row(children: [
            Expanded(child: Text(s.monthYear(month.year, month.month), style: PixiText.w(15, 700))),
            _Arrow('back', onTap: () => onMonth!(DateTime(month.year, month.month - 1))),
            _Arrow('fwd', onTap: canFwd ? () => onMonth!(DateTime(month.year, month.month + 1)) : null),
          ]),
        ),
      GridView.count(
        crossAxisCount: 7,
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        childAspectRatio: 46 / (cell + 4),
        children: cells,
      ),
    ]);
  }

  Widget _day(DateTime d, Color c, DateTime start) {
    final key = Dates.key(d), isDone = done.contains(key), future = d.isAfter(today);
    final level = !isDone ? 0 : (levels[key] == 1 || levels[key] == 2 ? levels[key]! : 3);
    final open = !isDone && !future && !d.isBefore(start) && habit.period == GoalPeriod.day && habit.scheduledOn(d);
    final isToday = Dates.sameDay(d, today), isSel = selected != null && Dates.sameDay(d, selected!);
    final ring = isSel ? PixiColors.ink : (isToday ? c : null);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: future || onTap == null ? null : () => onTap!(d),
      child: Center(
        child: Container(
          width: cell,
          height: cell,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isDone ? PixiColors.level(c, level, c.tint(.15)) : (open ? c.tint(.15) : null),
            boxShadow: ring == null ? null : [BoxShadow(color: ring, spreadRadius: 4), BoxShadow(color: PixiColors.card, spreadRadius: 2)],
          ),
          alignment: Alignment.center,
          child: Text('${d.day}', style: PixiText.w(cell * .43, 600, color: isDone ? (level == 1 ? PixiColors.ink : Colors.white) : (future || !open ? PixiColors.faint : PixiColors.ink))),
        ),
      ),
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow(this.icon, {this.onTap});
  final String icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: PixiIcon(icon, size: 16, stroke: 2.2, color: onTap == null ? PixiColors.faint.withValues(alpha: .6) : PixiColors.ink),
        ),
      );
}

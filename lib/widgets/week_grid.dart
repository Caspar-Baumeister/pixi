import 'package:flutter/material.dart';

import '../core/dates.dart';
import '../core/stats.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import '../models/habit.dart';

/// What one day of a habit shows in the grid and the table.
enum DayLook { future, idle, open, light, medium, full }

/// The look of every day from [from] on, [count] days long.
List<DayLook> dayLooks(Habit h, Set<String> done, Map<String, int> levels, DateTime from, int count, DateTime today) {
  final start = firstDay(h, done);
  return [
    for (var i = 0; i < count; i++)
      () {
        final d = Dates.addDays(from, i), key = Dates.key(d);
        if (done.contains(key)) return levels[key] == 1 ? DayLook.light : (levels[key] == 2 ? DayLook.medium : DayLook.full);
        if (d.isAfter(today)) return DayLook.future;
        // the same days count as open as in the year circle (stats.dart, yearStates)
        return !d.isBefore(start) && h.period == GoalPeriod.day && h.scheduledOn(d) ? DayLook.open : DayLook.idle;
      }(),
  ];
}

Color dayColor(DayLook look, Color c, [Color ground = PixiColors.card]) {
  final open = c.tint(.17, ground);
  return switch (look) {
    DayLook.full => c,
    DayLook.medium => PixiColors.level(c, 2, open),
    DayLook.light => PixiColors.level(c, 1, open),
    DayLook.open => open,
    DayLook.idle => c.tint(.09, ground),
    DayLook.future => c.tint(.05, ground),
  };
}

/// First day of the week [d] lies in; [weekStart] is 1 (Monday) or 7 (Sunday).
DateTime weekBegin(DateTime d, int weekStart) => Dates.addDays(d, -((d.weekday - weekStart + 7) % 7));

/// The days as a grid: one column per week, the running week at the right,
/// the weekdays from top to bottom.
class WeekGrid extends StatelessWidget {
  const WeekGrid({
    super.key,
    required this.habit,
    required this.done,
    required this.today,
    this.levels = const {},
    this.weeks = 30,
    this.weekStart = 1,
    this.width,
    this.gap = 2.2,
    this.labels = false,
    this.onTapDay,
  });

  final Habit habit;
  final Set<String> done;
  final Map<String, int> levels;
  final DateTime today;
  final int weeks, weekStart;

  /// Total width; without it the grid fills what it gets.
  final double? width;
  final double gap;

  /// Month names above the columns.
  final bool labels;
  final ValueChanged<DateTime>? onTapDay;

  static const double labelHeight = 18;

  @override
  Widget build(BuildContext context) {
    final from = Dates.addDays(weekBegin(today, weekStart), -7 * (weeks - 1)), months = S.of(context).monthsShort;
    final looks = dayLooks(habit, done, levels, from, weeks * 7, today);
    Widget grid(double w) {
      final pitch = (w + gap) / weeks, top = labels ? labelHeight : 0.0, size = Size(w, top + pitch * 7 - gap);
      final paint = RepaintBoundary(
        child: CustomPaint(
          size: size,
          painter: _GridPainter(
            looks: looks,
            color: Color(habit.color),
            gap: gap,
            weeks: weeks,
            top: top,
            todayIndex: (today.weekday - weekStart + 7) % 7 + (weeks - 1) * 7,
            months: labels ? _monthLabels(from, months) : const {},
          ),
        ),
      );
      if (onTapDay == null) return paint;
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: (d) {
          final col = (d.localPosition.dx / pitch).floor(), row = ((d.localPosition.dy - top) / pitch).floor();
          if (col < 0 || col >= weeks || row < 0 || row > 6) return;
          final day = Dates.addDays(from, col * 7 + row);
          if (!day.isAfter(today)) onTapDay!(day);
        },
        child: paint,
      );
    }

    return width != null ? grid(width!) : LayoutBuilder(builder: (context, box) => grid(box.maxWidth));
  }

  /// Column -> month name, at the first column a month begins in.
  Map<int, String> _monthLabels(DateTime from, List<String> names) {
    final out = <int, String>{};
    var last = -9;
    for (var k = 0; k < weeks; k++) {
      final a = Dates.addDays(from, k * 7), b = Dates.addDays(a, 6);
      final first = k == 0 || a.day == 1 || a.month != b.month;
      if (!first || k - last < 3 || k > weeks - 2) continue;
      out[k] = names[(k == 0 ? a : b).month - 1];
      last = k;
    }
    // a month that only just shows at the left edge would push the next one away
    final keys = out.keys.toList();
    if (keys.length > 1 && keys[1] < 4) out.remove(keys[0]);
    return out;
  }
}

class _GridPainter extends CustomPainter {
  _GridPainter({required this.looks, required this.color, required this.gap, required this.weeks, required this.top, required this.todayIndex, required this.months});

  final List<DayLook> looks;
  final Color color;
  final double gap, top;
  final int weeks, todayIndex;
  final Map<int, String> months;

  @override
  void paint(Canvas canvas, Size size) {
    final pitch = (size.width + gap) / weeks, c = pitch - gap, r = Radius.circular(c * .28);
    final paints = {for (final l in DayLook.values) l: Paint()..color = dayColor(l, color)};
    for (var i = 0; i < looks.length; i++) {
      final rect = RRect.fromRectAndRadius(Rect.fromLTWH((i ~/ 7) * pitch, top + (i % 7) * pitch, c, c), r);
      canvas.drawRRect(rect, paints[looks[i]]!);
      if (i == todayIndex) {
        canvas.drawRRect(
          rect,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = PixiColors.ink,
        );
      }
    }
    months.forEach((col, name) {
      final text = TextPainter(text: TextSpan(text: name, style: PixiText.w(10.5, 600, color: PixiColors.muted)), textDirection: TextDirection.ltr)..layout();
      text.paint(canvas, Offset(col * pitch, 0));
      text.dispose();
    });
  }

  @override
  bool shouldRepaint(_GridPainter old) {
    if (old.color != color || old.weeks != weeks || old.gap != gap || old.top != top || old.todayIndex != todayIndex || old.looks.length != looks.length) return true;
    for (var i = 0; i < looks.length; i++) {
      if (old.looks[i] != looks[i]) return true;
    }
    return old.months.toString() != months.toString();
  }
}

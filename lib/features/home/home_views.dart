import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/dates.dart';
import '../../core/icons.dart';
import '../../core/stats.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../models/habit.dart';
import '../../widgets/quit_tick.dart';
import '../../widgets/tick_tile.dart';
import '../../widgets/ui.dart';
import '../../widgets/week_grid.dart';
import '../../widgets/year_mosaic.dart';

/// The three ways to look at the habits on the home screen. The order is
/// stored (Settings.homeView), so only add at the end.
enum HomeView {
  cards('grid'),
  table('list'),
  circles('ring');

  const HomeView(this.icon);
  final String icon;

  static HomeView of(int i) => values[i.clamp(0, values.length - 1)];
}

/// What the views need to know and to report.
class HomeViewData {
  const HomeViewData({required this.habits, required this.data, required this.today, required this.stats, required this.onOpen, required this.onToggle, required this.onLevel});

  final List<Habit> habits;
  final AppData data;
  final DateTime today;
  final Map<String, HabitStats> stats;
  final ValueChanged<Habit> onOpen;
  final void Function(Habit, DateTime) onToggle;
  final void Function(Habit, DateTime) onLevel;

  DayLook look(Habit h, DateTime day) => dayLooks(h, data.doneOf(h.id), data.levelsOf(h.id), day, 1, today).first;
}

/// Room below the last row, so the switch never covers it.
EdgeInsets _pad(BuildContext context) => EdgeInsets.fromLTRB(16, 0, 16, 84 + MediaQuery.of(context).padding.bottom);

// ---------------------------------------------------------------- 1. cards

/// One card per habit: the last thirty weeks as a grid, the check button at
/// the right.
class CardsView extends StatelessWidget {
  const CardsView(this.v, {super.key});
  final HomeViewData v;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return ListView.separated(
      padding: _pad(context),
      itemCount: v.habits.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final h = v.habits[i], c = PixiColors.hue(h.color);
        return PCard(
          key: ValueKey(h.id),
          radius: 22,
          onTap: () => v.onOpen(h),
          child: Column(children: [
            Row(children: [
              IconTile(h.icon, color: c, ground: c.tint(.15), size: 40, iconSize: 20),
              const SizedBox(width: 11),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(h.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.title(size: 16)),
                  Text(h.note.isEmpty ? s.rhythm(h) : h.note, maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.label()),
                ]),
              ),
              const SizedBox(width: 10),
              _tile(h, v.today, v, size: 42, label: '${h.name}, ${s.date(v.today)}'),
            ]),
            const SizedBox(height: 12),
            WeekGrid(habit: h, done: v.data.doneOf(h.id), levels: v.data.levelsOf(h.id), today: v.today, weekStart: v.data.settings.weekStart),
          ]),
        );
      },
    );
  }
}

Widget _tile(Habit h, DateTime day, HomeViewData v, {required double size, required String label, bool mark = false, bool hint = true}) {
  final look = v.look(h, day);
  // a quit habit's days before its beginning are not slips waiting to be entered
  final before = h.quit && day.isBefore(v.data.quitStart(h));
  return TickTile(
    look: look,
    color: PixiColors.hue(h.color),
    size: size,
    today: mark,
    quit: h.quit,
    slip: h.quit && v.data.isSlip(h.id, day),
    hint: hint,
    label: label,
    onTap: before ? null : () => v.onToggle(h, day),
    // a quit habit has no levels, so no long press either
    onLongPress: h.quit ? null : () => v.onLevel(h, day),
  );
}

// ---------------------------------------------------------------- 2. table

/// All habits under each other with the last five days, each of them a
/// check button.
class TableView extends StatelessWidget {
  const TableView(this.v, {super.key});
  final HomeViewData v;

  static const int days = 5;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context), list = [for (var i = days - 1; i >= 0; i--) Dates.addDays(v.today, -i)];
    final narrow = MediaQuery.of(context).size.width < 385, size = narrow ? 29.0 : 31.0, gap = narrow ? 6.0 : 8.0;
    return ListView(padding: _pad(context), children: [
      PCard(
        radius: 22,
        padding: const EdgeInsets.fromLTRB(14, 12, 12, 8),
        child: Column(children: [
          Row(children: [
            Expanded(child: Text(s.t('last_days', {'n': '$days'}), style: PixiText.label(size: 12.5))),
            for (final d in list)
              Padding(
                padding: EdgeInsets.only(left: gap),
                child: SizedBox(
                  width: size,
                  child: Column(children: [
                    Text(s.weekdays2[d.weekday - 1], maxLines: 1, style: PixiText.w(10.5, 600, color: d == list.last ? PixiColors.ink : PixiColors.muted)),
                    Text('${d.day}', maxLines: 1, style: PixiText.w(13, 700, color: d == list.last ? PixiColors.ink : PixiColors.muted)),
                  ]),
                ),
              ),
          ]),
          const SizedBox(height: 5),
          for (final h in v.habits)
            GestureDetector(
              key: ValueKey(h.id),
              behavior: HitTestBehavior.opaque,
              onTap: () => v.onOpen(h),
              child: SizedBox(
                height: 50,
                child: Row(children: [
                  IconTile(h.icon, color: PixiColors.hue(h.color), ground: PixiColors.hue(h.color).tint(.15), size: 32, radius: 10, iconSize: 16),
                  const SizedBox(width: 9),
                  Expanded(child: Text(h.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: PixiText.w(14, 700, height: 1.15, spacing: -.15))),
                  for (final d in list)
                    Padding(
                      padding: EdgeInsets.only(left: gap),
                      child: _tile(h, d, v, size: size, label: '${h.name}, ${s.date(d)}', mark: d == list.last, hint: false),
                    ),
                ]),
              ),
            ),
        ]),
      ),
    ]);
  }
}

// ---------------------------------------------------------------- 3. circles

/// Two circles side by side: the whole year, today's check button in the
/// middle.
class CirclesView extends StatelessWidget {
  const CirclesView(this.v, {super.key});
  final HomeViewData v;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context), width = (MediaQuery.of(context).size.width - 32 - 10) / 2, size = min(width - 26, 170.0), scale = MediaQuery.textScalerOf(context);
    return GridView.builder(
      padding: _pad(context),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 10, crossAxisSpacing: 10, mainAxisExtent: size + 13 + 9 + 12 + scale.scale(40) + 2),
      itemCount: v.habits.length,
      itemBuilder: (context, i) {
        final h = v.habits[i], c = PixiColors.hue(h.color), done = v.data.doneOf(h.id), isDone = v.data.isDone(h.id, v.today), tick = size * .29;
        return PCard(
          key: ValueKey(h.id),
          radius: 22,
          padding: const EdgeInsets.fromLTRB(8, 13, 8, 12),
          onTap: () => v.onOpen(h),
          child: Column(children: [
            YearMosaic(
              year: v.today.year,
              states: yearStates(h, done, v.today.year, today: v.today),
              strength: yearStrength(done, v.data.levelsOf(h.id), v.today.year),
              color: c,
              size: size,
              r0: 40,
              center: OverflowBox(
                maxWidth: tick + 12,
                maxHeight: tick + 12,
                child: h.quit
                    ? QuitTick(clean: isDone, color: c, size: tick, onTap: () => v.onToggle(h, v.today))
                    : Tick(done: isDone, level: v.data.levelOf(h.id, v.today), color: c, size: tick, onTap: () => v.onToggle(h, v.today), onLongPress: () => v.onLevel(h, v.today)),
              ),
            ),
            const SizedBox(height: 9),
            Text(h.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.title(size: 15.5)),
            Text(s.streak(h, (v.stats[h.id] ?? const HabitStats()).current), maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.label(size: 12.5)),
          ]),
        );
      },
    );
  }
}

// ---------------------------------------------------------------- the switch

/// Floats at the bottom and changes between the three views.
class ViewSwitch extends StatelessWidget {
  const ViewSwitch({super.key, required this.view, required this.onChanged});
  final HomeView view;
  final ValueChanged<HomeView> onChanged;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: PixiColors.card,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: PixiColors.line),
        boxShadow: const [BoxShadow(color: Color(0x3328190A), blurRadius: 26, offset: Offset(0, 8))],
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        for (final v in HomeView.values)
          Semantics(
            button: true,
            selected: v == view,
            label: s.t('view_${v.name}'),
            child: GestureDetector(
              key: ValueKey('view_${v.name}'),
              behavior: HitTestBehavior.opaque,
              onTap: v == view
                  ? null
                  : () {
                      HapticFeedback.selectionClick();
                      onChanged(v);
                    },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 54,
                height: 42,
                decoration: BoxDecoration(color: v == view ? PixiColors.ink : PixiColors.ink.withValues(alpha: 0), borderRadius: BorderRadius.circular(21)),
                alignment: Alignment.center,
                child: PixiIcon(v.icon, size: 20, stroke: 1.9, color: v == view ? PixiColors.onInk : PixiColors.muted),
              ),
            ),
          ),
      ]),
    );
  }
}

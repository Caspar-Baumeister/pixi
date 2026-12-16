import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dates.dart';
import '../../core/icons.dart';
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

/// Fill in or correct past days: tap a day in the circle or in the calendar,
/// mark it done or not, say how strongly, add a note.
class EditDaysScreen extends ConsumerStatefulWidget {
  const EditDaysScreen({super.key, required this.habitId, required this.day});
  final String habitId;
  final DateTime day;

  @override
  ConsumerState<EditDaysScreen> createState() => _EditDaysScreenState();
}

class _EditDaysScreenState extends ConsumerState<EditDaysScreen> {
  late DateTime _day = widget.day;
  late DateTime _month = widget.day;
  final _note = TextEditingController();

  @override
  void initState() {
    super.initState();
    _note.text = ref.read(appProvider).noteOf(widget.habitId, _day);
    Analytics.instance.screen('edit_days');
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _select(DateTime d) {
    if (d.isAfter(ref.read(todayProvider))) return;
    HapticFeedback.selectionClick();
    FocusScope.of(context).unfocus();
    setState(() {
      _day = d;
      _month = d;
      _note.text = ref.read(appProvider).noteOf(widget.habitId, d);
    });
  }

  /// A quit habit: the day was a slip, or a clean one.
  void _setSlip(bool slip) {
    slip ? HapticFeedback.lightImpact() : HapticFeedback.selectionClick();
    ref.read(appProvider.notifier).setSlip(widget.habitId, _day, slip);
  }

  /// 0 not done, 1 light, 2 medium, 3 full.
  void _setLevel(int level) {
    final before = ref.read(appProvider).levelOf(widget.habitId, _day);
    level > 0 ? HapticFeedback.mediumImpact() : HapticFeedback.selectionClick();
    ref.read(appProvider.notifier).setLevel(widget.habitId, _day, level);
    if (level > 0 && before == 0) Analytics.instance.track('habit_checked', {'source': 'edit_days', 'level': level});
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context), data = ref.watch(appProvider), today = ref.watch(todayProvider);
    final Habit? h = data.habits.where((x) => x.id == widget.habitId).firstOrNull;
    if (h == null) return const Scaffold(body: SizedBox.shrink());
    final c = PixiColors.hue(h.color), done = data.doneOf(h.id), levels = data.levelsOf(h.id), level = data.levelOf(h.id, _day), isDone = level > 0, isSlip = h.quit && data.isSlip(h.id, _day);
    final mq = MediaQuery.of(context), keyboard = mq.viewInsets.bottom > 0;
    // The circle takes the room that the calendar (six rows, with the hint
    // above it) and the panel (234 without the inset at the bottom) leave.
    // A quit habit has no strength row (46) in its panel.
    final room = mq.size.height - mq.padding.top - mq.padding.bottom - 56 - (h.quit ? 204 : 250) - 310;
    final circle = room.clamp(0.0, 184.0);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          TopBar(
            title: s.t('edit_days'),
            trailing: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(context).maybePop(),
              child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10), child: Text(s.t('finish'), style: PixiText.w(16, 700, color: c))),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 12),
              children: [
                if (!keyboard && circle >= 110) ...[
                  Center(
                    child: YearMosaic.poster(
                      year: _month.year,
                      states: yearStates(h, done, _month.year, today: today),
                      strength: yearStrength(done, levels, _month.year),
                      color: c,
                      months: s.monthsUpper,
                      size: circle,
                      ground: PixiColors.paper,
                      selected: _day.year == _month.year ? Dates.dayOfYear(_day) : null,
                      onTapDay: _select,
                      center: PixiIcon(h.icon, size: 26, stroke: 1.7, color: c),
                    ),
                  ),
                  Padding(padding: const EdgeInsets.only(top: 6), child: Text(s.t(h.quit ? 'quit_edit_days_hint' : 'edit_days_hint'), textAlign: TextAlign.center, style: PixiText.label())),
                ],
                PCard(
                  margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
                  child: MonthCalendar(
                    habit: h,
                    done: done,
                    levels: levels,
                    month: _month,
                    today: today,
                    weekStart: data.settings.weekStart,
                    selected: _day,
                    cell: 28,
                    onMonth: (m) => setState(() => _month = m),
                    onTap: _select,
                  ),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: PixiColors.card,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
              boxShadow: const [BoxShadow(color: Color(0x1A3C2814), blurRadius: 30, offset: Offset(0, -8))],
            ),
            padding: EdgeInsets.fromLTRB(20, 0, 20, 12 + (keyboard ? 0 : MediaQuery.of(context).padding.bottom)),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const SheetGrab(),
              Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(s.date(_day), style: PixiText.w(18, 700, spacing: -.2)),
                    Text(
                      h.quit
                          ? s.t(isSlip ? 'quit_slip' : (!isDone ? 'quit_day_before' : (Dates.sameDay(_day, today) ? 'quit_day_clean_today' : 'quit_clean')))
                          : s.t(isDone ? 'day_done' : (Dates.sameDay(_day, today) ? 'day_open_today' : 'day_open')),
                      style: PixiText.label(size: 13.5),
                    ),
                  ]),
                ),
                PixiIcon(h.icon, size: 22, color: c),
              ]),
              const SizedBox(height: 12),
              if (h.quit)
                // every day is clean until a slip is entered; no strength levels
                Row(children: [
                  Expanded(child: _State(label: s.t('quit_clean'), icon: 'check', selected: isDone, color: c, filled: true, onTap: () => _setSlip(false))),
                  const SizedBox(width: 8),
                  Expanded(child: _State(label: s.t('quit_slip'), selected: isSlip, color: c, filled: false, onTap: () => _setSlip(true))),
                ])
              else ...[
                Row(children: [
                  // a new check mark is a full one; on a done day the level stays
                  Expanded(child: _State(label: s.t('done'), icon: 'check', selected: isDone, color: c, filled: true, onTap: () => isDone ? null : _setLevel(3))),
                  const SizedBox(width: 8),
                  Expanded(child: _State(label: s.t('not_done'), selected: !isDone, color: c, filled: false, onTap: () => _setLevel(0))),
                ]),
                const SizedBox(height: 8),
                Row(children: [
                  Padding(padding: const EdgeInsets.only(left: 2, right: 12), child: Text(s.t('level_q'), style: PixiText.label(size: 13.5))),
                  Expanded(child: LevelSteps(level: level, color: c, onChanged: _setLevel)),
                ]),
              ],
              const SizedBox(height: 8),
              Container(
                height: 44,
                decoration: BoxDecoration(color: PixiColors.soft, borderRadius: BorderRadius.circular(16)),
                padding: const EdgeInsets.only(left: 14, right: 8),
                child: Row(children: [
                  PixiIcon('pen', size: 17, stroke: 1.7, color: PixiColors.muted),
                  const SizedBox(width: 9),
                  Expanded(
                    child: TextField(
                      controller: _note,
                      onChanged: (v) => ref.read(appProvider.notifier).setNote(h.id, _day, v),
                      textCapitalization: TextCapitalization.sentences,
                      style: PixiText.w(14.5, 500),
                      decoration: InputDecoration(
                        isCollapsed: true,
                        border: InputBorder.none,
                        hintText: s.t('note_hint'),
                        hintStyle: PixiText.w(14.5, 500, color: PixiColors.muted),
                      ),
                    ),
                  ),
                ]),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _State extends StatelessWidget {
  const _State({required this.label, required this.selected, required this.color, required this.filled, required this.onTap, this.icon});
  final String label;
  final String? icon;
  final bool selected, filled;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = filled ? (selected ? color : color.tint(.15)) : PixiColors.card;
    final fg = filled ? (selected ? Colors.white : color) : (selected ? PixiColors.ink : PixiColors.muted);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: 44,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          border: filled ? null : Border.all(color: selected ? PixiColors.ink : PixiColors.line, width: 1.5),
        ),
        alignment: Alignment.center,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[PixiIcon(icon!, size: 17, stroke: 2.8, color: fg), const SizedBox(width: 7)],
          Text(label, style: PixiText.w(15, 700, color: fg)),
        ]),
      ),
    );
  }
}

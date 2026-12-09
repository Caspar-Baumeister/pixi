import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dates.dart';
import '../../core/icons.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/providers.dart';
import '../../models/habit.dart';
import '../../services/analytics.dart';
import '../../services/notification_service.dart';
import '../../widgets/ui.dart';
import '../../widgets/year_mosaic.dart';
import '../premium/paywall_screen.dart';

/// New habit / edit habit: name, icon, colour, rhythm, reminder, category.
class HabitSheet extends ConsumerStatefulWidget {
  const HabitSheet({super.key, this.habit});
  final Habit? habit;

  /// Opens the sheet. A new habit beyond the free limit opens the paywall instead.
  static Future<void> show(BuildContext context, WidgetRef ref, {Habit? habit}) async {
    if (habit == null && !ref.read(appProvider.notifier).canAddHabit) {
      await Navigator.of(context).push(MaterialPageRoute(fullscreenDialog: true, builder: (_) => const PaywallScreen(source: 'habit_limit')));
      if (!context.mounted || !ref.read(appProvider.notifier).canAddHabit) return;
    }
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      barrierColor: PixiColors.ink.withValues(alpha: .18),
      builder: (_) => HabitSheet(habit: habit),
    );
  }

  @override
  ConsumerState<HabitSheet> createState() => _HabitSheetState();
}

class _HabitSheetState extends ConsumerState<HabitSheet> {
  late final _name = TextEditingController(text: widget.habit?.name ?? '');
  late final _note = TextEditingController(text: widget.habit?.note ?? '');
  late String _icon = widget.habit?.icon ?? 'sun';
  late Color _color;
  late GoalPeriod _period = widget.habit?.period ?? GoalPeriod.day;
  late Set<int> _days = {...?widget.habit?.days};
  late int _times = widget.habit?.times ?? 3;
  late bool _reminder = widget.habit?.reminder ?? false;
  late TimeOfDay _time = TimeOfDay(hour: widget.habit?.remHour ?? 8, minute: widget.habit?.remMinute ?? 0);
  late String _category = widget.habit?.category ?? '';

  bool get _isNew => widget.habit == null;

  /// The habit's own icon leads the row, so the selection is in view.
  late final List<String> _icons = [_icon, ...kHabitIcons.where((i) => i != _icon)];

  @override
  void initState() {
    super.initState();
    if (_days.isEmpty) _days = {1, 2, 3, 4, 5, 6, 7};
    final used = ref.read(appProvider).active.map((h) => h.color).toSet();
    // a new habit starts with a colour no other habit has yet
    _color = widget.habit != null
        ? Color(widget.habit!.color)
        : PixiColors.habit.firstWhere((c) => !used.contains(c.toARGB32()), orElse: () => PixiColors.habit[used.length % PixiColors.habit.length]);
    _name.addListener(() => setState(() {}));
    Analytics.instance.screen(_isNew ? 'habit_new' : 'habit_edit');
  }

  @override
  void dispose() {
    _name.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _toggleReminder(bool on) async {
    if (on) {
      final ok = await NotificationService.instance.requestPermission();
      if (!mounted) return;
      if (!ok) {
        showPixiSnack(context, S.of(context).t('notif_denied'));
        return;
      }
    }
    setState(() => _reminder = on);
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(context: context, initialTime: _time);
    if (t != null && mounted) setState(() => _time = t);
  }

  Future<void> _pickCategory() async {
    final s = S.of(context), existing = ref.read(appProvider).categories;
    final ctrl = TextEditingController(text: existing.contains(_category) ? '' : _category);
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(ctx).viewInsets.bottom + MediaQuery.of(ctx).padding.bottom),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const SheetGrab(),
          Text(s.t('category'), textAlign: TextAlign.center, style: PixiText.title()),
          const SizedBox(height: 14),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final c in ['', ...existing])
              GestureDetector(
                onTap: () => Navigator.of(ctx).pop(c),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  decoration: BoxDecoration(color: c == _category ? PixiColors.ink : Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: kCardShadow),
                  child: Text(c.isEmpty ? s.t('none') : c, style: PixiText.w(14, 700, color: c == _category ? Colors.white : PixiColors.inkSoft)),
                ),
              ),
          ]),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: kCardShadow),
                alignment: Alignment.centerLeft,
                child: TextField(
                  controller: ctrl,
                  textCapitalization: TextCapitalization.sentences,
                  inputFormatters: [LengthLimitingTextInputFormatter(18)],
                  onSubmitted: (v) => Navigator.of(ctx).pop(v.trim()),
                  style: PixiText.w(15.5, 600),
                  decoration: InputDecoration(isCollapsed: true, border: InputBorder.none, hintText: s.t('category_new'), hintStyle: PixiText.w(15.5, 500, color: PixiColors.muted)),
                ),
              ),
            ),
            const SizedBox(width: 8),
            RoundBtn('check', dark: true, size: 48, stroke: 2.6, onTap: () => Navigator.of(ctx).pop(ctrl.text.trim())),
          ]),
        ]),
      ),
    );
    if (picked != null && mounted) setState(() => _category = picked);
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    final notifier = ref.read(appProvider.notifier), old = widget.habit;
    final h = Habit(
      id: old?.id ?? notifier.newId(),
      name: name,
      note: _note.text.trim(),
      icon: _icon,
      color: _color.toARGB32(),
      period: _period,
      days: _days.toList()..sort(),
      times: _times,
      reminder: _reminder,
      remHour: _time.hour,
      remMinute: _time.minute,
      category: _category,
      createdOn: old?.createdOn ?? Dates.key(Dates.today()),
      archived: old?.archived ?? false,
    );
    if (old == null) {
      notifier.addHabit(h);
      Analytics.instance.track('habit_created', {'period': _period.name, 'reminder': _reminder, 'count': ref.read(appProvider).active.length});
    } else {
      notifier.updateHabit(h);
    }
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final s = S.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.t('delete_title', {'name': widget.habit!.name}), style: PixiText.title(size: 18)),
        content: Text(s.t('delete_body'), style: PixiText.label(size: 14.5)),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(s.t('cancel'), style: PixiText.w(15, 700, color: PixiColors.muted))),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text(s.t('delete'), style: PixiText.w(15, 700, color: PixiColors.danger))),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    ref.read(appProvider.notifier).deleteHabit(widget.habit!.id);
    Navigator.of(context).pop();
  }

  void _archive() {
    ref.read(appProvider.notifier).archive(widget.habit!.id, true);
    showPixiSnack(context, S.of(context).t('archived_snack'));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context), c = _color, year = Dates.today().year, can = _name.text.trim().isNotEmpty;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const SheetGrab(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SizedBox(
            height: 40,
            child: Row(children: [
              _Link(s.t('cancel'), color: PixiColors.muted, weight: 600, onTap: () => Navigator.of(context).pop()),
              Expanded(child: Text(s.t(_isNew ? 'new_habit' : 'edit_habit'), textAlign: TextAlign.center, style: PixiText.title())),
              _Link(s.t('save'), color: can ? c : PixiColors.faint, onTap: can ? _save : null),
            ]),
          ),
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(20, 10, 20, 16 + MediaQuery.of(context).padding.bottom),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              PCard(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: Row(children: [
                  YearMosaic(
                    year: year,
                    states: List<int>.filled(Dates.daysInYear(year), 0),
                    color: c,
                    size: 76,
                    center: PixiIcon(_icon, size: 22, color: c),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      TextField(
                        controller: _name,
                        autofocus: _isNew,
                        textCapitalization: TextCapitalization.sentences,
                        inputFormatters: [LengthLimitingTextInputFormatter(28)],
                        style: PixiText.w(19, 700),
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding: const EdgeInsets.only(top: 6, bottom: 8),
                          hintText: s.t('habit_name_hint'),
                          hintStyle: PixiText.w(19, 700, color: PixiColors.faint),
                          enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: PixiColors.line, width: 1.5)),
                          focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: c, width: 1.5)),
                        ),
                      ),
                      TextField(
                        controller: _note,
                        textCapitalization: TextCapitalization.sentences,
                        inputFormatters: [LengthLimitingTextInputFormatter(40)],
                        style: PixiText.w(14.5, 500, color: PixiColors.inkSoft),
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding: const EdgeInsets.only(top: 8),
                          border: InputBorder.none,
                          hintText: s.t('habit_note_hint'),
                          hintStyle: PixiText.w(14.5, 500, color: PixiColors.muted),
                        ),
                      ),
                    ]),
                  ),
                ]),
              ),
              CapsLabel(s.t('icon')),
              SizedBox(
                height: 43,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  itemCount: _icons.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final name = _icons[i], sel = name == _icon;
                    return GestureDetector(
                      onTap: () => setState(() => _icon = name),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 140),
                        width: 43,
                        decoration: BoxDecoration(color: sel ? c : Colors.white, borderRadius: BorderRadius.circular(14)),
                        alignment: Alignment.center,
                        child: PixiIcon(name, size: 21, color: sel ? Colors.white : PixiColors.inkSoft),
                      ),
                    );
                  },
                ),
              ),
              CapsLabel(s.t('color')),
              SizedBox(
                height: 48,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  itemCount: PixiColors.habit.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12.5),
                  itemBuilder: (_, i) {
                    final col = PixiColors.habit[i], sel = col.toARGB32() == c.toARGB32();
                    return GestureDetector(
                      onTap: () => setState(() => _color = col),
                      child: Center(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 140),
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: col,
                            boxShadow: sel ? [BoxShadow(color: col, spreadRadius: 5.5), const BoxShadow(color: PixiColors.paper, spreadRadius: 3)] : null,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              CapsLabel(s.t('repeat')),
              Seg(
                options: [s.t('rep_day'), s.t('rep_week'), s.t('rep_month')],
                index: _period.index,
                onChanged: (i) => setState(() {
                  _period = GoalPeriod.values[i];
                  _times = _period == GoalPeriod.month ? _times.clamp(1, 28) : _times.clamp(1, 7);
                }),
              ),
              const SizedBox(height: 12),
              if (_period == GoalPeriod.day)
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  for (var d = 1; d <= 7; d++)
                    _Round(
                      label: s.weekdays1[d - 1],
                      on: _days.contains(d),
                      color: c,
                      onTap: () => setState(() {
                        if (_days.contains(d)) {
                          if (_days.length > 1) _days.remove(d);
                        } else {
                          _days.add(d);
                        }
                      }),
                    ),
                ])
              else if (_period == GoalPeriod.week)
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  for (var n = 1; n <= 7; n++) _Round(label: '$n', on: _times == n, color: c, onTap: () => setState(() => _times = n)),
                ])
              else
                PCard(
                  radius: 18,
                  padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
                  child: Row(children: [
                    Expanded(child: Text(s.t('times_month', {'n': '$_times'}), style: PixiText.w(15.5, 600))),
                    _Step('−', onTap: _times > 1 ? () => setState(() => _times--) : null),
                    const SizedBox(width: 6),
                    _Step('+', onTap: _times < 28 ? () => setState(() => _times++) : null),
                  ]),
                ),
              if (_period == GoalPeriod.week)
                Padding(padding: const EdgeInsets.only(top: 8, left: 4), child: Text(s.t('times_week', {'n': '$_times'}), style: PixiText.label())),
              const SizedBox(height: 14),
              PCard(
                radius: 18,
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                child: Row(children: [
                  const IconTile('bell', iconSize: 19),
                  const SizedBox(width: 12),
                  Expanded(child: Text(s.t('reminder'), style: PixiText.w(15.5, 600))),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _pickTime,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      child: Text(s.time(_time.hour, _time.minute), style: PixiText.w(15.5, 700, color: _reminder ? PixiColors.ink : PixiColors.muted)),
                    ),
                  ),
                  PToggle(value: _reminder, color: c, onChanged: _toggleReminder),
                ]),
              ),
              const SizedBox(height: 8),
              PCard(
                radius: 18,
                onTap: _pickCategory,
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                child: Row(children: [
                  const IconTile('grid'),
                  const SizedBox(width: 12),
                  Expanded(child: Text(s.t('category'), style: PixiText.w(15.5, 600))),
                  Text(_category.isEmpty ? s.t('none') : _category, style: PixiText.w(15.5, 700, color: PixiColors.muted)),
                  const SizedBox(width: 6),
                  const PixiIcon('fwd', size: 15, stroke: 2.2, color: PixiColors.faint),
                ]),
              ),
              const SizedBox(height: 16),
              PrimaryBtn(label: s.t(_isNew ? 'create_habit' : 'save'), color: c, onTap: can ? _save : null),
              if (!_isNew) ...[
                const SizedBox(height: 6),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  _Link(s.t('archive'), color: PixiColors.muted, weight: 600, onTap: _archive),
                  const SizedBox(width: 22),
                  _Link(s.t('delete'), color: PixiColors.danger, weight: 600, onTap: _delete),
                ]),
              ],
            ]),
          ),
        ),
      ]),
    );
  }
}

class _Link extends StatelessWidget {
  const _Link(this.text, {required this.color, this.onTap, this.weight = 700});
  final String text;
  final Color color;
  final int weight;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 9), child: Text(text, style: PixiText.w(16, weight, color: color))),
      );
}

/// Round chip for a weekday or a number.
class _Round extends StatelessWidget {
  const _Round({required this.label, required this.on, required this.color, required this.onTap});
  final String label;
  final bool on;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          width: 42,
          height: 42,
          decoration: BoxDecoration(shape: BoxShape.circle, color: on ? color : Colors.white),
          alignment: Alignment.center,
          child: Text(label, style: PixiText.w(14, 700, color: on ? Colors.white : PixiColors.muted)),
        ),
      );
}

class _Step extends StatelessWidget {
  const _Step(this.sign, {this.onTap});
  final String sign;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                onTap!();
              },
        child: Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(color: PixiColors.soft, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: Text(sign, style: PixiText.w(20, 600, color: onTap == null ? PixiColors.faint : PixiColors.ink)),
        ),
      );
}

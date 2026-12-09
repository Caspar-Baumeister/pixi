import 'package:flutter/cupertino.dart' show CupertinoDatePicker, CupertinoDatePickerMode, CupertinoTextThemeData, CupertinoTheme, CupertinoThemeData;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/icons.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import '../data/providers.dart';
import '../features/premium/paywall_screen.dart';
import '../models/habit.dart';
import '../services/notification_service.dart';
import 'ui.dart';

/// The reminders of one habit as a list: tap one to change or remove it,
/// add another one below. One per habit is free, [kMaxReminders] with Pro.
///
/// Used in the habit sheet and on the reminders page of the settings.
class RemindersEditor extends ConsumerWidget {
  const RemindersEditor({super.key, required this.reminders, required this.onChanged, required this.color, required this.defaultDays, this.quietHint = false});

  final List<Reminder> reminders;
  final ValueChanged<List<Reminder>> onChanged;

  /// The habit's colour, for the chips of the sheet.
  final Color color;

  /// The weekdays a new reminder starts with: the habit's own days.
  final List<int> defaultDays;

  /// Says below the list that a reminder stays quiet once the day is done.
  final bool quietHint;

  /// Times a new reminder suggests, in this order: the evening first.
  static const _suggestions = [(20, 0), (8, 0), (13, 0)];

  static List<Reminder> _sorted(List<Reminder> list) => [...list]..sort((a, b) => (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute));

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final s = S.of(context);
    if (!ref.read(isPremiumProvider) && reminders.length >= kFreeReminderLimit) {
      await Navigator.of(context).push(MaterialPageRoute(fullscreenDialog: true, builder: (_) => const PaywallScreen(source: 'reminder_limit')));
      if (!context.mounted || !ref.read(isPremiumProvider)) return;
    }
    // the first reminder is the moment to ask for notifications
    final ok = await NotificationService.instance.requestPermission();
    if (!context.mounted) return;
    if (!ok) {
      showPixiSnack(context, s.t('notif_denied'));
      return;
    }
    final free = _suggestions.where((t) => !reminders.any((r) => r.hour == t.$1 && r.minute == t.$2)).firstOrNull ?? _suggestions.first;
    final edit = await ReminderSheet.show(context, reminder: Reminder(hour: free.$1, minute: free.$2, days: defaultDays), color: color, isNew: true);
    if (edit?.reminder != null) onChanged(_sorted([...reminders, edit!.reminder!]));
  }

  Future<void> _edit(BuildContext context, int i) async {
    final edit = await ReminderSheet.show(context, reminder: reminders[i], color: color);
    if (edit == null) return;
    final list = [...reminders];
    edit.reminder == null ? list.removeAt(i) : list[i] = edit.reminder!;
    onChanged(_sorted(list));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context), locked = !ref.watch(isPremiumProvider) && reminders.length >= kFreeReminderLimit;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (var i = 0; i < reminders.length; i++)
        PCard(
          radius: 18,
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          onTap: () => _edit(context, i),
          child: Row(children: [
            const IconTile('bell', iconSize: 19),
            const SizedBox(width: 12),
            Text(s.time(reminders[i].hour, reminders[i].minute), style: PixiText.w(15.5, 700)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(s.weekdayList(reminders[i].days), textAlign: TextAlign.right, maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.w(14.5, 600, color: PixiColors.muted)),
            ),
            const SizedBox(width: 6),
            const PixiIcon('fwd', size: 15, stroke: 2.2, color: PixiColors.faint),
          ]),
        ),
      if (reminders.length < kMaxReminders)
        PCard(
          radius: 18,
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          onTap: () => _add(context, ref),
          child: Row(children: [
            IconTile(reminders.isEmpty ? 'bell' : 'plus', iconSize: 19),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                Text(s.t('rem_add'), maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.w(15.5, 600)),
                if (locked) Text(s.t('rem_pro'), maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.label(size: 12.5)),
              ]),
            ),
            const SizedBox(width: 6),
            // the tile already carries the plus once there are reminders
            if (locked || reminders.isEmpty) PixiIcon(locked ? 'lock' : 'plus', size: locked ? 17 : 16, stroke: locked ? 1.8 : 2.2, color: PixiColors.faint),
          ]),
        ),
      if (quietHint && reminders.isNotEmpty) Padding(padding: const EdgeInsets.fromLTRB(4, 8, 4, 0), child: Text(s.t('rem_quiet'), style: PixiText.label(size: 12.5))),
    ]);
  }
}

/// What [ReminderSheet] hands back: the reminder as it was set, or none when
/// it was removed.
class ReminderEdit {
  const ReminderEdit(this.reminder);
  final Reminder? reminder;
}

/// One reminder: the time on a wheel, the weekdays as chips. Also picks the
/// time of the daily check-in, without the weekdays.
class ReminderSheet extends StatefulWidget {
  const ReminderSheet({super.key, required this.reminder, required this.color, this.isNew = false, this.title, this.showDays = true});

  final Reminder reminder;
  final Color color;

  /// A new reminder cannot be removed yet.
  final bool isNew;
  final String? title;
  final bool showDays;

  /// null when the sheet was closed without saving.
  static Future<ReminderEdit?> show(BuildContext context, {required Reminder reminder, required Color color, bool isNew = false, String? title, bool showDays = true}) =>
      showModalBottomSheet<ReminderEdit>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        barrierColor: PixiColors.ink.withValues(alpha: .18),
        builder: (_) => ReminderSheet(reminder: reminder, color: color, isNew: isNew, title: title, showDays: showDays),
      );

  @override
  State<ReminderSheet> createState() => _ReminderSheetState();
}

class _ReminderSheetState extends State<ReminderSheet> {
  late int _hour = widget.reminder.hour, _minute = widget.reminder.minute;
  late final Set<int> _days = {...widget.reminder.days};

  void _save() => Navigator.of(context).pop(ReminderEdit(Reminder(hour: _hour, minute: _minute, days: _days.toList()..sort())));

  @override
  Widget build(BuildContext context) {
    final s = S.of(context), c = widget.color, removable = !widget.isNew && widget.showDays;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 14 + MediaQuery.of(context).padding.bottom),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SheetGrab(),
        SizedBox(
          height: 40,
          child: Row(children: [
            _Link(s.t('cancel'), color: PixiColors.muted, weight: 600, onTap: () => Navigator.of(context).pop()),
            Expanded(child: Text(widget.title ?? s.t(widget.isNew ? 'rem_new' : 'reminder'), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.title())),
            _Link(s.t('save'), color: c, onTap: _save),
          ]),
        ),
        const SizedBox(height: 10),
        PCard(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: SizedBox(
            height: 148,
            child: CupertinoTheme(
              data: CupertinoThemeData(textTheme: CupertinoTextThemeData(dateTimePickerTextStyle: PixiText.w(22, 600))),
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.time,
                use24hFormat: true,
                itemExtent: 36,
                initialDateTime: DateTime(2024, 1, 1, _hour, _minute),
                onDateTimeChanged: (d) {
                  _hour = d.hour;
                  _minute = d.minute;
                },
              ),
            ),
          ),
        ),
        if (widget.showDays) ...[
          CapsLabel(s.t('rem_days')),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            for (var d = 1; d <= 7; d++)
              DayChip(
                label: s.weekdays1[d - 1],
                on: _days.contains(d),
                color: c,
                onTap: () => setState(() {
                  if (!_days.contains(d)) {
                    _days.add(d);
                  } else if (_days.length > 1) {
                    _days.remove(d);
                  }
                }),
              ),
          ]),
        ],
        const SizedBox(height: 18),
        PrimaryBtn(label: s.t('save'), color: c, onTap: _save),
        if (removable)
          Center(child: _Link(s.t('remove'), color: PixiColors.danger, weight: 600, onTap: () => Navigator.of(context).pop(const ReminderEdit(null)))),
      ]),
    );
  }
}

/// Round chip for a weekday.
class DayChip extends StatelessWidget {
  const DayChip({super.key, required this.label, required this.on, required this.color, required this.onTap});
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

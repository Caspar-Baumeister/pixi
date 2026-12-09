import 'dart:ui';

import '../models/habit.dart';
import 'dates.dart';
import 'strings.dart';

/// iOS keeps at most 64 pending notifications per app. Pixi stays a little
/// below that.
const int kNotificationBudget = 60;

/// How many days ahead reminders are planned at most. Fewer when the budget
/// is used up earlier.
const int kReminderHorizon = 60;

/// One notification to schedule: a single one at a fixed time.
class PlannedNotification {
  const PlannedNotification({required this.id, required this.when, required this.title, required this.body, this.habitId});

  /// The same for the same day, habit and reminder on every run.
  final int id;

  /// Local time.
  final DateTime when;
  final String title;
  final String body;

  /// null for the daily check-in.
  final String? habitId;

  /// Everything that makes two notifications the same one.
  String get signature => '$id|${when.toIso8601String()}|$title|$body';

  @override
  String toString() => signature;
}

/// Which notifications should be waiting on the phone at [now]: the
/// reminders of the habits and the daily check-in, as single notifications
/// for the next days, the nearest first, at most [budget] of them.
///
/// Repeating notifications cannot leave out a day, single ones can. So
/// today's reminder of a habit is simply not in the plan once today is done,
/// and the app plans again whenever something changes (and on every start
/// and return), which moves the window forward.
///
///  - A habit that is done today stays silent today. So does a weekly or
///    monthly goal that is already reached for its week or month.
///  - A quit habit has nothing to do, so its reminders are a daily nudge
///    and are never silenced.
///  - The check-in is one notification a day for all habits. It stays
///    silent today when everything planned for today is done.
List<PlannedNotification> reminderPlan(
  AppData data, {
  required DateTime now,
  String lang = 'en',
  int budget = kNotificationBudget,
  int horizon = kReminderHorizon,
}) {
  final s = S(Locale(lang)), today = DateTime(now.year, now.month, now.day), habits = data.active, set = data.settings;
  final out = <PlannedNotification>[];
  if (budget <= 0) return out;
  for (var i = 0; i < horizon && out.length < budget; i++) {
    final day = Dates.addDays(today, i), ofDay = <PlannedNotification>[];
    for (var k = 0; k < habits.length; k++) {
      final h = habits[k];
      if (h.reminders.isEmpty || !_wantsReminder(data, h, day)) continue;
      for (var r = 0; r < h.reminders.length && r < kMaxReminders; r++) {
        final rem = h.reminders[r];
        if (!rem.days.contains(day.weekday)) continue;
        final when = DateTime(day.year, day.month, day.day, rem.hour, rem.minute);
        if (!when.isAfter(now)) continue;
        ofDay.add(PlannedNotification(
          id: _id(day, k * 4 + r),
          when: when,
          title: h.name,
          body: h.note.trim().isNotEmpty ? h.note.trim() : s.t(h.quit ? 'rem_body_quit' : 'rem_body'),
          habitId: h.id,
        ));
      }
    }
    if (set.checkIn && checkInDue(data, day)) {
      final when = DateTime(day.year, day.month, day.day, set.checkInHour, set.checkInMinute);
      if (when.isAfter(now)) {
        ofDay.add(PlannedNotification(
          id: _id(day, 99999),
          when: when,
          title: s.t('checkin'),
          body: set.checkInText.trim().isEmpty ? s.t('checkin_default') : set.checkInText.trim(),
        ));
      }
    }
    ofDay.sort((a, b) => a.when != b.when ? a.when.compareTo(b.when) : a.id.compareTo(b.id));
    out.addAll(ofDay);
  }
  return out.length > budget ? out.sublist(0, budget) : out;
}

/// True when the daily check-in has something to ask about on [day]: a
/// planned habit is still open. On a day with nothing planned it comes when
/// there is a quit habit to look back on.
bool checkInDue(AppData data, DateTime day) {
  var planned = 0, open = 0, quit = 0;
  for (final h in data.active) {
    if (h.quit) {
      quit++;
    } else if (_planned(data, h, day)) {
      planned++;
      if (!data.isDone(h.id, day)) open++;
    }
  }
  return open > 0 || (planned == 0 && quit > 0);
}

/// A reminder of [h] makes sense on [day]: always for a quit habit, else
/// while the day is planned and not done yet.
bool _wantsReminder(AppData data, Habit h, DateTime day) {
  if (h.quit) return true;
  if (data.isDone(h.id, day)) return false;
  return h.period == GoalPeriod.day || _planned(data, h, day);
}

/// [h] asks for something on [day]: one of its weekdays, or a weekly or
/// monthly goal that the other days of that week or month have not reached.
bool _planned(AppData data, Habit h, DateTime day) {
  if (h.period == GoalPeriod.day) return h.scheduledOn(day);
  final done = data.doneOf(h.id), key = Dates.key(day);
  var n = 0;
  if (h.period == GoalPeriod.week) {
    final monday = Dates.monday(day);
    for (var i = 0; i < 7; i++) {
      final k = Dates.key(Dates.addDays(monday, i));
      if (k != key && done.contains(k)) n++;
    }
  } else {
    final prefix = key.substring(0, 8);
    for (final k in done) {
      if (k != key && k.startsWith(prefix)) n++;
    }
  }
  return n < h.times;
}

/// Day and slot in one number that fits 32 bits.
int _id(DateTime day, int slot) => (DateTime.utc(day.year, day.month, day.day).difference(DateTime.utc(2020)).inDays % 10000) * 100000 + slot.clamp(0, 99999);

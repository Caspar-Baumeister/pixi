import 'dart:math';

import '../models/habit.dart';
import 'dates.dart';

/// Numbers of one habit. Streaks count in the habit's own unit: days for
/// daily habits, weeks for "per week", months for "per month".
///
/// [done] is always what AppData.doneOf gives: the days that count. For a
/// quit habit these are the clean days, so its streak is the number of days
/// since the last slip and its rate the share of clean days. The one thing
/// that differs: a day without a check mark may still get one today, a slip
/// today has happened, so it ends the streak and counts in the rate.
class HabitStats {
  const HabitStats({
    this.total = 0,
    this.current = 0,
    this.best = 0,
    this.rate = 0,
    this.weekdayDone = const [0, 0, 0, 0, 0, 0, 0],
    this.weekdayPoss = const [0, 0, 0, 0, 0, 0, 0],
  });

  /// Days done (in [year] when one was given).
  final int total;
  final int current;
  final int best;

  /// 0..1, share of the planned days (or planned times) that were done.
  final double rate;
  final List<int> weekdayDone;
  final List<int> weekdayPoss;
}

/// First day that counts: the day the habit was created, or the first day
/// that was filled in afterwards for the time before.
DateTime firstDay(Habit h, Set<String> done) {
  var first = Dates.parse(h.createdOn);
  for (final k in done) {
    if (k.compareTo(Dates.key(first)) < 0) first = Dates.parse(k);
  }
  return first;
}

HabitStats habitStats(Habit h, Set<String> done, {DateTime? today, int? year}) {
  final now = today ?? Dates.today();
  final start = firstDay(h, done);
  if (start.isAfter(now)) return const HabitStats();
  var total = 0, run = 0, best = 0, hit = 0, poss = 0;
  final wdDone = List<int>.filled(7, 0), wdPoss = List<int>.filled(7, 0);
  bool inYear(DateTime d) => year == null || d.year == year;

  if (h.period == GoalPeriod.day) {
    for (var d = start; !d.isAfter(now); d = Dates.addDays(d, 1)) {
      final isDone = done.contains(Dates.key(d)), sched = h.scheduledOn(d), isToday = Dates.sameDay(d, now);
      if (isDone) {
        run++;
        best = max(best, run);
        if (inYear(d)) total++;
      } else if (sched && (!isToday || h.quit)) {
        // an open today can still be done; a slip today has happened
        run = 0;
      }
      if (inYear(d) && (sched || isDone) && (!isToday || isDone || h.quit)) {
        poss++;
        wdPoss[d.weekday - 1]++;
        if (isDone) {
          hit++;
          wdDone[d.weekday - 1]++;
        }
      }
    }
  } else {
    // buckets: weeks (by their Monday) or months
    int bucket(DateTime d) {
      if (h.period == GoalPeriod.month) return d.year * 12 + d.month;
      final m = Dates.monday(d);
      return DateTime.utc(m.year, m.month, m.day).difference(DateTime.utc(2000, 1, 3)).inDays ~/ 7;
    }

    final nowBucket = bucket(now);
    var cur = bucket(start), cnt = 0;
    var curInYear = inYear(start);
    void close(bool isCurrent) {
      if (cnt >= h.times) {
        run++;
        best = max(best, run);
      } else if (!isCurrent) {
        run = 0;
      }
      if (curInYear) {
        hit += min(cnt, h.times);
        poss += isCurrent ? min(cnt, h.times) : h.times;
      }
    }

    for (var d = start; !d.isAfter(now); d = Dates.addDays(d, 1)) {
      final b = bucket(d);
      if (b != cur) {
        close(false);
        cur = b;
        cnt = 0;
        curInYear = inYear(d);
      }
      final isDone = done.contains(Dates.key(d));
      if (inYear(d)) wdPoss[d.weekday - 1]++;
      if (isDone) {
        cnt++;
        if (inYear(d)) {
          total++;
          wdDone[d.weekday - 1]++;
        }
      }
    }
    close(cur == nowBucket);
  }
  return HabitStats(
    total: total,
    current: run,
    best: best,
    rate: poss == 0 ? 0 : hit / poss,
    weekdayDone: wdDone,
    weekdayPoss: wdPoss,
  );
}

/// One year of a habit for the circle: -1 neutral (future, before the start,
/// not planned), 0 planned but open, 1 done.
List<int> yearStates(Habit h, Set<String> done, int year, {DateTime? today}) {
  final now = today ?? Dates.today(), n = Dates.daysInYear(year), start = firstDay(h, done);
  final out = List<int>.filled(n, -1);
  for (var i = 0; i < n; i++) {
    final d = Dates.fromDayOfYear(year, i);
    if (done.contains(Dates.key(d))) {
      out[i] = 1;
    } else if (!d.isAfter(now) && !d.isBefore(start) && h.period == GoalPeriod.day && h.scheduledOn(d)) {
      out[i] = 0;
    }
  }
  return out;
}

/// How strongly the done days of one year were done, for the shades of the
/// circle: per day 0 (not done), 1 light, 2 medium, 3 full. [levels] holds
/// the light and medium days (AppData.levelsOf).
List<int> yearStrength(Set<String> done, Map<String, int> levels, int year) {
  final out = List<int>.filled(Dates.daysInYear(year), 0), prefix = '$year-';
  for (final k in done) {
    if (!k.startsWith(prefix)) continue;
    final l = levels[k], i = Dates.dayOfYear(Dates.parse(k));
    if (i < out.length) out[i] = l == 1 || l == 2 ? l! : 3;
  }
  return out;
}

/// All habits of one year together.
class Overview {
  const Overview({
    required this.levels,
    required this.checkins,
    required this.perfectDays,
    required this.bestStreak,
    required this.rate,
    required this.weekdayRate,
  });

  /// Per day: -1 nothing planned, 0 nothing done, 1..4 share of the planned habits done.
  final List<int> levels;
  final int checkins;
  final int perfectDays;
  final int bestStreak;
  final double rate;

  /// Monday first, 0..1.
  final List<double> weekdayRate;

  int get bestWeekday {
    var b = 0;
    for (var i = 1; i < 7; i++) {
      if (weekdayRate[i] > weekdayRate[b]) b = i;
    }
    return b;
  }
}

Overview overview(AppData data, int year, {DateTime? today}) {
  final now = today ?? Dates.today(), n = Dates.daysInYear(year), habits = data.active;
  final levels = List<int>.filled(n, -1), wdC = List<int>.filled(7, 0), wdP = List<int>.filled(7, 0);
  final first = {for (final h in habits) h.id: firstDay(h, data.doneOf(h.id))};
  var checkins = 0, perfect = 0, sumC = 0, sumP = 0;
  for (var i = 0; i < n; i++) {
    final d = Dates.fromDayOfYear(year, i);
    if (d.isAfter(now)) break;
    final key = Dates.key(d), isToday = Dates.sameDay(d, now);
    var c = 0, p = 0, planned = 0;
    for (final h in habits) {
      if (d.isBefore(first[h.id]!)) continue;
      final isDone = data.doneOf(h.id).contains(key);
      if (h.period == GoalPeriod.day && h.scheduledOn(d)) {
        planned++;
        if (!isToday || isDone || h.quit) p++;
      } else if (isDone) {
        p++;
      }
      if (isDone) c++;
    }
    checkins += c;
    if (p == 0) continue;
    c = min(c, p);
    levels[i] = c == 0 ? 0 : 1 + min(3, (c / p * 4 - .001).floor());
    if (planned > 0 && c == p && !(isToday && c < planned)) perfect++;
    sumC += c;
    sumP += p;
    wdC[d.weekday - 1] += c;
    wdP[d.weekday - 1] += p;
  }
  var best = 0;
  for (final h in habits) {
    if (h.period == GoalPeriod.day) best = max(best, habitStats(h, data.doneOf(h.id), today: now).best);
  }
  return Overview(
    levels: levels,
    checkins: checkins,
    perfectDays: perfect,
    bestStreak: best,
    rate: sumP == 0 ? 0 : sumC / sumP,
    weekdayRate: [for (var i = 0; i < 7; i++) wdP[i] == 0 ? 0 : wdC[i] / wdP[i]],
  );
}

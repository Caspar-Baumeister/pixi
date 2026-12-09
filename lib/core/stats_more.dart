import 'dart:math';

import '../models/habit.dart';
import 'dates.dart';
import 'stats.dart';

/// More numbers for the statistics screen and the year in review: per month,
/// all habits together, how strongly days were done, the longest run.
///
/// Pure functions. Success days are only ever read through
/// [AppData.doneOf], so habits whose days are derived there work as well.

/// Last day of [year] that counts: today in the running year, 31 December in
/// a year that is over.
DateTime yearEnd(int year, DateTime today) => year < today.year ? DateTime(year, 12, 31) : today;

/// Years that have data, newest first: from the first day any active habit
/// counts up to the running year. Never a future year.
List<int> dataYears(AppData data, DateTime today) {
  var first = today.year;
  for (final h in data.active) {
    first = min(first, firstDay(h, data.doneOf(h.id)).year);
  }
  return [for (var y = today.year; y >= first; y--) y];
}

/// Done days of one habit in each month of [year], January first.
List<int> monthCounts(Set<String> done, int year) {
  final out = List<int>.filled(12, 0), prefix = '${year.toString().padLeft(4, '0')}-';
  for (final k in done) {
    if (!k.startsWith(prefix) || k.length < 7) continue;
    final m = int.tryParse(k.substring(5, 7)) ?? 0;
    if (m >= 1 && m <= 12) out[m - 1]++;
  }
  return out;
}

/// Share of the planned days of each month that were done, 0..1. Null where
/// a month has no planned day: before the habit began, in the future, and
/// for goals per week or per month, which have no fixed days. A quit habit
/// is planned for every day, today included (a slip today has happened).
List<double?> monthRates(Habit h, Set<String> done, int year, {DateTime? today}) {
  final now = today ?? Dates.today(), out = List<double?>.filled(12, null);
  if (h.period != GoalPeriod.day && !h.quit) return out;
  final start = firstDay(h, done), hit = List<int>.filled(12, 0), poss = List<int>.filled(12, 0);
  final n = Dates.daysInYear(year);
  for (var i = 0; i < n; i++) {
    final d = Dates.fromDayOfYear(year, i);
    if (d.isAfter(now)) break;
    if (d.isBefore(start)) continue;
    final isDone = done.contains(Dates.key(d)), isToday = Dates.sameDay(d, now);
    if ((h.scheduledOn(d) || isDone) && (!isToday || isDone || h.quit)) {
      poss[d.month - 1]++;
      if (isDone) hit[d.month - 1]++;
    }
  }
  for (var m = 0; m < 12; m++) {
    if (poss[m] > 0) out[m] = hit[m] / poss[m];
  }
  return out;
}

/// Shade of a day in the circle of all habits: -1 nothing planned, 0 nothing
/// done, 1 to 4 by the share of the planned habits that were done.
int shareLevel(double share) {
  if (share < 0) return -1;
  if (share == 0) return 0;
  return 1 + min(3, (share * 4 - .001).floor());
}

/// All active habits of one year together.
class AllYear {
  const AllYear({
    required this.shares,
    required this.checkins,
    required this.activeDays,
    required this.perfectDays,
    required this.rate,
    required this.months,
    required this.monthRate,
    required this.weekdayRate,
    required this.weekdayPlanned,
  });

  /// Per day of the year: -1 nothing planned (or a day still to come), else
  /// the share of that day's planned habits that were done, 0..1.
  final List<double> shares;

  /// Every check mark of the year, all habits added up.
  final int checkins;

  /// Days with at least one check mark.
  final int activeDays;

  /// Days on which everything planned was done.
  final int perfectDays;

  /// Check marks on planned days through planned days, all habits added up.
  final double rate;

  /// Check marks per month.
  final List<int> months;

  /// Share done per month, null where nothing was planned.
  final List<double?> monthRate;

  /// Monday first, 0..1.
  final List<double> weekdayRate;

  /// Monday first: whether anything was planned on that weekday at all.
  final List<bool> weekdayPlanned;

  /// The circle of all habits: [shares] as shades.
  List<int> get levels => [for (final v in shares) shareLevel(v)];

  int get bestWeekday {
    var b = 0;
    for (var i = 1; i < 7; i++) {
      if (weekdayRate[i] > weekdayRate[b]) b = i;
    }
    return b;
  }
}

/// A habit planned for a day counts as planned on it; a habit with a goal
/// per week or month counts on the days it was done. Today only counts for
/// what is already done, so an open morning does not pull the numbers down
/// (a quit habit counts today as well: its day is clean until a slip).
AllYear allYear(AppData data, int year, {DateTime? today}) {
  final now = today ?? Dates.today(), n = Dates.daysInYear(year), habits = data.active;
  final done = {for (final h in habits) h.id: data.doneOf(h.id)};
  final first = {for (final h in habits) h.id: firstDay(h, done[h.id]!)};
  final shares = List<double>.filled(n, -1), months = List<int>.filled(12, 0);
  final mC = List<int>.filled(12, 0), mP = List<int>.filled(12, 0), wdC = List<int>.filled(7, 0), wdP = List<int>.filled(7, 0);
  var checkins = 0, active = 0, perfect = 0, sumC = 0, sumP = 0;
  for (var i = 0; i < n; i++) {
    final d = Dates.fromDayOfYear(year, i);
    if (d.isAfter(now)) break;
    final key = Dates.key(d), isToday = Dates.sameDay(d, now);
    var c = 0, p = 0, planned = 0;
    for (final h in habits) {
      final isDone = done[h.id]!.contains(key);
      if (isDone) c++;
      if (d.isBefore(first[h.id]!)) continue;
      if (h.quit || (h.period == GoalPeriod.day && h.scheduledOn(d))) {
        planned++;
        if (!isToday || isDone || h.quit) p++;
      } else if (isDone) {
        p++;
      }
    }
    checkins += c;
    months[d.month - 1] += c;
    if (c > 0) active++;
    if (p == 0) continue;
    c = min(c, p);
    shares[i] = c / p;
    if (planned > 0 && c == p && !(isToday && c < planned)) perfect++;
    sumC += c;
    sumP += p;
    mC[d.month - 1] += c;
    mP[d.month - 1] += p;
    wdC[d.weekday - 1] += c;
    wdP[d.weekday - 1] += p;
  }
  return AllYear(
    shares: shares,
    checkins: checkins,
    activeDays: active,
    perfectDays: perfect,
    rate: sumP == 0 ? 0 : sumC / sumP,
    months: months,
    monthRate: [for (var m = 0; m < 12; m++) mP[m] == 0 ? null : mC[m] / mP[m]],
    weekdayRate: [for (var i = 0; i < 7; i++) wdP[i] == 0 ? 0 : wdC[i] / wdP[i]],
    weekdayPlanned: [for (var i = 0; i < 7; i++) wdP[i] > 0],
  );
}

/// A streak: where it stands on its last day and the longest one so far.
class Streak {
  const Streak({this.current = 0, this.best = 0});
  final int current, best;
}

/// The streak of all habits together: days in a row with at least one check
/// mark, counted up to [end]. When [end] is today and nothing is ticked yet,
/// the run of the days before still stands.
Streak activeStreak(AppData data, DateTime end, {bool endIsToday = true}) {
  final days = <String>{};
  DateTime? first;
  for (final h in data.active) {
    final done = data.doneOf(h.id);
    if (done.isEmpty) continue;
    days.addAll(done);
    final f = firstDay(h, done);
    if (first == null || f.isBefore(first)) first = f;
  }
  if (first == null || first.isAfter(end)) return const Streak();
  var run = 0, best = 0;
  for (var d = first; !d.isAfter(end); d = Dates.addDays(d, 1)) {
    if (days.contains(Dates.key(d))) {
      run++;
      best = max(best, run);
    } else if (!(endIsToday && Dates.sameDay(d, end))) {
      run = 0;
    }
  }
  return Streak(current: run, best: best);
}

/// How strongly the done days of [year] were done: [light, medium, full].
/// [levels] holds the light and medium days (AppData.levelsOf).
List<int> strengthCounts(Set<String> done, Map<String, int> levels, int year) {
  final out = [0, 0, 0], prefix = '${year.toString().padLeft(4, '0')}-';
  for (final k in done) {
    if (!k.startsWith(prefix)) continue;
    final l = levels[k];
    out[l == 1 ? 0 : (l == 2 ? 1 : 2)]++;
  }
  return out;
}

/// [strengthCounts] of all active habits added up.
List<int> strengthCountsAll(AppData data, int year) {
  final out = [0, 0, 0];
  for (final h in data.active) {
    final c = strengthCounts(data.doneOf(h.id), data.levelsOf(h.id), year);
    for (var i = 0; i < 3; i++) {
      out[i] += c[i];
    }
  }
  return out;
}

/// Counts as shares that add up to 1 (all zero when there is nothing).
List<double> asShares(List<int> counts) {
  final sum = counts.fold<int>(0, (a, b) => a + b);
  return [for (final c in counts) sum == 0 ? 0 : c / sum];
}

/// Index of the largest value, the first one on a tie; null when all are zero.
int? bestIndex(List<int> values) {
  int? b;
  for (var i = 0; i < values.length; i++) {
    if (values[i] > 0 && (b == null || values[i] > values[b])) b = i;
  }
  return b;
}

/// The longest run of a habit that touches a year.
class Run {
  const Run({required this.length, this.period = GoalPeriod.day, this.start, this.end});

  /// In the habit's own unit: days, weeks or months.
  final int length;
  final GoalPeriod period;

  /// First and last done day. Only for daily habits.
  final DateTime? start, end;
}

/// Longest run of [h] that reaches into [year], counted up to [end]. A day
/// the habit is not planned for does not break a run (as in [habitStats]).
/// A run that began the year before counts in full.
Run? longestRun(Habit h, Set<String> done, int year, DateTime end) {
  if (h.period != GoalPeriod.day && !h.quit) {
    final best = habitStats(h, done, today: end).best;
    return best > 0 ? Run(length: best, period: h.period) : null;
  }
  final start = firstDay(h, done);
  Run? best;
  var run = 0;
  DateTime? runStart;
  for (var d = start; !d.isAfter(end); d = Dates.addDays(d, 1)) {
    if (done.contains(Dates.key(d))) {
      run++;
      runStart ??= d;
      if (d.year == year && run > (best?.length ?? 0)) best = Run(length: run, start: runStart, end: d);
    } else if (h.scheduledOn(d) && (!Dates.sameDay(d, end) || h.quit)) {
      run = 0;
      runStart = null;
    }
  }
  return best;
}

/// One habit in the year in review.
class ReviewHabit {
  const ReviewHabit({required this.habit, required this.total, required this.rate, this.run});
  final Habit habit;

  /// Days done in the year.
  final int total;

  /// Share of the planned days done in the year, 0..1.
  final double rate;
  final Run? run;
}

/// Everything the year in review tells: the story's cards read from here and
/// leave out what the year does not carry yet.
class YearReview {
  const YearReview({
    required this.year,
    required this.end,
    required this.habits,
    required this.all,
    this.streakOf,
    this.bestMonth,
    this.bestWeekday,
  });

  final int year;

  /// Last day that counts (today, or 31 December of a past year).
  final DateTime end;

  /// Active habits with at least one done day in the year, most days first.
  final List<ReviewHabit> habits;
  final AllYear all;

  /// The habit with the longest run worth showing, or null.
  final ReviewHabit? streakOf;

  /// 0..11, the month with the most check marks. Null until two months have some.
  final int? bestMonth;

  /// 0..6, Monday first. Null until there are two weeks' worth of check marks.
  final int? bestWeekday;

  int get total => all.checkins;
  bool get hasData => total > 0;

  /// Most days done; on a tie the higher rate.
  ReviewHabit? get top => habits.isEmpty ? null : habits.first;
}

YearReview yearReview(AppData data, int year, {DateTime? today}) {
  final now = today ?? Dates.today(), end = yearEnd(year, now), all = allYear(data, year, today: end);
  final habits = <ReviewHabit>[];
  for (final h in data.active) {
    final done = data.doneOf(h.id), st = habitStats(h, done, today: end, year: year);
    if (st.total == 0) continue;
    habits.add(ReviewHabit(habit: h, total: st.total, rate: st.rate, run: longestRun(h, done, year, end)));
  }
  habits.sort((a, b) => a.total != b.total ? b.total.compareTo(a.total) : b.rate.compareTo(a.rate));

  // The longest run: days first, then weeks, then months. Short ones stay out.
  ReviewHabit? streakOf;
  for (final p in GoalPeriod.values) {
    for (final r in habits) {
      final run = r.run;
      if (run == null || run.period != p || run.length < (p == GoalPeriod.day ? 3 : 2)) continue;
      if (streakOf == null || run.length > streakOf.run!.length) streakOf = r;
    }
    if (streakOf != null) break;
  }

  final monthsWithData = all.months.where((c) => c > 0).length;
  return YearReview(
    year: year,
    end: end,
    habits: habits,
    all: all,
    streakOf: streakOf,
    bestMonth: monthsWithData >= 2 ? bestIndex(all.months) : null,
    bestWeekday: all.checkins >= 14 ? all.bestWeekday : null,
  );
}

/// One circle for all habits in their own colours: per day 0 nothing done,
/// -1 still to come, else 1 + the index (into [habits]) of one of the habits
/// done that day. Which one is fixed per day, so the picture never flickers.
List<int> mixedStates(AppData data, List<Habit> habits, int year, DateTime end) {
  final n = Dates.daysInYear(year), out = List<int>.filled(n, -1);
  final done = [for (final h in habits) data.doneOf(h.id)];
  for (var i = 0; i < n; i++) {
    final d = Dates.fromDayOfYear(year, i);
    if (d.isAfter(end)) break;
    final key = Dates.key(d), on = [for (var j = 0; j < habits.length; j++) if (done[j].contains(key)) j];
    out[i] = on.isEmpty ? 0 : 1 + on[(i * 7 + i ~/ 3) % on.length];
  }
  return out;
}

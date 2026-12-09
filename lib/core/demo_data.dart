import 'dart:math';

import '../models/habit.dart';
import 'dates.dart';

/// Made-up but believable data for store screenshots, previews in the
/// first-run flow and tests: five habits with a year of check marks.
class Demo {
  Demo._();

  static List<Habit> habits({bool de = false, DateTime? today}) {
    final now = today ?? Dates.today();
    String on(int doy) => Dates.key(Dates.fromDayOfYear(now.year, min(doy, max(0, Dates.dayOfYear(now) - 20))));
    return [
      Habit(id: 'demo-walk', name: de ? 'Morgenrunde' : 'Morning walk', note: de ? '20 Minuten vor der Arbeit' : '20 minutes before work', icon: 'sun', color: 0xFFE9A13B, createdOn: on(0), reminder: true, remHour: 7, remMinute: 30, category: de ? 'Morgen' : 'Morning'),
      Habit(id: 'demo-read', name: de ? 'Lesen' : 'Read', note: de ? '10 Seiten' : '10 pages', icon: 'book', color: 0xFF2A9D94, createdOn: on(0), category: de ? 'Abend' : 'Evening'),
      Habit(id: 'demo-yoga', name: 'Yoga', note: de ? 'Dreimal pro Woche' : '3 times a week', icon: 'lotus', color: 0xFF8E5A7E, days: const [2, 4, 6], createdOn: on(33), category: de ? 'Körper' : 'Body'),
      Habit(id: 'demo-journal', name: de ? 'Tagebuch' : 'Journal', note: de ? 'Drei Zeilen am Abend' : 'Three lines at night', icon: 'pen', color: 0xFFE56B52, createdOn: on(74), reminder: true, remHour: 21, remMinute: 30, category: de ? 'Abend' : 'Evening'),
      Habit(id: 'demo-meditate', name: de ? 'Meditieren' : 'Meditate', note: de ? '10 Minuten' : '10 minutes', icon: 'leaf', color: 0xFF7FA36B, createdOn: on(12), category: de ? 'Morgen' : 'Morning'),
    ];
  }

  /// [a]: chance to keep going after a done day, [b]: chance to come back
  /// after a missed one, [tail]: current streak, [doneToday].
  static Set<String> _gen(Habit h, DateTime now, int seed, double a, double b, int tail, bool doneToday, [List<List<int>> gaps = const []]) {
    final r = Random(seed), out = <String>{}, start = Dates.parse(h.createdOn);
    var on = true;
    for (var d = start; !d.isAfter(now); d = Dates.addDays(d, 1)) {
      if (!h.scheduledOn(d)) continue;
      var pa = a, pb = b;
      final doy = Dates.dayOfYear(d);
      for (final g in gaps) {
        if (doy >= g[0] && doy <= g[1]) {
          pa = .12;
          pb = .06;
        }
      }
      on = r.nextDouble() < (on ? pa : pb);
      if (on) out.add(Dates.key(d));
    }
    // force the current streak
    var d = now, n = tail;
    if (!doneToday) {
      out.remove(Dates.key(now));
      d = Dates.addDays(d, -1);
    }
    while (n > 0 && !d.isBefore(start)) {
      if (h.scheduledOn(d)) {
        out.add(Dates.key(d));
        n--;
      }
      d = Dates.addDays(d, -1);
    }
    while (!d.isBefore(start) && !h.scheduledOn(d)) {
      d = Dates.addDays(d, -1);
    }
    if (!d.isBefore(start)) out.remove(Dates.key(d));
    return out;
  }

  static AppData data({bool de = false, DateTime? today}) {
    final now = today ?? Dates.today(), hs = habits(de: de, today: now);
    return AppData(
      habits: hs,
      done: {
        hs[0].id: _gen(hs[0], now, 11, .92, .6, 23, true, const [[44, 49]]),
        hs[1].id: _gen(hs[1], now, 23, .88, .5, 9, true),
        hs[2].id: _gen(hs[2], now, 37, .86, .55, 6, false, const [[199, 211]]),
        hs[3].id: _gen(hs[3], now, 53, .82, .34, 4, false, const [[199, 211]]),
        hs[4].id: _gen(hs[4], now, 71, .9, .42, 15, true, const [[150, 162]]),
      },
      notes: const {},
      settings: const Settings(onboardingDone: true, premium: true, feedbackShown: true, checks: 900),
    );
  }
}

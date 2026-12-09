import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pixi/core/dates.dart';
import 'package:pixi/core/demo_data.dart';
import 'package:pixi/core/export.dart';
import 'package:pixi/core/icons.dart';
import 'package:pixi/core/stats.dart';
import 'package:pixi/core/strings.dart';
import 'package:pixi/models/habit.dart';
import 'package:pixi/widgets/year_mosaic.dart';

Habit _h({GoalPeriod period = GoalPeriod.day, List<int> days = const [1, 2, 3, 4, 5, 6, 7], int times = 3, String created = '2026-01-01'}) =>
    Habit(id: 'a', name: 'Walk', icon: 'sun', color: 0xFFE9A13B, period: period, days: days, times: times, createdOn: created);

Set<String> _days(Iterable<DateTime> d) => d.map(Dates.key).toSet();

void main() {
  final today = DateTime(2026, 12, 8); // a Tuesday

  group('dates', () {
    test('day of year round trip, also across the clock change', () {
      for (final y in [2024, 2026]) {
        for (var i = 0; i < Dates.daysInYear(y); i++) {
          expect(Dates.dayOfYear(Dates.fromDayOfYear(y, i)), i);
        }
      }
      expect(Dates.daysInYear(2024), 366);
      expect(Dates.dayOfYear(DateTime(2026, 12, 31)), 364);
    });
  });

  group('daily habit', () {
    test('streak counts back from today, an open today does not break it', () {
      final done = _days([for (var i = 1; i <= 5; i++) today.subtract(Duration(days: i))]);
      expect(habitStats(_h(), done, today: today).current, 5);
      expect(habitStats(_h(), {...done, Dates.key(today)}, today: today).current, 6);
    });

    test('a missed day ends the streak, the best one stays', () {
      final done = _days([
        for (var i = 10; i <= 20; i++) DateTime(2026, 11, i),
        DateTime(2026, 12, 7),
      ]);
      final s = habitStats(_h(), done, today: today);
      expect(s.current, 1);
      expect(s.best, 11);
      expect(s.total, 12);
    });

    test('days that are not planned neither count nor break', () {
      final h = _h(days: const [1, 3, 5]); // Mon, Wed, Fri
      final done = _days([DateTime(2026, 12, 7), DateTime(2026, 12, 4), DateTime(2026, 12, 2), DateTime(2026, 11, 30)]);
      expect(habitStats(h, done, today: today).current, 4);
      final st = yearStates(h, done, 2026, today: today);
      expect(st[Dates.dayOfYear(DateTime(2026, 12, 6))], -1); // Sunday
      expect(st[Dates.dayOfYear(DateTime(2026, 12, 7))], 1);
      expect(st[Dates.dayOfYear(DateTime(2026, 11, 27))], 0); // a missed Friday
      expect(st[Dates.dayOfYear(DateTime(2026, 12, 9))], -1); // tomorrow
    });

    test('rate is done over planned days since the start, an open today is left out', () {
      final h = _h(created: '2026-12-01');
      final done = _days([DateTime(2026, 12, 1), DateTime(2026, 12, 2), DateTime(2026, 12, 3), DateTime(2026, 12, 4)]);
      expect(habitStats(h, done, today: today, year: 2026).rate, closeTo(4 / 7, 1e-9));
    });

    test('days before the habit existed stay neutral', () {
      final st = yearStates(_h(created: '2026-06-01'), {}, 2026, today: today);
      expect(st[Dates.dayOfYear(DateTime(2026, 5, 31))], -1);
      expect(st[Dates.dayOfYear(DateTime(2026, 6, 1))], 0);
    });
  });

  group('weekly habit', () {
    test('streak in weeks, the running week does not break it', () {
      final h = _h(period: GoalPeriod.week, times: 2);
      // two full weeks before this one, nothing yet this week
      final done = _days([DateTime(2026, 11, 24), DateTime(2026, 11, 26), DateTime(2026, 12, 1), DateTime(2026, 12, 5)]);
      expect(habitStats(h, done, today: today).current, 2);
      // one day in a week is not enough
      expect(habitStats(h, _days([DateTime(2026, 12, 1)]), today: today).current, 0);
    });
  });

  group('overview', () {
    test('demo year adds up', () {
      final data = Demo.data(today: today), o = overview(data, 2026, today: today);
      expect(o.levels.length, 365);
      expect(o.checkins, data.active.fold<int>(0, (a, h) => a + data.doneOf(h.id).where((d) => d.startsWith('2026')).length));
      expect(o.rate, inInclusiveRange(0, 1));
      expect(o.bestWeekday, inInclusiveRange(0, 6));
    });
  });

  group('year circle', () {
    test('one cell per day, twelve months, every cell hit by its own centre', () {
      for (final y in [2024, 2026]) {
        final g = MosaicGeo.of(y, 46, 98, 1.7);
        expect(g.cells.length, Dates.daysInYear(y));
        expect(g.monthStart.length, 13); // twelve months and the end
        for (var i = 0; i < g.cells.length; i += 7) {
          expect(g.hit(g.centres[i]), i);
        }
      }
      expect(MosaicGeo.of(2026, 46, 98, 1.7).hit(Offset.zero), isNull);
    });
  });

  group('data', () {
    test('json round trip keeps everything', () {
      final data = Demo.data(today: today);
      final back = AppData.fromJson(data.toJson());
      expect(back.habits.length, data.habits.length);
      expect(back.habits.first.toJson(), data.habits.first.toJson());
      expect(back.doneOf(data.habits[1].id), data.doneOf(data.habits[1].id));
      expect(back.settings.toJson(), data.settings.toJson());
    });

    test('csv has a header and one line per check mark', () {
      final data = Demo.data(today: today), lines = exportCsv(data).split('\n');
      expect(lines.first, 'date,habit,note,level');
      expect(lines.length - 1, data.habits.fold<int>(0, (a, h) => a + data.doneOf(h.id).length));
      // the last column is the level of the day
      final walk = data.habits.first, light = data.levelsOf(walk.id).entries.firstWhere((e) => e.value == 1).key;
      expect(lines, contains('$light,"${walk.name}","",1'));
      expect(lines, contains('${Dates.key(today)},"${walk.name}","",3'));
    });

    test('demo habits use icons that exist', () {
      for (final h in Demo.habits()) {
        expect(kIconPaths.containsKey(h.icon), isTrue, reason: h.icon);
      }
      for (final i in kHabitIcons) {
        expect(kIconPaths.containsKey(i), isTrue, reason: i);
      }
    });
  });

  group('levels', () {
    const day = '2026-12-07', other = '2026-12-06';
    final base = AppData(habits: [_h()], done: const {'a': {day, other}}, notes: const {}, settings: const Settings());

    test('a done day without a level is full, a day that is not done has none', () {
      expect(base.levelOf('a', DateTime(2026, 12, 7)), 3);
      expect(base.levelOf('a', DateTime(2026, 12, 5)), 0);
      expect(base.levelOf('nobody', DateTime(2026, 12, 7)), 0);
      expect(base.levels, isEmpty);
    });

    test('setting a level marks the day done, full is never stored', () {
      var d = base.withLevel('a', '2026-12-05', 1);
      expect(d.isDone('a', DateTime(2026, 12, 5)), isTrue);
      expect(d.levelOf('a', DateTime(2026, 12, 5)), 1);
      d = d.withLevel('a', day, 2);
      expect(d.levels, {'a': {'2026-12-05': 1, day: 2}});
      d = d.withLevel('a', day, 3);
      expect(d.levelOf('a', DateTime(2026, 12, 7)), 3);
      expect(d.levels, {'a': {'2026-12-05': 1}});
      d = d.withLevel('a', '2026-12-05', 3);
      expect(d.levels, isEmpty);
      expect(d.doneOf('a'), {day, other, '2026-12-05'});
    });

    test('taking the check mark away takes its level along', () {
      var d = base.withLevel('a', day, 1).withLevel('a', other, 2);
      d = d.withLevel('a', day, 0);
      expect(d.isDone('a', DateTime(2026, 12, 7)), isFalse);
      expect(d.levelOf('a', DateTime(2026, 12, 7)), 0);
      expect(d.levels, {'a': {other: 2}});
      // ticked again it is a full day, not the old light one
      expect(d.withLevel('a', day, 3).levelOf('a', DateTime(2026, 12, 7)), 3);
    });

    test('json round trip with levels', () {
      final d = base.withLevel('a', day, 1).withLevel('a', other, 2).withLevel('a', '2026-12-01', 3);
      final json = jsonDecode(jsonEncode(d.toJson())) as Map<String, dynamic>;
      expect(json['levels'], {'a': {day: 1, other: 2}});
      final back = AppData.fromJson(json);
      expect(back.levels, d.levels);
      expect(back.done, d.done);
      expect(back.levelOf('a', DateTime(2026, 12, 7)), 1);
      expect(back.levelOf('a', DateTime(2026, 12, 6)), 2);
      expect(back.levelOf('a', DateTime(2026, 12, 1)), 3);
    });

    test('json without levels reads as before: every done day is full', () {
      final json = jsonDecode(jsonEncode(base.toJson())) as Map<String, dynamic>..remove('levels');
      final back = AppData.fromJson(json);
      expect(back.levels, isEmpty);
      expect(back.done, base.done);
      expect(back.levelOf('a', DateTime(2026, 12, 7)), 3);
    });

    test('levels that make no sense are dropped when reading', () {
      final json = jsonDecode(jsonEncode(base.toJson())) as Map<String, dynamic>;
      json['levels'] = {
        'a': {day: 2, other: 3, '2026-11-01': 1, '2026-12-05': 'x'},
        'gone': {day: 1},
        'odd': 7,
      };
      expect(AppData.fromJson(json).levels, {'a': {day: 2}});
    });

    test('the demo year round trips and has a believable mix', () {
      final data = Demo.data(today: today), back = AppData.fromJson(jsonDecode(jsonEncode(data.toJson())) as Map<String, dynamic>);
      expect(back.levels, data.levels);
      expect(Demo.data(today: today).levels, data.levels, reason: 'the same on every run');
      for (final h in data.habits) {
        final n = data.doneOf(h.id).length, l = data.levelsOf(h.id).values;
        final light = l.where((v) => v == 1).length, medium = l.where((v) => v == 2).length;
        expect(light, greaterThan(0), reason: h.name);
        expect(medium, greaterThan(light), reason: h.name);
        expect(n - light - medium, greaterThan(n * .6), reason: '${h.name}: mostly full');
        expect(data.doneOf(h.id).containsAll(data.levelsOf(h.id).keys), isTrue);
      }
    });

    test('the numbers do not look at the level', () {
      final data = Demo.data(today: today), plain = data.copyWith(levels: const {});
      var light = plain;
      for (final h in data.habits) {
        for (final k in data.doneOf(h.id)) {
          light = light.withLevel(h.id, k, 1);
        }
      }
      for (final d in [data, light]) {
        for (final h in d.habits) {
          final a = habitStats(h, d.doneOf(h.id), today: today, year: 2026), b = habitStats(h, plain.doneOf(h.id), today: today, year: 2026);
          expect([a.total, a.current, a.best, a.rate, a.weekdayDone], [b.total, b.current, b.best, b.rate, b.weekdayDone]);
          expect(yearStates(h, d.doneOf(h.id), 2026, today: today), yearStates(h, plain.doneOf(h.id), 2026, today: today));
        }
        final o = overview(d, 2026, today: today), p = overview(plain, 2026, today: today);
        expect([o.checkins, o.perfectDays, o.bestStreak, o.rate, o.levels], [p.checkins, p.perfectDays, p.bestStreak, p.rate, p.levels]);
      }
    });

    test('strength of a year for the circle', () {
      final d = base.withLevel('a', day, 1).withLevel('a', other, 2).withLevel('a', '2026-01-01', 3).withLevel('a', '2025-12-31', 1);
      final st = yearStrength(d.doneOf('a'), d.levelsOf('a'), 2026);
      expect(st.length, 365);
      expect(st[0], 3);
      expect(st[Dates.dayOfYear(DateTime(2026, 12, 7))], 1);
      expect(st[Dates.dayOfYear(DateTime(2026, 12, 6))], 2);
      expect(st.where((v) => v > 0).length, 3);
      expect(yearStrength(d.doneOf('a'), d.levelsOf('a'), 2025).last, 1);
    });
  });

  group('strings', () {
    test('both languages have the same keys', () {
      expect(S.keysEn.difference(S.keysDe), isEmpty, reason: 'missing in German');
      expect(S.keysDe.difference(S.keysEn), isEmpty, reason: 'missing in English');
    });

    test('every key used in the code exists', () {
      final keys = S.keysEn, missing = <String>{};
      final call = RegExp(r'\.(t|n|withName)\(');
      final literal = RegExp('\'([a-z][a-z0-9_]*)\'(?!\\s*:)');
      for (final f in Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
        if (f.path.endsWith('strings.dart') || f.path.endsWith('strings_flow.dart')) continue;
        final lines = f.readAsLinesSync();
        for (var i = 0; i < lines.length; i++) {
          final m = call.firstMatch(lines[i]);
          if (m == null) continue;
          final plural = lines[i].contains('.n(');
          for (final l in literal.allMatches(lines[i].substring(m.start))) {
            final k = l[1]!;
            final ok = keys.contains(k) || (plural && keys.contains('${k}_one') && keys.contains('${k}_many'));
            // icon names and the like share lines with texts
            if (!ok && !kIconPaths.containsKey(k) && k.contains('_')) missing.add('$k (${f.path}:${i + 1})');
          }
        }
      }
      expect(missing, isEmpty);
    });

    test('no dashes as punctuation', () {
      final s = File('lib/core/strings.dart').readAsStringSync() + File('lib/core/strings_flow.dart').readAsStringSync();
      final lines = s.split('\n').where((l) => l.trimLeft().startsWith("'") && (l.contains('–') || l.contains('—') || l.contains(' - ')));
      expect(lines, isEmpty);
    });
  });
}

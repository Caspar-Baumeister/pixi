import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:pixi/core/dates.dart';
import 'package:pixi/core/demo_data.dart';
import 'package:pixi/core/export.dart';
import 'package:pixi/core/icons.dart';
import 'package:pixi/core/reminders.dart';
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

    test('csv has a header and one line per check mark or slip', () {
      final data = Demo.data(today: today), lines = exportCsv(data).split('\n');
      expect(lines.first, 'date,habit,note,level,entry');
      // a quit habit lists its slips, not its clean days
      expect(lines.length - 1, data.habits.fold<int>(0, (a, h) => a + (h.quit ? data.slipsOf(h.id).length : data.doneOf(h.id).length)));
      // the level of the day, then what the line is
      final walk = data.habits.first, light = data.levelsOf(walk.id).entries.firstWhere((e) => e.value == 1).key;
      expect(lines, contains('$light,"${walk.name}","",1,done'));
      expect(lines, contains('${Dates.key(today)},"${walk.name}","",3,done'));
      final sugar = data.habits.firstWhere((h) => h.quit), slip = data.slipsOf(sugar.id).first;
      expect(lines, contains('$slip,"${sugar.name}","",0,slip'));
      expect(lines.where((l) => l.contains('"${sugar.name}"')).length, data.slipsOf(sugar.id).length);
      // a note on a slip comes along
      final noted = data.copyWith(notes: {sugar.id: {slip: 'Birthday "cake"'}});
      expect(exportCsv(noted).split('\n'), contains('$slip,"${sugar.name}","Birthday ""cake""",0,slip'));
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
      for (final h in data.habits.where((h) => !h.quit)) {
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

  group('quit habits', () {
    // created on 1 December, slips on the 3rd and the 6th, looked at on the 8th
    const quit = Habit(id: 'q', name: 'No sugar', color: 0xFF6C8FC7, createdOn: '2026-12-01', quit: true);
    final base = AppData(habits: [quit, _h()], done: const {'a': {'2026-12-07'}}, notes: const {}, settings: const Settings(), slips: const {'q': {'2026-12-03', '2026-12-06'}}, asOf: today);

    test('doneOf gives the clean days: every day since the start up to today, minus the slips', () {
      expect(base.doneOf('q'), {'2026-12-01', '2026-12-02', '2026-12-04', '2026-12-05', '2026-12-07', '2026-12-08'});
      expect(base.isDone('q', today), isTrue);
      expect(base.isDone('q', DateTime(2026, 12, 6)), isFalse);
      expect(base.isSlip('q', DateTime(2026, 12, 6)), isTrue);
      expect(base.isDone('q', DateTime(2026, 11, 30)), isFalse, reason: 'before it began');
      expect(base.isDone('q', DateTime(2026, 12, 9)), isFalse, reason: 'tomorrow has not happened');
      // nothing of that is stored as done, and other habits read as before
      expect(base.done.containsKey('q'), isFalse);
      expect(base.doneOf('a'), {'2026-12-07'});
      expect(base.isQuit('q'), isTrue);
      expect(base.isQuit('a'), isFalse);
      expect(base.isQuit('nobody'), isFalse);
    });

    test('the clean days end on the day the data is looked at', () {
      expect(base.copyWith(asOf: DateTime(2026, 12, 10)).doneOf('q').length, 8);
      expect(base.copyWith(asOf: DateTime(2026, 12, 2)).doneOf('q'), {'2026-12-01', '2026-12-02'});
      // without a fixed day it is the day of the phone
      final live = AppData(habits: [quit.copyWith(createdOn: Dates.key(Dates.today()))], done: const {}, notes: const {}, settings: const Settings());
      expect(live.doneOf('q'), {Dates.key(Dates.today())});
    });

    test('a slip before the start moves the start back', () {
      // read from a file: the earliest slip counts as the first day
      final early = base.copyWith(slips: const {'q': {'2026-11-28', '2026-12-03'}});
      expect(early.quitStart(quit), DateTime(2026, 11, 28));
      expect(early.doneOf('q').length, 9); // 29 and 30 November, 1 to 8 December without the 3rd
      expect(early.doneOf('q').contains('2026-11-29'), isTrue);
      // entered in the app: the habit begins there from now on
      final moved = base.withSlip('q', '2026-11-28', true);
      expect(moved.habits.first.createdOn, '2026-11-28');
      expect(firstDay(moved.habits.first, moved.doneOf('q')), DateTime(2026, 11, 28));
      expect(yearStates(moved.habits.first, moved.doneOf('q'), 2026, today: today)[Dates.dayOfYear(DateTime(2026, 11, 28))], 0);
      // marking an earlier day as clean does the same
      final clean = base.withSlip('q', '2026-11-20', false);
      expect(clean.habits.first.createdOn, '2026-11-20');
      expect(clean.isDone('q', DateTime(2026, 11, 20)), isTrue);
      expect(clean.slipsOf('q'), base.slipsOf('q'));
      // inside the range nothing moves
      expect(base.withSlip('q', '2026-12-05', true).habits.first.createdOn, '2026-12-01');
    });

    test('entering a slip and taking it back', () {
      var d = base.withSlip('q', '2026-12-08', true);
      expect(d.isDone('q', today), isFalse);
      expect(d.slipsOf('q'), {'2026-12-03', '2026-12-06', '2026-12-08'});
      d = d.withSlip('q', '2026-12-08', false);
      expect(d.isDone('q', today), isTrue);
      expect(d.slipsOf('q'), base.slipsOf('q'));
      // the last slip gone leaves no empty entry
      expect(d.withSlip('q', '2026-12-03', false).withSlip('q', '2026-12-06', false).slips, isEmpty);
    });

    test('no strength levels: setting a level is clean or slip', () {
      expect(base.levelOf('q', today), 3);
      expect(base.levelOf('q', DateTime(2026, 12, 6)), 0);
      var d = base.withLevel('q', '2026-12-08', 0);
      expect(d.isSlip('q', today), isTrue);
      expect(d.done.containsKey('q'), isFalse);
      d = d.withLevel('q', '2026-12-08', 1);
      expect(d.isSlip('q', today), isFalse);
      expect(d.levels, isEmpty);
      expect(d.levelOf('q', today), 3);
    });

    test('streak is the days since the last slip, a slip today ends it', () {
      var s = habitStats(quit, base.doneOf('q'), today: today);
      expect(s.current, 2); // the 7th and the 8th
      expect(s.best, 2);
      expect(s.total, 6);
      expect(s.rate, closeTo(6 / 8, 1e-9));
      final slipped = base.withSlip('q', '2026-12-08', true);
      s = habitStats(quit, slipped.doneOf('q'), today: today);
      expect(s.current, 0);
      expect(s.best, 2);
      expect(s.rate, closeTo(5 / 8, 1e-9), reason: 'a slip today counts, an open today of a habit to build does not');
      // never slipped: every day since the start
      final clean = base.copyWith(slips: const {});
      expect(habitStats(quit, clean.doneOf('q'), today: today).current, 8);
      expect(habitStats(quit, clean.doneOf('q'), today: today).rate, 1);
      // the same day for a habit to build stays open
      expect(habitStats(_h(created: '2026-12-01'), {'2026-12-07'}, today: today).current, 1);
    });

    test('the year circle: clean days done, slips open, the rest neutral', () {
      final st = yearStates(quit, base.doneOf('q'), 2026, today: today);
      int at(int d) => st[Dates.dayOfYear(DateTime(2026, 12, d))];
      expect([at(1), at(2), at(3), at(4), at(5), at(6), at(7), at(8), at(9)], [1, 1, 0, 1, 1, 0, 1, 1, -1]);
      expect(st[Dates.dayOfYear(DateTime(2026, 11, 30))], -1);
      expect(yearStrength(base.doneOf('q'), base.levelsOf('q'), 2026).where((v) => v == 3).length, 6);
    });

    test('overview counts a quit habit like any other', () {
      final o = overview(base, 2026, today: today);
      expect(o.checkins, 7); // six clean days and the one check mark
      final slipped = overview(base.withSlip('q', '2026-12-08', true), 2026, today: today);
      expect(slipped.checkins, 6);
      expect(slipped.rate, lessThan(o.rate));
    });

    test('json round trip with slips, and files without the new fields', () {
      final d = base.copyWith(
        habits: [quit.copyWith(reminders: const [Reminder(hour: 7, minute: 5, days: [1, 3])]), _h()],
        settings: const Settings(checkIn: true, checkInHour: 19, checkInMinute: 45, checkInText: 'Evening round', slipHintShown: true),
      );
      final json = jsonDecode(jsonEncode(d.toJson())) as Map<String, dynamic>;
      expect(json['slips'], {'q': ['2026-12-03', '2026-12-06']});
      expect(((json['habits'] as List).first as Map)['quit'], isTrue);
      expect(json.containsKey('asOf'), isFalse);
      final back = AppData.fromJson(json).copyWith(asOf: today);
      expect(back.slips, d.slips);
      expect(back.habits.first.quit, isTrue);
      expect(back.habits.first.reminders, const [Reminder(hour: 7, minute: 5, days: [1, 3])]);
      expect(back.habits.last.quit, isFalse);
      expect(back.doneOf('q'), d.doneOf('q'));
      expect(back.settings.toJson(), d.settings.toJson());

      // a file from before: no slips, no quit, no reminders list, no check-in
      json.remove('slips');
      for (final h in (json['habits'] as List).cast<Map<String, dynamic>>()) {
        h
          ..remove('quit')
          ..remove('reminders');
      }
      (json['settings'] as Map<String, dynamic>)
        ..remove('checkIn')
        ..remove('checkInHour')
        ..remove('checkInMinute')
        ..remove('checkInText')
        ..remove('slipHintShown');
      final old = AppData.fromJson(json);
      expect(old.slips, isEmpty);
      expect(old.habits.every((h) => !h.quit && h.reminders.isEmpty), isTrue);
      expect(old.doneOf('a'), {'2026-12-07'});
      expect(old.doneOf('q'), isEmpty);
      expect([old.settings.checkIn, old.settings.checkInHour, old.settings.checkInMinute, old.settings.checkInText, old.settings.slipHintShown], [false, 21, 0, '', false]);
    });

    test('slips that make no sense are dropped when reading', () {
      final json = jsonDecode(jsonEncode(base.toJson())) as Map<String, dynamic>;
      json['slips'] = {
        'q': ['2026-12-03', 7, 'soon', null],
        'empty': <String>[],
        'odd': 'x',
      };
      expect(AppData.fromJson(json).slips, {'q': {'2026-12-03'}});
      json['slips'] = 'nonsense';
      expect(AppData.fromJson(json).slips, isEmpty);
    });

    test('a quit habit is always an every day habit', () {
      final h = Habit.fromJson({'id': 'x', 'quit': true, 'period': 'week', 'days': [1, 3], 'times': 2, 'createdOn': '2026-12-01'});
      expect(h.period, GoalPeriod.day);
      expect(h.days, [1, 2, 3, 4, 5, 6, 7]);
      expect(h.everyDay, isTrue);
      expect(h.scheduledOn(DateTime(2026, 12, 6)), isTrue);
    });

    test('the demo year: mostly clean, slips in small clusters, the same on every run', () {
      final data = Demo.data(today: today), sugar = data.habits.firstWhere((h) => h.quit);
      expect(data.habits.where((h) => h.quit).length, 1);
      expect(data.habits.indexOf(sugar), 5, reason: 'the other five keep their places');
      expect(sugar.name, 'No sugar after 8');
      expect(Demo.data(today: today, de: true).habits[5].name, 'Abends kein Zucker');
      final slips = data.slipsOf(sugar.id).toList()..sort(), st = habitStats(sugar, data.doneOf(sugar.id), today: today, year: 2026);
      expect(Demo.data(today: today).slips, data.slips);
      expect(data.done.containsKey(sugar.id), isFalse);
      expect(data.levelsOf(sugar.id), isEmpty);
      expect(slips.length, inInclusiveRange(8, 40));
      expect(st.rate, inInclusiveRange(.85, .98));
      expect(st.current, 12);
      expect(data.isDone(sugar.id, today), isTrue);
      // clusters: several slips have a neighbour within three days
      var close = 0;
      for (var i = 1; i < slips.length; i++) {
        if (Dates.parse(slips[i]).difference(Dates.parse(slips[i - 1])).inDays <= 3) close++;
      }
      expect(close, greaterThanOrEqualTo(3));
      // the data round trips
      final back = AppData.fromJson(jsonDecode(jsonEncode(data.toJson())) as Map<String, dynamic>).copyWith(asOf: today);
      expect(back.doneOf(sugar.id), data.doneOf(sugar.id));
    });

    test('the streak reads as days since the last slip', () {
      final en = S(const Locale('en')), de = S(const Locale('de'));
      expect(en.streak(quit, 12), '12 days clean');
      expect(en.streak(quit, 1), '1 day clean');
      expect(en.streak(quit, 0), 'Fresh start');
      expect(de.streak(quit, 12), 'Seit 12 Tagen');
      expect(de.streak(quit, 1), 'Seit 1 Tag');
      expect(de.streak(quit, 0), 'Neuer Anlauf');
      expect(en.streak(_h(), 12), '12 days');
    });
  });

  group('reminders', () {
    test('the old single reminder reads as a list of one', () {
      Map<String, dynamic> old(Map<String, dynamic> more) => {'id': 'o', 'name': 'Old', 'createdOn': '2026-01-01', ...more};
      var h = Habit.fromJson(old({'reminder': true, 'remHour': 7, 'remMinute': 30, 'days': [1, 3, 5]}));
      expect(h.reminders, const [Reminder(hour: 7, minute: 30, days: [1, 3, 5])]);
      // switched off: no reminder, whatever time was set
      expect(Habit.fromJson(old({'reminder': false, 'remHour': 7, 'remMinute': 30})).reminders, isEmpty);
      expect(Habit.fromJson(old({})).reminders, isEmpty);
      // a weekly goal was reminded every day
      h = Habit.fromJson(old({'reminder': true, 'remHour': 21, 'remMinute': 0, 'period': 'week', 'days': [2, 4]}));
      expect(h.reminders, const [Reminder(hour: 21, minute: 0)]);
      // the old default time
      expect(Habit.fromJson(old({'reminder': true})).reminders, const [Reminder(hour: 8, minute: 0)]);
      // the new list wins over the old fields, and they are not written any more
      h = Habit.fromJson(old({
        'reminder': true,
        'remHour': 7,
        'reminders': [
          {'hour': 20, 'minute': 15, 'days': [6, 7]},
        ],
      }));
      expect(h.reminders, const [Reminder(hour: 20, minute: 15, days: [6, 7])]);
      expect(h.toJson().keys, isNot(contains('remHour')));
      expect(Habit.fromJson(jsonDecode(jsonEncode(h.toJson())) as Map<String, dynamic>).reminders, h.reminders);
    });

    test('reading reminders is tolerant and stops at three', () {
      final h = Habit.fromJson({
        'id': 'r',
        'createdOn': '2026-01-01',
        'reminders': [
          {'hour': 30, 'minute': -4, 'days': [9, 3, 3, 1]},
          <String, dynamic>{},
          'x',
          {'hour': 6, 'minute': 59, 'days': <int>[]},
          {'hour': 7},
          {'hour': 8},
        ],
      });
      expect(h.reminders, const [Reminder(hour: 23, minute: 0, days: [1, 3]), Reminder(), Reminder(hour: 6, minute: 59)]);
      expect(h.reminders.length, kMaxReminders);
      expect(const Reminder().hour, 20, reason: 'a new reminder suggests the evening');
    });

    // Tuesday 8 December 2026, noon
    final noon = DateTime(2026, 12, 8, 12);
    Habit h(String id, {List<Reminder> rem = const [Reminder()], bool quit = false, GoalPeriod period = GoalPeriod.day, int times = 3, List<int> days = const [1, 2, 3, 4, 5, 6, 7], String note = '', bool archived = false}) =>
        Habit(id: id, name: 'Habit $id', note: note, color: 0xFF2A9D94, createdOn: '2026-11-01', reminders: rem, quit: quit, period: period, times: times, days: days, archived: archived);
    AppData data(List<Habit> habits, {Map<String, Set<String>> done = const {}, Settings settings = const Settings()}) =>
        AppData(habits: habits, done: done, notes: const {}, settings: settings, asOf: today);

    test('one notification per day and reminder, the nearest first', () {
      final plan = reminderPlan(data([h('a')]), now: noon);
      expect(plan.first.when, DateTime(2026, 12, 8, 20));
      expect(plan[1].when, DateTime(2026, 12, 9, 20));
      expect(plan.length, kNotificationBudget, reason: 'sixty days of one reminder');
      expect(plan.first.title, 'Habit a');
      expect(plan.first.body, 'Ready when you are.');
      expect(plan.first.habitId, 'a');
      expect(plan.map((p) => p.id).toSet().length, plan.length, reason: 'every one has its own id');
      for (var i = 1; i < plan.length; i++) {
        expect(plan[i].when.isAfter(plan[i - 1].when), isTrue);
      }
      // the same plan again gives the same ids: nothing has to be rescheduled
      expect(reminderPlan(data([h('a')]), now: noon).map((p) => p.signature), plan.map((p) => p.signature));
    });

    test('the ids are the ones the widgets take away after a tick', () {
      // ios/Shared/PixiWidgetShared.swift (silencedReminders) builds the same numbers:
      // days since 1 January 2020 times 100000, plus place in the list times four plus the reminder
      final two = [const Reminder(hour: 18), const Reminder(hour: 21)];
      final plan = reminderPlan(data([h('a'), h('b'), h('c', rem: two)], settings: const Settings(checkIn: true)), now: noon);
      final today = plan.where((p) => p.when.day == 8).toList();
      expect(today.where((p) => p.habitId == 'a').single.id, 253300000);
      expect(today.where((p) => p.habitId == 'b').single.id, 253300004);
      expect(today.where((p) => p.habitId == 'c').map((p) => p.id), [253300008, 253300009]);
      expect(today.where((p) => p.habitId == null).single.id, 253399999, reason: 'the daily check-in');
    });

    test('silent once done: today is left out, tomorrow comes as planned', () {
      final done = data([h('a'), h('b')], done: const {'a': {'2026-12-08'}});
      final plan = reminderPlan(done, now: noon);
      expect(plan.where((p) => p.habitId == 'a').first.when, DateTime(2026, 12, 9, 20));
      expect(plan.where((p) => p.habitId == 'b').first.when, DateTime(2026, 12, 8, 20));
      // unticked again, the reminder is back
      expect(reminderPlan(done.withLevel('a', '2026-12-08', 0), now: noon).where((p) => p.habitId == 'a').first.when, DateTime(2026, 12, 8, 20));
      // every level counts as done
      expect(reminderPlan(done.withLevel('b', '2026-12-08', 1), now: noon).first.when, DateTime(2026, 12, 9, 20));
    });

    test('a time that has passed today waits for tomorrow', () {
      final plan = reminderPlan(data([h('a', rem: const [Reminder(hour: 8, minute: 30), Reminder(hour: 12, minute: 0), Reminder(hour: 12, minute: 1)])]), now: noon);
      expect(plan.take(3).map((p) => p.when), [DateTime(2026, 12, 8, 12, 1), DateTime(2026, 12, 9, 8, 30), DateTime(2026, 12, 9, 12)]);
    });

    test('only on the weekdays of the reminder', () {
      final plan = reminderPlan(data([h('a', rem: const [Reminder(hour: 18, minute: 0, days: [1, 3, 5])])]), now: noon);
      expect(plan.take(4).map((p) => p.when), [DateTime(2026, 12, 9, 18), DateTime(2026, 12, 11, 18), DateTime(2026, 12, 14, 18), DateTime(2026, 12, 16, 18)]);
      expect(plan.every((p) => const [1, 3, 5].contains(p.when.weekday)), isTrue);
    });

    test('a quit habit is a daily nudge and is never silenced', () {
      final d = AppData(habits: [h('q', quit: true)], done: const {}, notes: const {}, settings: const Settings(), asOf: today);
      expect(d.isDone('q', today), isTrue);
      final plan = reminderPlan(d, now: noon);
      expect(plan.first.when, DateTime(2026, 12, 8, 20));
      expect(plan.first.body, 'You are doing well. Stay with it.');
      expect(reminderPlan(d.withSlip('q', '2026-12-08', true), now: noon).first.when, DateTime(2026, 12, 8, 20));
    });

    test('a weekly goal that is reached stays silent for the rest of its week', () {
      final week = h('w', period: GoalPeriod.week, times: 2);
      // Monday and Tuesday done: reached for the week of 7 December
      var plan = reminderPlan(data([week], done: const {'w': {'2026-12-07', '2026-12-08'}}), now: noon);
      expect(plan.first.when, DateTime(2026, 12, 14, 20), reason: 'next Monday');
      // one of two: done today is silent today, tomorrow it asks again
      plan = reminderPlan(data([week], done: const {'w': {'2026-12-08'}}), now: noon);
      expect(plan.first.when, DateTime(2026, 12, 9, 20));
      // nothing yet: today
      expect(reminderPlan(data([week]), now: noon).first.when, DateTime(2026, 12, 8, 20));
    });

    test('never more than the budget, whole days first', () {
      const three = [Reminder(hour: 7, minute: 0), Reminder(hour: 13, minute: 0), Reminder(hour: 20, minute: 0)];
      final many = data([for (var i = 0; i < 12; i++) h('h$i', rem: three)], settings: const Settings(checkIn: true));
      final plan = reminderPlan(many, now: noon);
      expect(plan.length, kNotificationBudget);
      expect(kNotificationBudget, lessThan(64), reason: 'iOS keeps 64 pending notifications');
      // today after noon: 12 at 13:00, 12 at 20:00, the check-in; then tomorrow from the morning
      expect(plan.where((p) => Dates.sameDay(p.when, today)).length, 25);
      expect(plan[24].habitId, isNull, reason: 'the check-in at 21:00 closes the day');
      expect(plan.skip(25).every((p) => Dates.sameDay(p.when, DateTime(2026, 12, 9))), isTrue);
      expect(plan.last.when, DateTime(2026, 12, 9, 20), reason: 'the cut is at the far end');
      expect(plan.where((p) => p.when == DateTime(2026, 12, 9, 20)).length, 11, reason: 'one of the twelve no longer fits');
      for (var i = 1; i < plan.length; i++) {
        expect(plan[i].when.isBefore(plan[i - 1].when), isFalse);
      }
      expect(plan.map((p) => p.id).toSet().length, plan.length);
      expect(reminderPlan(many, now: noon, budget: 7).length, 7);
      expect(reminderPlan(many, now: noon, budget: 0), isEmpty);
      // everything done today frees the budget for the days after
      final allDone = many.copyWith(done: {for (final x in many.habits) x.id: {'2026-12-08'}});
      expect(reminderPlan(allDone, now: noon).first.when, DateTime(2026, 12, 9, 7));
    });

    test('archived habits and habits without reminders ask for nothing', () {
      expect(reminderPlan(data([h('a', archived: true), h('b', rem: const [])]), now: noon), isEmpty);
      expect(reminderPlan(AppData.empty(), now: noon), isEmpty);
    });

    test('the text names the habit and takes its description', () {
      final plan = reminderPlan(data([h('a', note: ' 20 minutes ')]), now: noon, lang: 'de');
      expect(plan.first.title, 'Habit a');
      expect(plan.first.body, '20 minutes');
      expect(reminderPlan(data([h('a')]), now: noon, lang: 'de').first.body, 'Bereit, wenn du es bist.');
    });

    test('daily check-in: one a day, silent when everything planned for today is done', () {
      const on = Settings(checkIn: true, checkInHour: 21, checkInMinute: 15);
      final habits = [h('a', rem: const []), h('b', rem: const [], days: const [1, 3, 5])]; // b: not on a Tuesday
      var plan = reminderPlan(data(habits, settings: on), now: noon);
      expect(plan.first.when, DateTime(2026, 12, 8, 21, 15));
      expect(plan.first.habitId, isNull);
      expect(plan.first.title, 'Daily check-in');
      expect(plan.first.body, 'How did today go? Take a moment for your habits.');
      expect(plan.length, kNotificationBudget);
      expect(plan.map((p) => Dates.key(p.when)).toSet().length, plan.length, reason: 'one per day');
      // a is done and b is not planned today: nothing left to ask
      plan = reminderPlan(data(habits, done: const {'a': {'2026-12-08'}}, settings: on), now: noon);
      expect(plan.first.when, DateTime(2026, 12, 9, 21, 15));
      // switched off
      expect(reminderPlan(data(habits), now: noon), isEmpty);
      // its own text, and the default in German
      expect(reminderPlan(data(habits, settings: on.copyWith(checkInText: ' Feierabend? ')), now: noon).first.body, 'Feierabend?');
      final de = reminderPlan(data(habits, settings: on), now: noon, lang: 'de').first;
      expect([de.title, de.body], ['Täglicher Check-in', 'Wie lief dein Tag? Nimm dir kurz Zeit für deine Gewohnheiten.']);
      // no habits: nothing to check in on
      expect(reminderPlan(data(const [], settings: on), now: noon), isEmpty);
    });

    test('daily check-in: days with nothing planned, and quit habits', () {
      const on = Settings(checkIn: true);
      // only Monday, Wednesday, Friday: no check-in on the other days
      final mwf = reminderPlan(data([h('b', rem: const [], days: const [1, 3, 5])], settings: on), now: noon);
      expect(mwf.first.when, DateTime(2026, 12, 9, 21));
      expect(mwf.every((p) => const [1, 3, 5].contains(p.when.weekday)), isTrue);
      // only something to quit: the check-in is the moment to look back, every day
      final onlyQuit = reminderPlan(data([h('q', rem: const [], quit: true)], settings: on), now: noon);
      expect(onlyQuit.first.when, DateTime(2026, 12, 8, 21));
      // with a habit to build next to it, that one decides
      final both = [h('q', rem: const [], quit: true), h('a', rem: const [])];
      expect(reminderPlan(data(both, settings: on), now: noon).first.when, DateTime(2026, 12, 8, 21));
      expect(reminderPlan(data(both, done: const {'a': {'2026-12-08'}}, settings: on), now: noon).first.when, DateTime(2026, 12, 9, 21));
      expect(checkInDue(data(both, done: const {'a': {'2026-12-08'}}), today), isFalse);
      expect(checkInDue(data(both), today), isTrue);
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

import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixi/core/dates.dart';
import 'package:pixi/core/demo_data.dart';
import 'package:pixi/core/stats.dart';
import 'package:pixi/data/providers.dart';
import 'package:pixi/data/repository.dart';
import 'package:pixi/models/habit.dart';
import 'package:pixi/services/widget_bridge.dart';
import 'package:pixi/widgets/year_mosaic.dart';

/// The home screen widgets (ios/PixiWidgets) draw the year circle with their
/// own port of MosaicGeo and read the snapshot WidgetBridge writes. These
/// tests pin both halves of that contract on the Dart side.
///
/// ios/PixiWidgets/dev/check.sh runs the Swift side against the files this
/// test writes when PIXI_WIDGET_DUMP names a folder.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final dump = Platform.environment['PIXI_WIDGET_DUMP'];

  group('year circle geometry', () {
    // year, r0, r1, gap: the two circles of the widgets, a leap year, and
    // the app's own card circle.
    const configs = [
      [2026, 46.0, 98.0, 1.7],
      [2026, 50.0, 98.0, 2.2],
      [2024, 46.0, 98.0, 1.7],
      [2027, 50.0, 98.0, 2.2],
    ];

    test('reference numbers, the same as Mosaic.swift gives', () {
      final geo = MosaicGeo.of(2026, 46, 98, 1.7);
      expect(geo.cells.length, 365);
      // 1 January, 15 June, 31 December: first and third corner
      const want = {
        0: _ref0,
        165: _ref165,
        364: _ref364,
      };
      want.forEach((day, ref) {
        final c = geo.cells[day];
        // ignore: avoid_print
        print('2026 r0=46 gap=1.7 day $day: ${c.length} corners, '
            '${c[0].dx}, ${c[0].dy}, ${c[2].dx}, ${c[2].dy}');
        expect(c.length, ref[0].toInt());
        expect(c[0].dx, closeTo(ref[1], 1e-9));
        expect(c[0].dy, closeTo(ref[2], 1e-9));
        expect(c[2].dx, closeTo(ref[3], 1e-9));
        expect(c[2].dy, closeTo(ref[4], 1e-9));
      });
      final small = MosaicGeo.of(2026, 50, 98, 2.2);
      // ignore: avoid_print
      print('2026 r0=50 gap=2.2 day 0: ${small.cells[0].length} corners, ${small.cells[0][0].dx}, ${small.cells[0][0].dy}');
      expect(small.cells[0].length, _refSmall[0].toInt());
      expect(small.cells[0][0].dx, closeTo(_refSmall[1], 1e-9));
      expect(small.cells[0][0].dy, closeTo(_refSmall[2], 1e-9));
    });

    test('every day has a cell', () {
      for (final c in configs) {
        final geo = MosaicGeo.of(c[0].toInt(), c[1].toDouble(), c[2].toDouble(), c[3].toDouble());
        expect(geo.cells.length, Dates.daysInYear(c[0].toInt()));
        expect(geo.cells.every((p) => p.length >= 3), isTrue);
      }
    });

    test('dump for the Swift check', () {
      if (dump == null) return;
      final out = [
        for (final c in configs)
          {
            'year': c[0],
            'r0': c[1],
            'r1': c[2],
            'gap': c[3],
            'cells': [
              for (final poly in MosaicGeo.of(c[0].toInt(), c[1].toDouble(), c[2].toDouble(), c[3].toDouble()).cells)
                [
                  for (final p in poly) ...[p.dx, p.dy],
                ],
            ],
          },
      ];
      File('$dump/geo_dart.json').writeAsStringSync(jsonEncode(out));
    });
  });

  group('snapshot', () {
    final today = DateTime(2026, 12, 8);
    final data = Demo.data(today: today);
    final snap = widgetSnapshot(data, today: today, lang: 'en');
    final habits = (snap['habits'] as List).cast<Map<String, Object?>>();

    test('keys of the contract', () {
      expect(snap.keys, containsAll(['v', 'year', 'written', 'lang', 'accent', 'habits']));
      expect(snap['v'], 1);
      expect(snap['year'], 2026);
      expect(snap['written'], '2026-12-08');
      expect(snap['lang'], 'en');
      expect(snap['accent'], 0xFFE9A13B);
      expect(habits.length, 6);
      for (final h in habits) {
        expect(
            h.keys.toSet(),
            {'id', 'name', 'short', 'icon', 'color', 'period', 'days', 'times', 'quit', 'created', 'carry', 'streakLabel', 'states', 'levels'});
      }
      // must survive the trip through JSON unchanged
      expect(jsonDecode(jsonEncode(snap)), snap);
    });

    test('one state per day', () {
      for (final h in habits) {
        final states = h['states'] as String;
        expect(states.length, 365);
        expect(RegExp(r'^[01.]+$').hasMatch(states), isTrue);
        // nothing is planned or open after today
        expect(states.substring(Dates.dayOfYear(today) + 1), '.' * (364 - Dates.dayOfYear(today)));
      }
      final walk = habits[0], src = data.habits[0];
      final want = yearStates(src, data.doneOf(src.id), 2026, today: today);
      final states = walk['states'] as String;
      for (var i = 0; i < 365; i++) {
        expect(states[i], want[i] > 0 ? '1' : (want[i] == 0 ? '0' : '.'));
      }
      expect(states[Dates.dayOfYear(today)], '1');
    });

    test('one level per day: light and medium days, full ones and the rest stay plain', () {
      for (var k = 0; k < habits.length; k++) {
        final src = data.habits[k], states = habits[k]['states'] as String, levels = habits[k]['levels'] as String;
        expect(levels.length, 365);
        expect(RegExp(r'^[12.]+$').hasMatch(levels), isTrue);
        for (var i = 0; i < 365; i++) {
          final l = data.levelOf(src.id, Dates.fromDayOfYear(2026, i));
          expect(levels[i], l == 1 ? '1' : (l == 2 ? '2' : '.'), reason: '${src.name} day $i');
          // a level only ever sits on a done day
          if (levels[i] != '.') expect(states[i], '1');
        }
        // a quit habit has no levels at all
        expect(levels.contains('1') && levels.contains('2'), !src.quit, reason: 'the demo year has both');
      }
    });

    test('levels follow the data, and no levels give a plain row', () {
      const h = Habit(id: 'd', name: 'Run', color: 0xFF6C8FC7, createdOn: '2026-12-01');
      const own = AppData(habits: [h], done: {'d': {'2026-12-06', '2026-12-07', '2026-12-08'}}, notes: {}, settings: Settings());
      String levels(AppData d) => ((widgetSnapshot(d, today: today, lang: 'en')['habits'] as List).single as Map)['levels'] as String;
      expect(levels(own), '.' * 365);
      final set = own.withLevel('d', '2026-12-07', 1).withLevel('d', '2026-12-08', 2);
      expect(levels(set).substring(339, 342), '.12');
      expect(levels(set).replaceAll('.', '').length, 2);
      // unticked: the level is gone with the check mark
      expect(levels(set.withLevel('d', '2026-12-07', 0)).substring(339, 342), '..2');
    });

    test('habit fields', () {
      final walk = habits[0], yoga = habits[2];
      expect(walk['id'], 'demo-walk');
      expect(walk['name'], 'Morning walk');
      expect(walk['short'], 'Walk');
      expect(walk['color'], 0xFFE9A13B);
      expect(walk['period'], 'day');
      expect(walk['days'], [1, 2, 3, 4, 5, 6, 7]);
      expect(walk['created'], '2026-01-01');
      expect(walk['carry'], 0);
      expect(walk['streakLabel'], '23 days');
      expect(yoga['days'], [2, 4, 6]);
      expect(yoga['streakLabel'], '6 in a row');
      // 8 December 2026 is a Tuesday: planned for yoga, not done yet
      expect((yoga['states'] as String)[Dates.dayOfYear(today)], '0');
    });

    test('German labels, short names, archived habits, carry', () {
      final de = widgetSnapshot(Demo.data(de: true, today: today), today: today, lang: 'de');
      final list = (de['habits'] as List).cast<Map<String, Object?>>();
      expect(de['lang'], 'de');
      expect(list[0]['streakLabel'], '23 Tage');
      expect(list[2]['streakLabel'], '6 in Folge');
      expect(list[0]['short'], 'Morgenrunde');

      const week = Habit(id: 'w', name: 'Run', color: 0xFF2A9D94, period: GoalPeriod.week, times: 2, createdOn: '2025-11-03');
      const gone = Habit(id: 'x', name: 'Old', color: 0xFF2A9D94, createdOn: '2026-01-01', archived: true);
      const daily = Habit(id: 'd', name: '  Deep   work block ', color: 0xFF6C8FC7, createdOn: '2025-12-20');
      const own = AppData(
        habits: [week, gone, daily],
        done: {
          'w': {'2026-11-24', '2026-11-26', '2026-12-01', '2026-12-03'},
          'd': {'2025-12-29', '2025-12-30', '2025-12-31', '2026-01-01', '2026-12-08'},
        },
        notes: {},
        settings: Settings(accent: 4),
      );
      final snap = widgetSnapshot(own, today: today, lang: 'en');
      final hs = (snap['habits'] as List).cast<Map<String, Object?>>();
      expect(snap['accent'], 0xFF2A9D94);
      expect(hs.map((h) => h['id']), ['w', 'd']);
      expect(hs[0]['period'], 'week');
      expect(hs[0]['streakLabel'], '2 weeks');
      // a week goal has no planned days: done or neutral
      expect(RegExp(r'^[1.]+$').hasMatch(hs[0]['states'] as String), isTrue);
      expect(hs[1]['short'], 'Block');
      expect(hs[1]['carry'], 3);
      expect(hs[1]['streakLabel'], '1 day');
      expect((hs[1]['states'] as String).substring(0, 3), '100');
    });

    test('a quit habit: marked, clean days done, slips open, today done by default', () {
      final sugar = habits[5], src = data.habits[5];
      expect(sugar['id'], 'demo-sugar');
      expect(sugar['quit'], isTrue);
      expect(habits.take(5).every((h) => h['quit'] == false), isTrue);
      expect(sugar['period'], 'day');
      expect(sugar['days'], [1, 2, 3, 4, 5, 6, 7]);
      expect(sugar['created'], src.createdOn);
      expect(sugar['streakLabel'], '12 days clean');
      expect(sugar['levels'], '.' * 365);
      final states = sugar['states'] as String, first = Dates.dayOfYear(Dates.parse(src.createdOn)), last = Dates.dayOfYear(today);
      expect(states.substring(0, first), '.' * first);
      expect(states.substring(last + 1), '.' * (364 - last));
      for (var i = first; i <= last; i++) {
        expect(states[i], data.isSlip(src.id, Dates.fromDayOfYear(2026, i)) ? '0' : '1', reason: 'day $i');
      }
      expect(states[last], '1');
      expect('0'.allMatches(states).length, data.slipsOf(src.id).length);

      // a slip today: open, and the streak starts again
      Map<String, Object?> sugarOf(AppData d, String lang) => (widgetSnapshot(d, today: today, lang: lang)['habits'] as List).cast<Map<String, Object?>>()[5];
      final slipped = data.withSlip(src.id, '2026-12-08', true);
      expect((sugarOf(slipped, 'en')['states'] as String)[last], '0');
      expect(sugarOf(slipped, 'en')['streakLabel'], 'Fresh start');
      expect(sugarOf(slipped, 'de')['streakLabel'], 'Neuer Anlauf');
      expect(sugarOf(Demo.data(de: true, today: today), 'de')['streakLabel'], 'Seit 12 Tagen');
      // the streak that runs over the year's end
      const q = Habit(id: 'q', name: 'No sugar', color: 0xFF6C8FC7, createdOn: '2025-12-20', quit: true);
      final own = AppData(habits: const [q], done: const {}, notes: const {}, settings: const Settings(), slips: const {'q': {'2025-12-28', '2026-03-01'}}, asOf: today);
      final one = (widgetSnapshot(own, today: today, lang: 'en')['habits'] as List).single as Map;
      expect(one['carry'], 3);
      expect(one['created'], '2025-12-20');
      expect((one['states'] as String).substring(58, 61), '101');
    });

    test('dump for the Swift check', () {
      if (dump == null) return;
      File('$dump/snapshot_demo.json').writeAsStringSync(jsonEncode(snap));
      final de = widgetSnapshot(Demo.data(de: true, today: today), today: today, lang: 'de');
      File('$dump/snapshot_demo_de.json').writeAsStringSync(jsonEncode(de));
    });
  });

  group('bridge', () {
    const channel = MethodChannel('pixi/widget');
    final calls = <MethodCall>[];
    String? pending;

    setUp(() {
      calls.clear();
      pending = null;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        if (call.method == 'takePending') {
          final p = pending;
          pending = null;
          return p ?? '[]';
        }
        return null;
      });
      WidgetBridge.instance
        ..debugForceIos = false
        ..debugReset();
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
      WidgetBridge.instance.debugForceIos = false;
    });

    test('does nothing off iOS and in tests', () async {
      await WidgetBridge.instance.push(Demo.data(today: DateTime(2026, 12, 8)));
      expect(await WidgetBridge.instance.takePending(), isEmpty);
      expect(calls, isEmpty);
    });

    test('push sends the snapshot once while it stays the same', () async {
      final bridge = WidgetBridge.instance..debugForceIos = true;
      final data = Demo.data();
      await bridge.push(data);
      await bridge.push(data);
      expect(calls.map((c) => c.method), ['push']);
      final sent = jsonDecode(calls.single.arguments as String) as Map<String, dynamic>;
      expect(sent['v'], 1);
      expect((sent['habits'] as List).length, 6);

      await bridge.push(data.copyWith(habits: data.habits.sublist(0, 2)));
      expect(calls.length, 2);
    });

    test('takePending parses, and the next push goes through again', () async {
      final bridge = WidgetBridge.instance..debugForceIos = true;
      final data = Demo.data();
      await bridge.push(data);
      pending = '[{"id":"demo-yoga","day":"2026-12-08","done":true},{"id":"demo-read","day":"2026-12-08","done":false}]';
      final got = await bridge.takePending();
      expect(got.map((t) => '${t.habitId} ${t.day} ${t.done}'), ['demo-yoga 2026-12-08 true', 'demo-read 2026-12-08 false']);
      expect(await bridge.takePending(), isEmpty);
      await bridge.push(data);
      expect(calls.where((c) => c.method == 'push').length, 2);
    });

    test('never throws', () async {
      final bridge = WidgetBridge.instance..debugForceIos = true;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
        throw PlatformException(code: 'boom');
      });
      await bridge.push(Demo.data());
      expect(await bridge.takePending(), isEmpty);
      // no native side at all
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
      await bridge.push(Demo.data());
      expect(await bridge.takePending(), isEmpty);
    });

    test('a pending tick becomes a check mark, on a quit habit a slip or its taking back', () async {
      WidgetBridge.instance.debugForceIos = true;
      final today = DateTime(2026, 12, 8), repo = _FakeRepository();
      final container = ProviderContainer(overrides: [
        initialDataProvider.overrideWithValue(Demo.data(today: today)),
        repositoryProvider.overrideWithValue(repo),
      ]);
      addTearDown(container.dispose);
      final notifier = container.read(appProvider.notifier);
      expect(container.read(appProvider).isDone('demo-sugar', today), isTrue);
      expect(container.read(appProvider).isDone('demo-yoga', today), isFalse);

      // the widget's button on the quit habit and on yoga, and a habit that is gone
      pending = '[{"id":"demo-sugar","day":"2026-12-08","done":false},{"id":"demo-yoga","day":"2026-12-08","done":true},{"id":"gone","day":"2026-12-08","done":true}]';
      await notifier.collectWidgetToggles();
      var data = container.read(appProvider);
      expect(data.isSlip('demo-sugar', today), isTrue);
      expect(data.isDone('demo-sugar', today), isFalse);
      expect(data.done.containsKey('demo-sugar'), isFalse, reason: 'a quit habit stores slips, not done days');
      expect(data.isDone('demo-yoga', today), isTrue);
      expect(data.levelOf('demo-yoga', today), 3);
      expect(data.done.containsKey('gone'), isFalse);

      // tapped again on the widget: the slip is taken back
      pending = '[{"id":"demo-sugar","day":"2026-12-08","done":true}]';
      await notifier.collectWidgetToggles();
      data = container.read(appProvider);
      expect(data.isSlip('demo-sugar', today), isFalse);
      expect(data.isDone('demo-sugar', today), isTrue);
      expect(data.slipsOf('demo-sugar'), Demo.data(today: today).slipsOf('demo-sugar'));

      // saved and pushed back to the widgets with the new state
      await Future<void>.delayed(const Duration(milliseconds: 400));
      expect(repo.saved?.isDone('demo-yoga', today), isTrue);
      final pushed = jsonDecode(calls.lastWhere((c) => c.method == 'push').arguments as String) as Map<String, dynamic>;
      expect(((pushed['habits'] as List)[5] as Map)['quit'], isTrue);
    });

    test('malformed pending lists are skipped', () {
      expect(parsePending(null), isEmpty);
      expect(parsePending(''), isEmpty);
      expect(parsePending('nonsense'), isEmpty);
      expect(parsePending('{"id":"a"}'), isEmpty);
      expect(parsePending('[{"id":"a","day":"2026-01-01"},7,{"id":"b","day":"2026-01-02","done":true}]').single.habitId, 'b');
    });
  });
}

class _FakeRepository implements Repository {
  AppData? saved;

  @override
  Future<AppData> load() async => saved ?? AppData.empty();

  @override
  Future<void> save(AppData data) async => saved = data;

  @override
  Future<String> exportJson(AppData data) async => '';
}

// corners, x and y of the first corner, x and y of the third
const _ref0 = [7.0, -7.226742189977364, -51.940407973756564, -11.302684711520874, -45.466161244511866];
const _ref165 = [5.0, 40.423319666588085, 69.03747893152881, 38.27535663835232, 61.98629673058357];
const _ref364 = [5.0, -31.012929844886102, -86.1685465019614, -25.964334302443792, -93.61610889281258];
const _refSmall = [5.0, -13.646238295452052, -55.17822975823413];

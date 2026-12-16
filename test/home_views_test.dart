import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixi/core/dates.dart';
import 'package:pixi/core/demo_data.dart';
import 'package:pixi/data/providers.dart';
import 'package:pixi/data/repository.dart';
import 'package:pixi/features/habit/habit_screen.dart';
import 'package:pixi/features/home/home_screen.dart';
import 'package:pixi/features/home/home_views.dart';
import 'package:pixi/models/habit.dart';
import 'package:pixi/widgets/tick_tile.dart';
import 'package:pixi/widgets/week_grid.dart';

import 'shot_util.dart';

class _Repo implements Repository {
  @override
  Future<AppData> load() async => AppData.empty();

  @override
  Future<void> save(AppData data) async {}

  @override
  Future<String> exportJson(AppData data) async => '';
}

void main() {
  setUpAll(loadFonts);
  const small = Size(375, 667), de = Locale('de');
  final overrides = [repositoryProvider.overrideWithValue(_Repo())];

  AppData demo(HomeView v, {bool german = false}) {
    final d = Demo.data(today: kShotToday, de: german);
    return d.copyWith(settings: d.settings.copyWith(homeView: v.index, slipHintShown: true, feedbackShown: true));
  }

  AppData read(WidgetTester t) => ProviderScope.containerOf(t.element(find.byType(HomeScreen))).read(appProvider);

  Future<void> wait(WidgetTester t) async {
    for (var i = 0; i < 4; i++) {
      await t.pump(const Duration(milliseconds: 200));
    }
  }

  testWidgets('pictures of the three views', (t) async {
    for (final v in HomeView.values) {
      await shot(t, 'view_${v.name}', const HomeScreen(), data: demo(v));
      await shot(t, 'view_${v.name}_de', const HomeScreen(), data: demo(v, german: true), locale: de);
      await shot(t, 'view_${v.name}_small', const HomeScreen(), data: demo(v), size: small);
    }
  });

  testWidgets('the switch changes the view and keeps it in the settings', (t) async {
    await shot(t, 'view_switch', const HomeScreen(), data: demo(HomeView.circles), overrides: overrides);
    expect(find.byType(CirclesView), findsOneWidget);
    for (final (v, type) in [(HomeView.cards, CardsView), (HomeView.table, TableView), (HomeView.circles, CirclesView)]) {
      await t.tap(find.byKey(ValueKey('view_${v.name}')));
      await wait(t);
      expect(find.byType(type), findsOneWidget);
      expect(read(t).settings.homeView, v.index);
    }
  });

  testWidgets('table: a tap ticks the day it is on, not today', (t) async {
    final data = demo(HomeView.table), h = data.active.first, day = Dates.addDays(kShotToday, -3), was = data.isDone(h.id, day), today = data.isDone(h.id, kShotToday);
    await shot(t, 'view_tap', const HomeScreen(), data: data, overrides: overrides);
    expect(find.byType(TickTile), findsNWidgets(data.active.length * TableView.days));
    await t.tap(find.byType(TickTile).at(1)); // first habit, three days ago
    await wait(t);
    expect(read(t).isDone(h.id, day), !was);
    expect(read(t).isDone(h.id, kShotToday), today);
    expect(find.byType(HabitScreen), findsNothing);
  });

  testWidgets('cards: the button ticks today, the card opens the habit', (t) async {
    final data = demo(HomeView.cards), h = data.active.first, was = data.isDone(h.id, kShotToday);
    await shot(t, 'view_tap', const HomeScreen(), data: data, overrides: overrides);
    await t.tap(find.byType(TickTile).first);
    await wait(t);
    expect(read(t).isDone(h.id, kShotToday), !was);
    await t.tap(find.text(h.name));
    await wait(t);
    expect(find.byType(HabitScreen), findsOneWidget);
  });

  test('day looks: levels, open, resting, before the start, future', () {
    const h = Habit(id: 'a', name: 'A', icon: 'sun', color: 0xFFE9A13B, createdOn: '2026-12-02', days: [1, 2, 3, 4, 5]);
    // Monday 30 November to Sunday 13 December, today is Tuesday the 8th
    final looks = dayLooks(h, {'2026-12-02', '2026-12-03', '2026-12-04'}, {'2026-12-03': 1, '2026-12-04': 2}, DateTime(2026, 11, 30), 14, kShotToday);
    expect(looks.take(10), [
      DayLook.idle, DayLook.idle, DayLook.full, DayLook.light, DayLook.medium, DayLook.idle, DayLook.idle, //
      DayLook.open, DayLook.open, DayLook.future,
    ]);
  });

  test('weeks begin on Monday or Sunday', () {
    expect(weekBegin(DateTime(2026, 12, 8), 1), DateTime(2026, 12, 7));
    expect(weekBegin(DateTime(2026, 12, 8), 7), DateTime(2026, 12, 6));
    expect(weekBegin(DateTime(2026, 12, 6), 1), DateTime(2026, 11, 30));
    expect(weekBegin(DateTime(2026, 12, 6), 7), DateTime(2026, 12, 6));
  });

  test('the chosen view survives saving; old files open on the circles', () {
    expect(Settings.fromJson(const Settings(homeView: 1).toJson()).homeView, 1);
    expect(Settings.fromJson(const {}).homeView, HomeView.circles.index);
    expect(Settings.fromJson(const {'homeView': 9}).homeView, 2);
  });
}

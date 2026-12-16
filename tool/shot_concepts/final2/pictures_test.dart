// Pictures for the store set, rendered larger than the ones in build/shots so
// nothing has to be scaled up in the store frames:
//
//   flutter test tool/shot_concepts/final2/pictures_test.dart
//
// Output in tool/shot_concepts/final2/src, English and German:
//   circle_<lang>.png       the poster year circle of "Morning walk", 3000 px, transparent outside
//   cards_<lang>.png        home screen, cards with the week grid        (all screens: 1170 x 2532)
//   table_<lang>.png        home screen, table of the last days
//   circles_<lang>.png      home screen, year circles
//   habit_<lang>.png        habit screen of "Morning walk"
//   quit_<lang>.png         habit screen of the habit to quit, weeks instead of the circle
//   reminders_<lang>.png    the reminders of all habits with the daily check-in on
//   stats_<lang>.png        statistics of all habits, scrolled to the end
// Same widgets, demo data and fixed "today" as test/shots_test.dart and test/stats_shots_test.dart. The home
// screens have a few more made-up habits than the demo (see _more), so that the table is full.
// Not a real test: it only has to run through.
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixi/core/dates.dart';
import 'package:pixi/core/demo_data.dart';
import 'package:pixi/core/stats.dart';
import 'package:pixi/core/strings.dart';
import 'package:pixi/core/theme.dart';
import 'package:pixi/data/providers.dart';
import 'package:pixi/data/repository.dart';
import 'package:pixi/features/habit/habit_screen.dart';
import 'package:pixi/features/home/home_screen.dart';
import 'package:pixi/features/home/home_views.dart';
import 'package:pixi/features/overview/overview_screen.dart';
import 'package:pixi/features/settings/settings_pages.dart';
import 'package:pixi/models/habit.dart';
import 'package:pixi/widgets/ui.dart';
import 'package:pixi/widgets/year_mosaic.dart';

const _out = 'tool/shot_concepts/final2/src';
final DateTime _today = DateTime(2026, 12, 8); // the "today" of all store pictures
const double _px = 3; // pixels per point of the screens
const Size _phone = Size(390, 844);

class _FakeRepository implements Repository {
  @override
  Future<AppData> load() async => AppData.empty();

  @override
  Future<void> save(AppData data) async {}

  @override
  Future<String> exportJson(AppData data) async => '';
}

final GlobalKey _boundary = GlobalKey();

Future<void> _write(WidgetTester tester, GlobalKey key, String name, double ratio) async {
  await tester.runAsync(() async {
    final image = await (key.currentContext!.findRenderObject() as RenderRepaintBoundary).toImage(pixelRatio: ratio);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$_out/$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

/// Pumps [child] as a phone screen with demo data (like `shot` in test/shot_util.dart, at 3 px per point).
Future<void> _screen(WidgetTester tester, Widget child, String lang, {AppData? data}) async {
  debugDisableShadows = false;
  tester.view.physicalSize = _phone * _px;
  tester.view.devicePixelRatio = _px;
  tester.view.padding = const FakeViewPadding(top: 54 * _px, bottom: 34 * _px);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      initialDataProvider.overrideWithValue(data ?? Demo.data(today: _today, de: lang == 'de')),
      clockProvider.overrideWithValue(() => _today),
      repositoryProvider.overrideWithValue(_FakeRepository()),
    ],
    child: RepaintBoundary(
      key: _boundary,
      child: MaterialApp(
        key: UniqueKey(),
        debugShowCheckedModeBanner: false,
        theme: buildPixiTheme(),
        locale: Locale(lang),
        supportedLocales: const [Locale('de'), Locale('en')],
        localizationsDelegates: const [GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
        home: child,
      ),
    ),
  ));
  for (var i = 0; i < 4; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
    await tester.pump(const Duration(milliseconds: 400));
  }
}

Future<void> _shot(WidgetTester tester, String name, Widget child, String lang, {AppData? data}) async {
  await _screen(tester, child, lang, data: data);
  await _write(tester, _boundary, name, _px);
  debugDisableShadows = true;
}

/// The demo data on the home view [v], with more habits: the store pictures show a full day.
AppData _more(HomeView v, {required bool de}) {
  final d = Demo.data(today: _today, de: de);
  Habit habit(String id, String en, String german, String noteEn, String noteDe, String icon, int color) =>
      Habit(id: id, name: de ? german : en, note: de ? noteDe : noteEn, icon: icon, color: color, createdOn: '2026-01-01');
  final extra = [
    (habit('x-water', 'Drink water', 'Wasser trinken', '2 liters', '2 Liter', 'drop', 0xFF6C8FC7), 5, .93, .7, true),
    (habit('x-gym', 'Workout', 'Training', 'Arms and back', 'Arme und Rücken', 'dumbbell', 0xFFD9729B), 17, .7, .5, true),
    (habit('x-guitar', 'Guitar', 'Gitarre', '15 minutes', '15 Minuten', 'guitar', 0xFFC7583A), 29, .8, .4, false),
    (habit('x-bed', 'In bed by 11', 'Um 23 Uhr im Bett', 'Phone stays outside', 'Handy bleibt draußen', 'moon', 0xFF8E5A7E), 41, .84, .5, false),
  ];
  final done = {...d.done};
  for (final (h, seed, stay, back, today) in extra) {
    final r = Random(seed), days = <String>{};
    var on = true;
    for (var day = Dates.parse(h.createdOn); !day.isAfter(_today); day = Dates.addDays(day, 1)) {
      on = r.nextDouble() < (on ? stay : back);
      if (on) days.add(Dates.key(day));
    }
    today ? days.add(Dates.key(_today)) : days.remove(Dates.key(_today));
    done[h.id] = days;
  }
  final base = d.habits;
  return d.copyWith(
    // the colours of neighbours differ
    habits: [base[0], base[1], extra[1].$1, extra[0].$1, base[4], base[3], base[2], extra[2].$1, base[5], extra[3].$1],
    done: done,
    settings: d.settings.copyWith(homeView: v.index),
  );
}

void main() {
  setUpAll(() async {
    for (final f in const {'Manrope': 'assets/fonts/Manrope-Variable.ttf', 'Fraunces': 'assets/fonts/Fraunces-Variable.ttf'}.entries) {
      final loader = FontLoader(f.key)..addFont(Future.value(ByteData.view(File(f.value).readAsBytesSync().buffer)));
      await loader.load();
    }
  });

  for (final lang in const ['en', 'de']) {
    final de = lang == 'de';

    testWidgets('circle $lang', (tester) async {
      const size = 322.0; // the size of the circle on the habit screen
      final key = GlobalKey(), s = S(Locale(lang));
      final data = Demo.data(today: _today, de: de), h = data.habits.firstWhere((x) => x.id == 'demo-walk');
      final done = data.doneOf(h.id);
      tester.view.physicalSize = const Size(size, size);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: RepaintBoundary(
            key: key,
            child: YearMosaic.poster(
              year: _today.year,
              states: yearStates(h, done, _today.year, today: _today),
              strength: yearStrength(done, data.levelsOf(h.id), _today.year),
              color: Color(h.color),
              months: s.monthsUpper,
              size: size,
              ground: PixiColors.paper,
              // the check button, as on the cards of the home screen: this circle is ticked off
              center: Tick(done: true, color: Color(h.color), size: 62, border: 3.5),
            ),
          ),
        ),
      ));
      await tester.pump();
      await _write(tester, key, 'circle_$lang', 3000 / size);
    });

    testWidgets('screens $lang', (tester) async {
      final demo = Demo.data(today: _today, de: de);
      for (final v in HomeView.values) {
        await _shot(tester, '${v.name}_$lang', const HomeScreen(), lang, data: _more(v, de: de));
      }
      await _shot(tester, 'habit_$lang', const HabitScreen(habitId: 'demo-walk'), lang);

      // the habit to quit, with the weeks
      await _screen(tester, const HabitScreen(habitId: 'demo-sugar'), lang);
      await tester.tap(find.text(S(Locale(lang)).t('show_weeks')));
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
      await _write(tester, _boundary, 'quit_$lang', _px);
      debugDisableShadows = true;

      // a few more reminders, and the daily check-in
      const at = {
        'demo-read': [Reminder(hour: 13, days: [1, 2, 3, 4, 5]), Reminder(hour: 21, minute: 15)],
        'demo-yoga': [Reminder(hour: 18)],
        'demo-meditate': [Reminder(hour: 7)],
      };
      final nudged = demo.copyWith(
        habits: [for (final h in demo.habits) at.containsKey(h.id) ? h.copyWith(reminders: at[h.id]) : h],
        settings: demo.settings.copyWith(checkIn: true, checkInHour: 21, checkInMinute: 30),
      );
      await _shot(tester, 'reminders_$lang', const RemindersPage(), lang, data: nudged);

      await _screen(tester, const OverviewScreen(), lang);
      final pos = tester.state<ScrollableState>(find.byType(Scrollable).first).position;
      pos.jumpTo(pos.maxScrollExtent);
      for (var i = 0; i < 2; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
        await tester.pump(const Duration(milliseconds: 300));
      }
      await _write(tester, _boundary, 'stats_$lang', _px);
      debugDisableShadows = true;
    });
  }
}

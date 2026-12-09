// Pictures for the store set, rendered larger than the ones in build/shots so
// nothing has to be scaled up in the store frames:
//
//   flutter test tool/shot_concepts/final2/pictures_test.dart
//
// Output in tool/shot_concepts/final2/src, English and German:
//   circle_<lang>.png       the poster year circle of "Morning walk", 3000 px, transparent outside
//   home_<lang>.png         home screen                                  (all screens: 1170 x 2532)
//   home_quit_<lang>.png    home screen with the quit habit on top
//   habit_<lang>.png        habit screen of "Morning walk"
//   stats_<lang>.png        statistics of all habits, scrolled to the end
//   tick_card_<lang>.png    home screen, the moment after the tick on "Morning walk" (see _TickBurst)
// Same widgets, demo data and fixed "today" as test/shots_test.dart, test/stats_shots_test.dart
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
import 'package:pixi/features/overview/overview_screen.dart';
import 'package:pixi/models/habit.dart';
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

/// The burst around a habit card right after the tick: today's cell jumps out of the circle, a few shards
/// fly, a ring runs outwards. A copy of the drawing code of `_TickFx` in
/// lib/features/onboarding/onboarding_screen.dart (private there), without its "Today" flag and the invitation
/// ring, which do not show at this moment. [t] is the time since the tap, 0..1 of the app's 1150 ms; the
/// picture uses 300 ms, like `flow_ob5_tick_pop` in test/flow_shots_test.dart.
class _TickBurst extends CustomPainter {
  _TickBurst({required this.t, required this.color, required this.cell, required this.centre});
  final double t;
  final Color color;

  /// Today's cell in the units of [MosaicGeo] (radius 100).
  final List<Offset> cell;
  final Offset centre;

  @override
  void paint(Canvas canvas, Size size) {
    final mid = Offset(size.width - 56, size.height / 2);
    if (cell.length < 3) return;
    final at = mid + centre * .5;

    // ring from the button
    final ring = Curves.easeOutCubic.transform((t * 1.5).clamp(0.0, 1.0));
    canvas.drawCircle(
        mid,
        22 + 34 * ring,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4 * (1 - ring) + .4
          ..color = color.withValues(alpha: .55 * (1 - ring)));

    // shards
    final rnd = Random(7), fly = Curves.easeOutCubic.transform(t), fade = (1 - t * t).clamp(0.0, 1.0);
    for (var i = 0; i < 10; i++) {
      final a = i * 2 * pi / 10 + rnd.nextDouble() * .5, d = (18 + rnd.nextDouble() * 34) * fly, r = 2.6 + rnd.nextDouble() * 2.8;
      final c = at + Offset(cos(a), sin(a)) * d, rot = a + t * (rnd.nextBool() ? 2.2 : -2.2);
      final path = Path()
        ..addPolygon([
          for (var k = 0; k < 4; k++) c + Offset(cos(rot + k * pi / 2 + (k.isEven ? .25 : 0)), sin(rot + k * pi / 2 + (k.isEven ? .25 : 0))) * (k.isEven ? r : r * .72),
        ], true);
      canvas.drawPath(path, Paint()..color = color.tint(const [1.0, .62, .38][i % 3]).withValues(alpha: fade));
    }

    // today's cell: out, a short hold, and back into its place
    final out = Curves.easeOutCubic.transform((t / .18).clamp(0.0, 1.0));
    final back = Curves.easeInOutCubic.transform(((t - .36) / .4).clamp(0.0, 1.0));
    final k = 1 + 5.6 * out * (1 - back);
    if (k > 1.02) {
      final path = Path()..addPolygon([for (final v in cell) at + (v - centre) * .5 * k], true);
      canvas.drawPath(path, Paint()..color = color);
      canvas.drawPath(
          path,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeJoin = StrokeJoin.round
            ..strokeWidth = 1.6);
    }
  }

  @override
  bool shouldRepaint(covariant _TickBurst old) => true;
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
      final done = data.doneOf(h.id), all = habitStats(h, done, today: _today);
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
              center: Column(mainAxisSize: MainAxisSize.min, children: [
                Text('${all.current}', style: PixiText.heavy(36)),
                Text(s.n('unit_days', all.current), textAlign: TextAlign.center, style: PixiText.label(size: 12.5)),
              ]),
            ),
          ),
        ),
      ));
      await tester.pump();
      await _write(tester, key, 'circle_$lang', 3000 / size);
    });

    testWidgets('screens $lang', (tester) async {
      final demo = Demo.data(today: _today, de: de);
      await _shot(tester, 'home_$lang', const HomeScreen(), lang);
      // the quit habit moved to the top, as in test/shots_test.dart
      final q = demo.habits.firstWhere((h) => h.quit);
      final quitFirst = demo.copyWith(habits: [q, ...demo.habits.where((h) => !h.quit)], settings: demo.settings.copyWith(premium: true));
      await _shot(tester, 'home_quit_$lang', const HomeScreen(), lang, data: quitFirst);
      await _shot(tester, 'habit_$lang', const HabitScreen(habitId: 'demo-walk'), lang);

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

    testWidgets('tick card $lang', (tester) async {
      // The home screen with the demo year, and on its first card ("Morning walk", done today) the burst
      // the app plays when a day is ticked off.
      await _screen(tester, const HomeScreen(), lang);
      final card = tester.getRect(find.byType(HabitCard).first);
      final h = Demo.data(today: _today, de: de).habits.first;
      final geo = MosaicGeo.of(_today.year, 46, 98, 1.7), doy = Dates.dayOfYear(_today);
      await _screen(
        tester,
        Stack(children: [
          const HomeScreen(),
          Positioned.fromRect(
            rect: card,
            child: IgnorePointer(child: CustomPaint(painter: _TickBurst(t: 300 / 1150, color: Color(h.color), cell: geo.cells[doy], centre: geo.centres[doy]))),
          ),
        ]),
        lang,
      );
      await _write(tester, _boundary, 'tick_card_$lang', _px);
      debugDisableShadows = true;
    });
  }
}

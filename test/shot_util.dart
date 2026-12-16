import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixi/core/demo_data.dart';
import 'package:pixi/core/theme.dart';
import 'package:pixi/data/providers.dart';
import 'package:pixi/models/habit.dart';

/// Fixed "today" of all rendered screens, so the pictures do not change from day to day.
final DateTime kShotToday = DateTime(2026, 12, 8);

Future<void> loadFonts() async {
  for (final f in const {'Manrope': 'assets/fonts/Manrope-Variable.ttf', 'Fraunces': 'assets/fonts/Fraunces-Variable.ttf'}.entries) {
    final loader = FontLoader(f.key)..addFont(Future.value(ByteData.view(File(f.value).readAsBytesSync().buffer)));
    await loader.load();
  }
}

/// `PIXI_DARK=1 flutter test` renders every picture in the dark look, into build/shots_dark.
final bool kShotDark = Platform.environment['PIXI_DARK'] == '1';

final GlobalKey _boundary = GlobalKey();

/// Pumps [child] as a phone screen with demo data and writes build/shots/[name].png.
Future<void> shot(WidgetTester tester, String name, Widget child, {AppData? data, Locale locale = const Locale('en'), Size size = const Size(390, 844), List<Override> overrides = const []}) async {
  debugDisableShadows = false;
  PixiColors.dark = kShotDark;
  tester.platformDispatcher.platformBrightnessTestValue = kShotDark ? Brightness.dark : Brightness.light;
  addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  tester.view.padding = const FakeViewPadding(top: 108, bottom: 68);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(), // a fresh app per picture
    overrides: [
      initialDataProvider.overrideWithValue(data ?? Demo.data(today: kShotToday, de: locale.languageCode == 'de')),
      clockProvider.overrideWithValue(() => kShotToday),
      ...overrides,
    ],
    child: RepaintBoundary(
      key: _boundary,
      child: MaterialApp(
        key: UniqueKey(), // the boundary's global key would carry the old routes over
        debugShowCheckedModeBanner: false,
        theme: buildPixiTheme(),
        locale: locale,
        supportedLocales: const [Locale('de'), Locale('en')],
        localizationsDelegates: const [GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
        home: child,
      ),
    ),
  ));
  // vector icons decode off the test's fake clock
  for (var i = 0; i < 4; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
    await tester.pump(const Duration(milliseconds: 400));
  }
  await capture(tester, name);
  debugDisableShadows = true;
}

Future<void> capture(WidgetTester tester, String name) async {
  await tester.runAsync(() async {
    final boundary = _boundary.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('build/${kShotDark ? 'shots_dark' : 'shots'}/$name.png')..createSync(recursive: true);
    file.writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

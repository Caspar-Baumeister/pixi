import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixi/app.dart';
import 'package:pixi/core/demo_data.dart';
import 'package:pixi/core/dev_flow.dart';
import 'package:pixi/core/theme.dart';
import 'package:pixi/data/providers.dart';
import 'package:pixi/data/repository.dart';
import 'package:pixi/models/habit.dart';
import 'package:pixi/services/widget_bridge.dart';

import 'shot_util.dart' show kShotToday;

/// Light, dark and the switch between them while the app is open.
void main() {
  tearDown(() => PixiColors.dark = false);

  test('setting over the phone', () {
    expect(pixiDark(0, Brightness.dark), isTrue);
    expect(pixiDark(0, Brightness.light), isFalse);
    expect(pixiDark(1, Brightness.dark), isFalse);
    expect(pixiDark(2, Brightness.light), isTrue);
  });

  test('the choice is saved, old files follow the phone', () {
    const s = Settings();
    expect(s.look, 0);
    expect(Settings.fromJson(s.copyWith(look: 2).toJson()).look, 2);
    expect(Settings.fromJson(s.toJson()..remove('look')).look, 0);
    expect(Settings.fromJson(s.toJson()..['look'] = 9).look, 2);
  });

  test('the widgets get the choice', () {
    final d = Demo.data(today: kShotToday);
    expect(widgetSnapshot(d, today: kShotToday)['look'], 0);
    expect(widgetSnapshot(d.copyWith(settings: d.settings.copyWith(look: 2)), today: kShotToday)['look'], 2);
  });

  test('text stays readable in both looks', () {
    for (final dark in [false, true]) {
      PixiColors.dark = dark;
      for (final ground in [PixiColors.paper, PixiColors.card]) {
        expect(_contrast(PixiColors.ink, ground), greaterThan(7), reason: 'ink, dark $dark');
        expect(_contrast(PixiColors.inkSoft, ground), greaterThan(4.5), reason: 'inkSoft, dark $dark');
      }
      expect(_contrast(PixiColors.onInk, PixiColors.ink), greaterThan(7));
    }
    // secondary text is easier to read on espresso than on white
    PixiColors.dark = true;
    expect(_contrast(PixiColors.muted, PixiColors.card), greaterThan(4.5));
  });

  testWidgets('the open app follows the phone, then the setting', (tester) async {
    DevFlow.onboardingDone.value = true;
    DevFlow.paywallSkipped.value = true;
    final data = Demo.data(today: kShotToday);
    tester.view.physicalSize = const Size(390 * 2, 844 * 2);
    tester.view.devicePixelRatio = 2;
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        initialDataProvider.overrideWithValue(data.copyWith(settings: data.settings.copyWith(onboardingDone: true))),
        clockProvider.overrideWithValue(() => kShotToday),
        repositoryProvider.overrideWithValue(_Repo()),
      ],
      child: const PixiApp(),
    ));
    await tester.pump(const Duration(seconds: 1));

    Color ground() => Theme.of(tester.element(find.byType(Scaffold).first)).scaffoldBackgroundColor;
    Color title() => tester.widget<Text>(find.text('Pixi').first).style!.color!;

    expect(ground(), PixiLight.paper);
    expect(title(), PixiLight.ink);

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(ground(), PixiNight.paper);
    expect(title(), PixiNight.ink);

    final ref = ProviderScope.containerOf(tester.element(find.byType(PixiApp)));
    ref.read(appProvider.notifier).updateSettings((s) => s.copyWith(look: 1));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(ground(), PixiLight.paper);
    expect(title(), PixiLight.ink);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}

double _contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return ((x > y ? x : y) + .05) / ((x > y ? y : x) + .05);
}

class _Repo implements Repository {
  @override
  Future<AppData> load() async => AppData.empty();

  @override
  Future<void> save(AppData data) async {}

  @override
  Future<String> exportJson(AppData data) async => '';
}

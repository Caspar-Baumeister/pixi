// Walks through the first-run flow (onboarding, paywall, feedback prompt) and
// writes every screen to build/shots/flow_*.png, in English and German, on a
// 390 x 844 and a 375 x 667 phone. Look at the pictures.
//
// It also checks the one thing that must not break: finishing the onboarding
// stores the chosen habits, today's check mark and `onboardingDone`.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixi/core/dates.dart';
import 'package:pixi/core/strings_flow.dart';
import 'package:pixi/data/providers.dart';
import 'package:pixi/data/repository.dart';
import 'package:pixi/features/feedback/feedback_sheet.dart';
import 'package:pixi/features/onboarding/onboarding_screen.dart';
import 'package:pixi/features/premium/paywall_screen.dart';
import 'package:pixi/models/habit.dart';
import 'package:pixi/widgets/ui.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import 'shot_util.dart';

class _FakeRepository implements Repository {
  AppData? saved;

  @override
  Future<AppData> load() async => saved ?? AppData.empty();

  @override
  Future<void> save(AppData data) async => saved = data;

  @override
  Future<String> exportJson(AppData data) async => '';
}

const _phones = {'': Size(390, 844), '_se': Size(375, 667)};

Future<void> _wait(WidgetTester tester, [int ms = 600]) async {
  // vector icons decode off the test's fake clock
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
  for (var left = ms; left > 0; left -= 100) {
    await tester.pump(Duration(milliseconds: left < 100 ? left : 100));
  }
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
  await tester.pump(const Duration(milliseconds: 20));
}

List<Package> _plans(bool de) => [
      Package(
        r'$rc_monthly',
        PackageType.monthly,
        StoreProduct('pixi_premium_monthly', '', 'Pixi Pro', 5.99, de ? '5,99 €' : r'$4.99', de ? 'EUR' : 'USD',
            introductoryPrice: IntroductoryPrice(0, de ? '0,00 €' : r'$0.00', 'P1W', 1, PeriodUnit.week, 1)),
        const PresentedOfferingContext('default', null, null),
      ),
      Package(
        r'$rc_lifetime',
        PackageType.lifetime,
        StoreProduct('pixi_premium_lifetime', '', 'Pixi Pro', 39.99, de ? '39,99 €' : r'$39.99', de ? 'EUR' : 'USD'),
        const PresentedOfferingContext('default', null, null),
      ),
    ];

class _SheetOpener extends StatefulWidget {
  const _SheetOpener();

  @override
  State<_SheetOpener> createState() => _SheetOpenerState();
}

class _SheetOpenerState extends State<_SheetOpener> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => FeedbackSheet.show(context, kind: FeedbackKind.streak));
  }

  @override
  Widget build(BuildContext context) => const Scaffold(body: SizedBox.expand());
}

void main() {
  setUpAll(loadFonts);
  setUp(() {
    PaywallScreen.hideDebug = true;
    PaywallScreen.loadPackages = null;
  });

  for (final lang in const ['en', 'de']) {
    final de = lang == 'de', t = de ? flowDe : flowEn;
    for (final phone in _phones.entries) {
      final tag = '$lang${phone.key}';

      testWidgets('onboarding $tag', (tester) async {
        final repo = _FakeRepository();
        Future<void> cta() async {
          await tester.tap(find.byType(PrimaryBtn));
          await _wait(tester);
        }

        await shot(tester, 'flow_ob1_welcome_$tag', const OnboardingScreen(),
            data: AppData.empty(), locale: Locale(lang), size: phone.value, overrides: [repositoryProvider.overrideWithValue(repo)]);
        await _wait(tester, 2400);
        await capture(tester, 'flow_ob1_welcome_full_$tag');

        await cta();
        for (final g in const ['move', 'calm', 'sleep']) {
          await tester.tap(find.text(t['ob_goal_$g']!));
        }
        await _wait(tester);
        await capture(tester, 'flow_ob2_goals_$tag');

        await cta();
        await capture(tester, 'flow_ob3_pace_$tag');
        await tester.tap(find.text(t['ob_pace_few']!));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 190));
        await capture(tester, 'flow_ob3_pace_chosen_$tag');
        await _wait(tester);

        await capture(tester, 'flow_ob4_pick_$tag');
        await tester.drag(find.byType(ListView), const Offset(0, -420));
        await _wait(tester);
        await capture(tester, 'flow_ob4_pick_scrolled_$tag');

        await cta();
        await capture(tester, 'flow_ob5_tick_$tag');
        await tester.tap(find.byType(Tick));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        await capture(tester, 'flow_ob5_tick_pop_$tag');
        await _wait(tester, 1400);
        await capture(tester, 'flow_ob5_tick_done_$tag');

        await cta();
        await _wait(tester, 1200);
        await capture(tester, 'flow_ob6_preview_$tag');

        await cta();
        await capture(tester, 'flow_ob7_reminder_$tag');
        // English: "Not now". German: ask (the plugin is missing in tests, which counts as denied).
        if (de) {
          await cta();
        } else {
          await tester.tap(find.text(t['ob_rem_later']!));
          await _wait(tester);
        }
        await _wait(tester, 900);
        await capture(tester, 'flow_ob8_review_$tag');

        if (de) {
          await cta();
        } else {
          await tester.tap(find.text(t['ob_review_later']!));
        }
        await _wait(tester);

        final data = ProviderScope.containerOf(tester.element(find.byType(OnboardingScreen))).read(appProvider);
        expect(data.settings.onboardingDone, isTrue);
        expect(data.active.length, 3);
        expect(data.active.first.name, t['tpl_walk']);
        expect(data.isDone(data.active.first.id, kShotToday), isTrue);
        expect(data.active.every((h) => h.createdOn == Dates.key(kShotToday)), isTrue);
        expect(repo.saved?.settings.onboardingDone, isTrue);
      });

      testWidgets('paywall $tag', (tester) async {
        PaywallScreen.loadPackages = () async => _plans(de);
        var closed = 0;
        await shot(tester, 'flow_pw1_top_$tag', PaywallScreen(source: 'onboarding', onClose: () => closed++),
            data: AppData.empty().copyWith(habits: [
              for (var i = 0; i < 3; i++) Habit(id: 'h$i', name: 'h$i', color: 0xFFE9A13B, createdOn: Dates.key(kShotToday)),
            ]),
            locale: Locale(lang),
            size: phone.value);
        await tester.ensureVisible(find.text(t['pw_plan_lifetime']!, skipOffstage: false));
        await _wait(tester);
        await tester.tap(find.text(t['pw_plan_lifetime']!));
        await _wait(tester);
        await capture(tester, 'flow_pw1_top_lifetime_$tag');
        for (var i = 2; i <= 9; i++) {
          await tester.drag(find.byType(ListView), Offset(0, -(phone.value.height - 330)));
          await _wait(tester, 2800);
          await capture(tester, 'flow_pw${i}_$tag');
        }
        await tester.tap(find.byType(RoundBtn));
        expect(closed, 1);
      });
    }

    testWidgets('paywall states $lang', (tester) async {
      // the fifth habit
      PaywallScreen.loadPackages = () async => _plans(de);
      await shot(tester, 'flow_pw_limit_$lang', const PaywallScreen(source: 'habit_limit'), locale: Locale(lang));
      // the store does not answer (no plugin in tests): loading, then the error box
      PaywallScreen.loadPackages = null;
      await shot(tester, 'flow_pw_loading_$lang', const PaywallScreen(key: ValueKey('store')), locale: Locale(lang));
      for (final s in const [2, 4, 8]) {
        await tester.pump(Duration(seconds: s));
        await _wait(tester, 100);
      }
      await capture(tester, 'flow_pw_error_$lang');
    });

    testWidgets('feedback $lang', (tester) async {
      await shot(tester, 'flow_fb1_$lang', const _SheetOpener(), locale: Locale(lang));
      await tester.tap(find.text(t['fb_good']!));
      await _wait(tester);
      await capture(tester, 'flow_fb2_good_$lang');
      await tester.tap(find.text(t['fb_meh']!));
      await _wait(tester);
      await capture(tester, 'flow_fb3_meh_$lang');
    });
  }

  testWidgets('feedback small', (tester) async {
    await shot(tester, 'flow_fb1_de_se', const _SheetOpener(), locale: const Locale('de'), size: const Size(375, 667));
    await tester.tap(find.text(flowDe['fb_bad']!));
    await _wait(tester);
    await capture(tester, 'flow_fb3_bad_de_se');
  });
}

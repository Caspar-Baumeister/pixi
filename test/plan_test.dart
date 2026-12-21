// The plan of the resolution calculator: the rules of the link, what fits
// on a phone, the sheet (pictures in build/shots/plan_*.png) and both ways
// in: over the home screen and during the first run.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixi/core/dates.dart';
import 'package:pixi/core/icons.dart';
import 'package:pixi/core/plan_link.dart';
import 'package:pixi/core/strings_flow.dart';
import 'package:pixi/core/theme.dart';
import 'package:pixi/data/providers.dart';
import 'package:pixi/data/repository.dart';
import 'package:pixi/features/onboarding/onboarding_screen.dart';
import 'package:pixi/features/plan/plan_import.dart';
import 'package:pixi/features/premium/paywall_screen.dart';
import 'package:pixi/models/habit.dart';
import 'package:pixi/services/plan_links.dart';
import 'package:pixi/widgets/ui.dart';

import 'shot_util.dart';

String link(Object plan, {bool padding = false}) {
  final d = base64Url.encode(utf8.encode(jsonEncode(plan)));
  return 'pixi://plan?d=${padding ? d : d.replaceAll('=', '')}';
}

Map<String, Object> habit(String name, {String? note, String icon = 'book', Object? c = 4, String p = 'd', List<int>? w, int? x, int q = 0, String? r}) => {
      'n': name,
      if (note != null) 't': note,
      'i': icon,
      if (c != null) 'c': c,
      'p': p,
      if (w != null) 'w': w,
      if (x != null) 'x': x,
      'q': q,
      if (r != null) 'r': r,
    };

Map<String, Object> planOf(List<Object> habits, {Object v = 1, int y = 2027}) => {'v': v, 'y': y, 'h': habits};

final Map<String, Object> kThree = planOf([
  habit('Read 10 pages', note: '12 books in 2027', r: '20:00'),
  habit('Go for a run', note: '500 km in 2027', icon: 'run', c: 7, p: 'w', x: 3),
  habit('No cigarettes', note: 'Day by day', icon: 'leaf', c: 6, q: 1),
]);

PlanResult parse(String text) => parsePlan(text, hasIcon: kIconPaths.containsKey, colors: PixiColors.habit.length);

class _FakeRepository implements Repository {
  AppData? saved;

  @override
  Future<AppData> load() async => saved ?? AppData.empty();

  @override
  Future<void> save(AppData data) async => saved = data;

  @override
  Future<String> exportJson(AppData data) async => '';
}

Habit _old(int i, [String? name]) => Habit(id: 'old$i', name: name ?? 'Old $i', color: PixiColors.habit[i].toARGB32(), createdOn: '2026-11-01');

AppData _data(int habits, {bool premium = false, List<String> names = const []}) => AppData.empty().copyWith(
      habits: [for (var i = 0; i < habits; i++) _old(i, i < names.length ? names[i] : null)],
      settings: Settings(onboardingDone: true, premium: premium),
    );

Future<void> _wait(WidgetTester tester, [int ms = 600]) async {
  // vector icons decode off the test's fake clock
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
  for (var left = ms; left > 0; left -= 100) {
    await tester.pump(Duration(milliseconds: left < 100 ? left : 100));
  }
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
  await tester.pump(const Duration(milliseconds: 20));
}

/// A home screen stand-in that takes a plan over the way the app shell does.
class _Home extends ConsumerStatefulWidget {
  const _Home(this.text, {this.source = 'link'});
  final String text, source;

  @override
  ConsumerState<_Home> createState() => _HomeState();
}

class _HomeState extends ConsumerState<_Home> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => PlanImport.run(context, ref, widget.text, source: widget.source));
  }

  @override
  Widget build(BuildContext context) => Scaffold(backgroundColor: PixiColors.paper, body: const SizedBox.expand());
}

AppData _read(WidgetTester tester, Type of) => ProviderScope.containerOf(tester.element(find.byType(of, skipOffstage: false))).read(appProvider);

void main() {
  setUpAll(loadFonts);
  setUp(() {
    PaywallScreen.hideDebug = true;
    PaywallScreen.loadPackages = () async => [];
    PlanLinks.instance.pending.value = null;
    PlanImport.reset();
  });

  group('plan link', () {
    test('a valid plan, with and without padding', () {
      for (final padding in [false, true]) {
        final plan = parse(link(kThree, padding: padding)).plan!;
        expect(plan.year, 2027);
        expect(plan.habits.length, 3);
        final a = plan.habits[0], b = plan.habits[1], c = plan.habits[2];
        expect([a.name, a.note, a.icon, a.color], ['Read 10 pages', '12 books in 2027', 'book', 4]);
        expect(a.period, GoalPeriod.day);
        expect(a.days, [1, 2, 3, 4, 5, 6, 7]);
        expect([a.remHour, a.remMinute], [20, 0]);
        expect([b.period, b.times, b.hasReminder], [GoalPeriod.week, 3, false]);
        expect([c.quit, c.period, c.days.length], [true, GoalPeriod.day, 7]);
      }
    });

    test('found inside a longer text', () {
      final text = 'My plan for 2027\n${link(kThree)}\nMade with the Pixi calculator';
      expect(parse(text).plan!.habits.length, 3);
      expect(parse('"${link(kThree)}"').plan!.habits.length, 3);
      expect(parse(link(kThree).replaceFirst('pixi://plan?', 'PIXI://plan/?')).plan!.habits.length, 3);
    });

    test('garbage is no plan', () {
      expect(parse('').error, PlanError.none);
      expect(parse('just some words from the clipboard').error, PlanError.none);
      expect(parse('https://example.com/plan?d=abc').error, PlanError.none);
      expect(parse('pixi://settings').error, PlanError.none);
      expect(parse('pixi://plan').error, PlanError.none);
      expect(parse('pixi://plan?d=').error, PlanError.broken);
      expect(parse('pixi://plan?x=1').error, PlanError.broken);
      expect(parse('pixi://plan?d=%%%').error, PlanError.broken);
      expect(parse('pixi://plan?d=!!!not-base64!!!').error, PlanError.broken);
      expect(parse('pixi://plan?d=${base64Url.encode(utf8.encode('not json'))}').error, PlanError.broken);
      expect(parse('pixi://plan?d=${base64Url.encode([0xff, 0xfe, 0x00])}').error, PlanError.broken);
      expect(parse(link([1, 2, 3])).error, PlanError.broken);
      expect(parse(link('text')).error, PlanError.broken);
    });

    test('another version is refused', () {
      expect(parse(link(planOf([habit('Read')], v: 2))).error, PlanError.version);
      expect(parse(link(planOf([habit('Read')], v: '1'))).error, PlanError.version);
      expect(parse(link({'h': [habit('Read')]})).error, PlanError.version);
    });

    test('no valid habit is no plan', () {
      expect(parse(link(planOf([]))).error, PlanError.empty);
      expect(parse(link({'v': 1})).error, PlanError.empty);
      expect(parse(link({'v': 1, 'h': 'x'})).error, PlanError.empty);
      expect(parse(link(planOf([habit('   '), {'t': 'no name'}, 7, 'x']))).error, PlanError.empty);
    });

    test('an unknown icon becomes the sun, a wrong colour the position', () {
      final plan = parse(link(planOf([
        habit('A', icon: 'no_such_icon', c: 99),
        habit('B', icon: 'emoji:🧘', c: -1),
        {'n': 'C', 'i': 5, 'c': 'red'},
        habit('D', icon: 'run', c: 11),
      ]))).plan!;
      expect(plan.habits.map((h) => h.icon), ['sun', 'sun', 'sun', 'run']);
      expect(plan.habits.map((h) => h.color), [0, 1, 2, 11]);
    });

    test('at most six habits, broken ones do not count', () {
      final plan = parse(link(planOf([habit(''), for (var i = 0; i < 9; i++) habit('Habit $i')]))).plan!;
      expect(plan.habits.length, kPlanMaxHabits);
      expect(plan.habits.first.name, 'Habit 0');
      expect(plan.habits.last.name, 'Habit 5');
    });

    test('long and odd texts are cut', () {
      final plan = parse(link(planOf([
        habit('  ${'x' * 80}  ', note: 'n' * 200),
        habit('Line\nbreak\u0000 and\ttab\u202E', note: '  '),
        habit('ä' * 41),
      ]))).plan!;
      expect(plan.habits[0].name, 'x' * 40);
      expect(plan.habits[0].note.length, 60);
      expect(plan.habits[1].name, 'Line break and tab');
      expect(plan.habits[1].note, '');
      expect(plan.habits[2].name, 'ä' * 40);
    });

    test('rhythm and reminder are pulled into range', () {
      final plan = parse(link(planOf([
        habit('A', w: [5, 1, 1, 9, 0, 3]),
        habit('B', w: []),
        habit('C', p: 'w', x: 99),
        habit('D', p: 'm', x: 0),
        habit('E', p: 'm', x: 99, r: '7:05'),
        habit('F', p: 'y', r: '25:00'),
        habit('G', q: 1, p: 'w', x: 2, w: [1], r: '12:60'),
      ]))).plan!;
      final h = plan.habits;
      expect(h[0].days, [1, 3, 5]);
      expect(h[1].days.length, 7);
      expect([h[2].period, h[2].times], [GoalPeriod.week, 7]);
      expect([h[3].period, h[3].times], [GoalPeriod.month, 1]);
      expect([h[4].times, h[4].remHour, h[4].remMinute], [28, 7, 5]);
      expect([h[5].period, h[5].hasReminder], [GoalPeriod.day, false]);
      expect(parse(link(planOf([habit('G', q: 1, p: 'w', x: 2, w: [1], r: '12:60')]))).plan!.habits.single.days.length, 7);
      expect(isPixiLink(' PIXI://anything'), isTrue);
      expect(isPixiLink('/'), isFalse);
    });
  });

  group('what fits', () {
    List<Habit> habits(Map<String, Object> plan) => planHabits(parse(link(plan)).plan!, id: (i) => 'p$i', today: DateTime(2027, 1, 1));

    test('the habits of a plan', () {
      final h = habits(kThree);
      expect(h.map((x) => x.id), ['p0', 'p1', 'p2']);
      expect(h.every((x) => x.createdOn == '2027-01-01'), isTrue);
      expect(h[0].color, PixiColors.habit[4].toARGB32());
      expect(h[0].reminders.single, const Reminder(hour: 20, minute: 0));
      expect(h[1].reminders, isEmpty);
      expect([h[1].period, h[1].times], [GoalPeriod.week, 3]);
      expect([h[2].quit, h[2].everyDay], [true, true]);
      // goes through the file like any other habit
      expect(Habit.fromJson(h[0].toJson()).reminders.single.hour, 20);
    });

    test('free: only up to four habits in all', () {
      final six = habits(planOf([for (var i = 0; i < 6; i++) habit('Habit $i')]));
      var c = checkPlan(six, _data(0));
      expect([c.add.length, c.twins.length, c.over.length], [4, 0, 2]);
      c = checkPlan(six, _data(3));
      expect([c.add.length, c.over.length], [1, 5]);
      expect(c.add.single.name, 'Habit 0');
      c = checkPlan(six, _data(4));
      expect([c.add.length, c.over.length], [0, 6]);
      c = checkPlan(six, _data(7, premium: true));
      expect([c.add.length, c.over.length], [6, 0]);
    });

    test('a name that is already there is skipped', () {
      final h = habits(planOf([habit('Read 10 pages'), habit('read 10 PAGES '), habit('Run'), habit('Walk')]));
      final c = checkPlan(h, _data(2, names: ['Run']));
      expect(c.twins.map((x) => x.id), ['p1', 'p2']);
      expect(c.add.map((x) => x.id), ['p0', 'p3']);
      expect(c.over, isEmpty);
      expect([c.stateOf(h[0]), c.stateOf(h[1])], [0, 1]);
      // an archived habit of that name is no twin
      final archived = _data(1, names: ['Walk']);
      expect(checkPlan(h, archived.copyWith(habits: [archived.habits.single.copyWith(archived: true)])).add.map((x) => x.id), ['p0', 'p2', 'p3']);
    });
  });

  group('over the home screen', () {
    for (final lang in const ['en', 'de']) {
      final de = lang == 'de', t = de ? flowDe : flowEn;

      testWidgets('sheet $lang: three habits are taken over', (tester) async {
        final plan = planOf([
          habit('Go for a run', note: '500 km in 2027', icon: 'run', c: 7, p: 'w', x: 3, r: '7:30'),
          habit('No cigarettes', note: 'Day by day', icon: 'leaf', c: 6, q: 1),
          habit(de ? '10 Seiten lesen' : 'Read 10 pages', note: de ? '12 Bücher in 2027' : '12 books in 2027', w: [1, 2, 3, 4, 5]),
        ]);
        await shot(tester, 'plan_sheet_$lang', _Home(link(plan)), data: _data(1), locale: Locale(lang), overrides: [repositoryProvider.overrideWithValue(_FakeRepository())]);
        expect(find.text(t['plan_title']!.replaceAll('{year}', '2027')), findsOneWidget);
        expect(find.text(t['plan_add_many']!.replaceAll('{n}', '3')), findsOneWidget);
        expect(find.text(t['plan_quit']!), findsOneWidget);
        expect(find.text(de ? '3× pro Woche' : '3× a week'), findsOneWidget);
        expect(find.text(de ? 'Mo, Di, Mi, Do, Fr' : 'Mo, Tu, We, Th, Fr'), findsOneWidget);

        await tester.tap(find.byType(PrimaryBtn));
        await _wait(tester);
        final data = _read(tester, _Home);
        expect(data.active.length, 4);
        expect(data.active.skip(1).map((h) => h.name), ['Go for a run', 'No cigarettes', de ? '10 Seiten lesen' : 'Read 10 pages']);
        expect(data.active.skip(1).every((h) => h.createdOn == Dates.key(kShotToday)), isTrue);
        expect(data.active[2].quit, isTrue);
        expect(find.byType(PaywallScreen), findsNothing);
        // tests have no notifications, which counts as "not allowed": the habits come without reminders, and it says so
        expect(data.active.every((h) => h.reminders.isEmpty), isTrue);
        expect(find.textContaining(t['plan_added_many']!.replaceAll('{n}', '3')), findsOneWidget);
        expect(find.textContaining(de ? 'Mitteilungen sind für Pixi aus' : 'Notifications are off for Pixi'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await _wait(tester, 2400); // the message leaves
      });

      testWidgets('sheet $lang: the free version has no room for all', (tester) async {
        await shot(tester, 'plan_sheet_limit_$lang', _Home(link(planOf([for (final n in const ['Read', 'Walk', 'Stretch', 'Journal', 'Water']) habit(n, c: null)]))),
            data: _data(2, names: ['Walk']), locale: Locale(lang), overrides: [repositoryProvider.overrideWithValue(_FakeRepository())]);
        expect(find.text(t['plan_add_many']!.replaceAll('{n}', '2')), findsOneWidget);
        expect(find.text(t['plan_over_many']!.replaceAll('{n}', '2')), findsOneWidget);
        expect(find.text(t['plan_tag_twin']!), findsOneWidget);
        expect(find.text(t['plan_tag_pro']!), findsNWidgets(2));

        await tester.tap(find.byType(PrimaryBtn));
        await _wait(tester);
        // what fits is in, Pixi Pro is offered for the rest
        expect(_read(tester, _Home).active.map((h) => h.name), ['Walk', 'Old 1', 'Read', 'Stretch']);
        expect(find.byType(PaywallScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('cancel adds nothing', (tester) async {
      await shot(tester, 'plan_sheet_cancel', _Home(link(planOf([habit('Go for a run', p: 'w', x: 3)]))), data: _data(1), overrides: [repositoryProvider.overrideWithValue(_FakeRepository())]);
      expect(find.text('Add 1 habit'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await _wait(tester);
      expect(_read(tester, _Home).active.length, 1);
      expect(find.byType(PlanSheet), findsNothing);
    });

    testWidgets('the same plan twice: nothing new', (tester) async {
      await shot(tester, 'plan_sheet_twins', _Home(link(planOf([habit('Old 0'), habit('old 1')]))), data: _data(2), overrides: [repositoryProvider.overrideWithValue(_FakeRepository())]);
      expect(find.text(flowEn['plan_all_twins']!), findsOneWidget);
      expect(find.text('OK'), findsOneWidget);
      await tester.tap(find.byType(PrimaryBtn));
      await _wait(tester);
      expect(_read(tester, _Home).active.length, 2);
      expect(find.byType(PaywallScreen), findsNothing);
    });

    testWidgets('a full free version: straight to Pixi Pro', (tester) async {
      await shot(tester, 'plan_sheet_full', _Home(link(planOf([habit('Read'), habit('Walk')]))), data: _data(4), overrides: [repositoryProvider.overrideWithValue(_FakeRepository())]);
      expect(find.text(flowEn['plan_see_pro']!), findsOneWidget);
      await tester.tap(find.byType(PrimaryBtn));
      await _wait(tester);
      expect(_read(tester, _Home).active.length, 4);
      expect(find.byType(PaywallScreen), findsOneWidget);
    });

    testWidgets('a broken link says so and opens nothing', (tester) async {
      await shot(tester, 'plan_broken', const _Home('pixi://plan?d=broken!'), data: _data(1), overrides: [repositoryProvider.overrideWithValue(_FakeRepository())]);
      expect(find.byType(PlanSheet), findsNothing);
      expect(find.text(flowEn['plan_broken']!), findsOneWidget);
      expect(_read(tester, _Home).active.length, 1);
      await _wait(tester, 2400);
    });

    testWidgets('a text without a plan: quiet for a link, a word for the clipboard', (tester) async {
      await shot(tester, 'plan_none_link', const _Home('pixi://settings'), data: _data(1), overrides: [repositoryProvider.overrideWithValue(_FakeRepository())]);
      expect(find.byType(SnackBar), findsNothing);
      await shot(tester, 'plan_none', const _Home('shopping list', source: 'clipboard'), data: _data(1), overrides: [repositoryProvider.overrideWithValue(_FakeRepository())]);
      expect(find.text(flowEn['plan_none']!), findsOneWidget);
      await _wait(tester, 2400);
    });
  });

  group('links', () {
    testWidgets('a pixi link never becomes a route, a plan link waits', (tester) async {
      final links = PlanLinks.instance;
      expect(await links.didPushRouteInformation(RouteInformation(uri: Uri.parse('pixi://settings/x?y=1'))), isTrue);
      expect(links.pending.value, isNull);
      expect(await links.didPushRouteInformation(RouteInformation(uri: Uri.parse('https://example.com/a'))), isTrue);
      expect(links.pending.value, isNull);
      final l = link(kThree);
      expect(await links.didPushRouteInformation(RouteInformation(uri: Uri.parse(l))), isTrue);
      expect(links.pending.value, l);
      expect(links.take(), l);
      expect(links.take(), isNull);
    });
  });

  group('first run', () {
    Future<void> throughTheRest(WidgetTester tester) async {
      Future<void> cta() async {
        await tester.tap(find.byType(PrimaryBtn));
        await _wait(tester);
      }

      await tester.tap(find.byType(Tick));
      await _wait(tester, 1400);
      await cta(); // quote
      await _wait(tester, 1200);
      await cta(); // preview
      await _wait(tester, 1200);
      await cta(); // widgets
      await _wait(tester, 1200);
      await cta(); // reminder
      await tester.tap(find.text(flowEn['ob_rem_later']!));
      await _wait(tester, 1200);
      await tester.tap(find.text(flowEn['ob_review_later']!));
      await _wait(tester);
    }

    testWidgets('a link during the onboarding: its habits, no questions', (tester) async {
      final repo = _FakeRepository();
      await shot(tester, 'plan_ob1_welcome', const OnboardingScreen(), data: AppData.empty(), overrides: [repositoryProvider.overrideWithValue(repo)]);
      expect(find.text(flowEn['ob_plan_paste']!), findsOneWidget);

      PlanLinks.instance.pending.value = link(planOf([for (final n in const ['Read 10 pages', 'Go for a run', 'Stretch', 'Journal', 'Drink water']) habit(n, c: null, r: n == 'Go for a run' ? '7:30' : null)]));
      await _wait(tester);
      await capture(tester, 'plan_ob2_sheet');
      expect(PlanLinks.instance.pending.value, isNull);
      expect(find.text('Add 4 habits'), findsOneWidget);
      expect(find.text(flowEn['plan_over_one']!), findsOneWidget);

      await tester.tap(find.widgetWithText(PrimaryBtn, 'Add 4 habits'));
      await _wait(tester, 900);
      await capture(tester, 'plan_ob3_tick');
      // nothing is stored before the end, and the questions are skipped
      expect(_read(tester, OnboardingScreen).habits, isEmpty);
      expect(find.text('Read 10 pages'), findsWidgets);
      expect(find.text(flowEn['ob_goals_title']!), findsNothing);

      await throughTheRest(tester);
      final data = _read(tester, OnboardingScreen);
      expect(data.settings.onboardingDone, isTrue);
      expect(data.active.map((h) => h.name), ['Read 10 pages', 'Go for a run', 'Stretch', 'Journal']);
      expect(data.isDone(data.active.first.id, kShotToday), isTrue);
      expect(data.active.every((h) => h.createdOn == Dates.key(kShotToday) && !h.id.startsWith('ob-')), isTrue);
      // "Not now" on the reminder step: no reminders, also not the plan's own
      expect(data.active.every((h) => h.reminders.isEmpty), isTrue);
      expect(repo.saved?.active.length, 4);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the clipboard: a plan is taken, anything else gets a word', (tester) async {
      String? clip = 'nothing useful';
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.getData') return clip == null ? null : {'text': clip};
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));

      await shot(tester, 'plan_ob_clip', const OnboardingScreen(), data: AppData.empty(), overrides: [repositoryProvider.overrideWithValue(_FakeRepository())]);
      await tester.tap(find.text(flowEn['ob_plan_paste']!));
      await _wait(tester);
      expect(find.text(flowEn['plan_none']!), findsOneWidget);
      expect(find.byType(PlanSheet), findsNothing);
      await _wait(tester, 2400);

      clip = 'My plan: ${link(kThree)} (Pixi)';
      await tester.tap(find.text(flowEn['ob_plan_paste']!));
      await _wait(tester);
      expect(find.text('Add 3 habits'), findsOneWidget);
      await tester.tap(find.widgetWithText(PrimaryBtn, 'Add 3 habits'));
      await _wait(tester, 900);
      expect(find.text('Read 10 pages'), findsWidgets);
      // back leads to the welcome, forward to the plan again
      await tester.tap(find.byType(RoundBtn));
      await _wait(tester, 900);
      expect(find.text(flowEn['ob_plan_paste']!), findsOneWidget);
      await tester.tap(find.byType(PrimaryBtn));
      await _wait(tester, 900);
      expect(find.byType(Tick), findsOneWidget);

      await throughTheRest(tester);
      final data = _read(tester, OnboardingScreen);
      expect(data.active.map((h) => h.name), ['Read 10 pages', 'Go for a run', 'No cigarettes']);
      expect(data.active.last.quit, isTrue);
      expect(tester.takeException(), isNull);
    });
  });
  // Copied from the result of docs/new-year-resolution-calculator/ (docs/ny/calc.js):
  // read 24 books, run 500 mi in 3 runs a week, quit smoking, reminder at 20:00.
  test('a link exactly as the website builds it', () {
    const web = 'pixi://plan?d=eyJ2IjoxLCJ5IjoyMDI3LCJoIjpbeyJuIjoiUmVhZCAyMCBwYWdlcyIsInQiOiIyNCBib29rcyBpbiAyMDI3IiwiaSI6ImJvb2siLCJjIjo0LCJwIjoiZCIsInciOlsxLDIsMyw0LDUsNiw3XSwiciI6IjIwOjAwIn0seyJuIjoiUnVuIDMuMiBtaSIsInQiOiI1MDAgbWkgaW4gMjAyNyIsImkiOiJydW4iLCJjIjo3LCJwIjoidyIsIngiOjMsInIiOiIyMDowMCJ9LHsibiI6Ik5vIGNpZ2FyZXR0ZXMiLCJ0IjoiJDEsODI1IHNhdmVkIGJ5IERlY2VtYmVyIiwiaSI6ImNpZ2FyZXR0ZV9vZmYiLCJjIjo2LCJxIjoxLCJyIjoiMjA6MDAifV19';
    final plan = parsePlan(web, hasIcon: kIconPaths.containsKey, colors: PixiColors.habit.length).plan!;
    expect(plan.year, 2027);
    expect([for (final h in plan.habits) h.name], ['Read 20 pages', 'Run 3.2 mi', 'No cigarettes']);
    expect([for (final h in plan.habits) h.icon], ['book', 'run', 'cigarette_off']);
    expect(plan.habits[1].period, GoalPeriod.week);
    expect(plan.habits[1].times, 3);
    expect(plan.habits[2].quit, isTrue);
    expect(plan.habits[2].note, r'$1,825 saved by December');
    expect(plan.habits.every((h) => h.remHour == 20 && h.remMinute == 0), isTrue);
  });
}

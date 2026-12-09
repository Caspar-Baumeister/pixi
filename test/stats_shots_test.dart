// The statistics screen and the year in review: the numbers behind them
// (lib/core/stats_more.dart) as real tests, the screens and every story card
// as pictures in build/shots/. Look at the pictures.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixi/core/dates.dart';
import 'package:pixi/core/demo_data.dart';
import 'package:pixi/core/stats_more.dart';
import 'package:pixi/core/strings.dart';
import 'package:pixi/core/strings_stats.dart';
import 'package:pixi/core/theme.dart';
import 'package:pixi/features/overview/month_curve.dart';
import 'package:pixi/features/overview/overview_screen.dart';
import 'package:pixi/features/share/review_cards.dart';
import 'package:pixi/features/share/review_story.dart';
import 'package:pixi/features/share/share_screen.dart';
import 'package:pixi/models/habit.dart';

import 'shot_util.dart';

const _small = Size(375, 667), _de = Locale('de'), _en = Locale('en');

/// Two habits with a January that is easy to count by hand.
/// a: every day, done 1 to 10 January, 12 January, 1 to 3 February.
/// b: Tuesday, Thursday, Saturday, done on each of those in January (14).
AppData _two() {
  const a = Habit(id: 'a', name: 'A', color: 0xFFE9A13B, createdOn: '2026-01-01');
  const b = Habit(id: 'b', name: 'B', color: 0xFF2A9D94, createdOn: '2026-01-01', days: [2, 4, 6]);
  final doneA = {for (var d = 1; d <= 10; d++) Dates.key(DateTime(2026, 1, d)), '2026-01-12', '2026-02-01', '2026-02-02', '2026-02-03'};
  final doneB = {
    for (var d = 1; d <= 31; d++)
      if (const [2, 4, 6].contains(DateTime(2026, 1, d).weekday)) Dates.key(DateTime(2026, 1, d)),
  };
  return AppData(
    habits: const [a, b],
    done: {'a': doneA, 'b': doneB},
    notes: const {},
    settings: const Settings(onboardingDone: true),
    levels: const {
      'a': {'2026-01-02': 1, '2026-01-03': 2},
    },
  );
}

/// A year that has only just begun: one habit, two days.
AppData _thin({bool de = false}) => AppData(
      habits: [Habit(id: 't', name: de ? 'Spazieren' : 'Walk', icon: 'sun', color: 0xFF2A9D94, createdOn: '2026-12-05')],
      done: const {
        't': {'2026-12-06', '2026-12-08'},
      },
      notes: const {},
      settings: const Settings(onboardingDone: true),
    );

/// The demo year with a first habit that began the year before, so there is
/// a second year to switch to.
AppData _twoYears() {
  final d = Demo.data(today: kShotToday), walk = d.habits.first;
  final before = {
    for (var day = DateTime(2025, 9, 1); day.year == 2025; day = Dates.addDays(day, 1))
      if (day.day % 5 != 0) Dates.key(day),
  };
  return d.copyWith(
    habits: [walk.copyWith(createdOn: '2025-09-01'), ...d.habits.skip(1)],
    done: {
      ...{for (final h in d.habits) h.id: d.doneOf(h.id)},
      walk.id: {...d.doneOf(walk.id), ...before},
    },
  );
}

final GlobalKey _cardKey = GlobalKey();

/// One story card as the picture that gets shared: 1080 x 1920.
Future<void> cardShot(WidgetTester t, String name, ReviewKind kind, {AppData? data, Locale locale = _en, double time = 1, int year = 2026, Color? accent}) async {
  t.view.physicalSize = const Size(1080, 1920);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  final d = data ?? Demo.data(today: kShotToday, de: locale.languageCode == 'de');
  final review = yearReview(d, year, today: kShotToday);
  expect(reviewKinds(review), contains(kind), reason: '$name: this year does not carry the card');
  await t.pumpWidget(MaterialApp(
    key: UniqueKey(),
    debugShowCheckedModeBanner: false,
    theme: buildPixiTheme(),
    locale: locale,
    supportedLocales: const [_de, _en],
    localizationsDelegates: const [GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
    home: Align(
      alignment: Alignment.topLeft,
      child: RepaintBoundary(key: _cardKey, child: ReviewCard(kind: kind, review: review, data: d, accent: accent ?? PixiColors.accent(d.settings.accent), t: time)),
    ),
  ));
  for (var i = 0; i < 3; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
    await t.pump(const Duration(milliseconds: 100));
  }
  await t.runAsync(() async {
    final boundary = _cardKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 3);
    expect((image.width, image.height), (1080, 1920));
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('build/shots/$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

/// Scrolls the screen's list to its end and takes the picture again.
Future<void> scrolledShot(WidgetTester t, String name) async {
  debugDisableShadows = false;
  final pos = t.state<ScrollableState>(find.byType(Scrollable).first).position;
  pos.jumpTo(pos.maxScrollExtent);
  for (var i = 0; i < 2; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
    await t.pump(const Duration(milliseconds: 300));
  }
  await capture(t, name);
  debugDisableShadows = true;
}

/// Width and height from the header of a PNG.
(int, int) pngSize(Uint8List png) {
  final b = ByteData.sublistView(png);
  return (b.getUint32(16), b.getUint32(20));
}

void main() {
  setUpAll(loadFonts);

  group('stats_more', () {
    final data = _two(), a = data.habits[0], b = data.habits[1];
    final today = DateTime(2026, 2, 10);

    test('done per month', () {
      expect(monthCounts(data.doneOf('a'), 2026), [11, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]);
      expect(monthCounts(data.doneOf('b'), 2026).first, 14);
      expect(monthCounts(data.doneOf('a'), 2025), List.filled(12, 0));
    });

    test('rate per month counts planned days only, and today only when done', () {
      final ra = monthRates(a, data.doneOf('a'), 2026, today: today);
      expect(ra[0], closeTo(11 / 31, 1e-9));
      expect(ra[1], closeTo(3 / 9, 1e-9)); // 1 to 9 February; the 10th is today and still open
      expect(ra[2], isNull);
      final rb = monthRates(b, data.doneOf('b'), 2026, today: today);
      expect(rb[0], 1);
      expect(rb[1], 0); // 3, 5 and 7 February were planned
      // goals per week have no planned days
      const w = Habit(id: 'w', name: 'W', color: 0, createdOn: '2026-01-01', period: GoalPeriod.week);
      expect(monthRates(w, const {'2026-01-05'}, 2026, today: today), List.filled(12, null));
    });

    test('all habits: share of each day, check marks, perfect and active days', () {
      final all = allYear(data, 2026, today: today);
      expect(all.shares.length, 365);
      expect(all.shares[0], 1); // 1 January, a Thursday: both planned, both done
      expect(all.shares[4], 1); // Monday 5 January: only a is planned, and done
      expect(all.shares[12], .5); // Tuesday 13 January: b done, a missed
      expect(all.shares[10], 0); // 11 January: a planned, nothing done
      expect(all.shares[Dates.dayOfYear(DateTime(2026, 2, 3))], .5); // a done, b planned and missed
      expect(all.shares[Dates.dayOfYear(today)], -1); // today, nothing done yet: does not count
      expect(all.shares.last, -1);
      expect(all.checkins, 28);
      expect(all.months, [25, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]);
      expect(all.activeDays, 10 + 1 + 9 + 3); // 1 to 10, 12, b's days from the 13th on, 1 to 3 February
      // planned: a 40 days (1 January to 9 February), b 14 + 3
      expect(all.rate, closeTo(28 / 57, 1e-9));
      expect(all.monthRate[1], closeTo(3 / 12, 1e-9));
      expect(all.monthRate[2], isNull);
      // perfect: every planned habit done. 1 to 10 and 12 January, 1 and 2 February
      expect(all.perfectDays, 13);
      expect(all.levels[0], 4);
      expect(all.levels[10], 0);
      expect(all.levels.last, -1);
      expect(all.weekdayPlanned, everyElement(isTrue));
    });

    test('share levels', () {
      expect([-1.0, 0.0, .1, .25, .26, .5, .75, .76, 1.0].map(shareLevel), [-1, 0, 1, 1, 2, 2, 3, 4, 4]);
    });

    test('streak of all habits: days in a row with at least one check mark', () {
      expect(activeStreak(data, today).best, 10);
      expect(activeStreak(data, today).current, 0);
      // 31 January (b) and 1 to 3 February (a)
      expect(activeStreak(data, DateTime(2026, 2, 3)).current, 4);
      // the day after, nothing ticked yet: the run still stands while it is today
      expect(activeStreak(data, DateTime(2026, 2, 4)).current, 4);
      expect(activeStreak(data, DateTime(2026, 2, 4), endIsToday: false).current, 0);
      expect(activeStreak(AppData.empty(), today).best, 0);
    });

    test('how strongly', () {
      expect(strengthCounts(data.doneOf('a'), data.levelsOf('a'), 2026), [1, 1, 12]);
      expect(strengthCountsAll(data, 2026), [1, 1, 26]);
      expect(asShares([1, 1, 2]), [.25, .25, .5]);
      expect(asShares([0, 0, 0]), [0, 0, 0]);
    });

    test('longest run', () {
      final ra = longestRun(a, data.doneOf('a'), 2026, today)!;
      expect(ra.length, 10);
      expect(ra.start, DateTime(2026, 1, 1));
      expect(ra.end, DateTime(2026, 1, 10));
      // days that are not planned do not break a run
      final rb = longestRun(b, data.doneOf('b'), 2026, today)!;
      expect(rb.length, 14);
      expect(rb.end, DateTime(2026, 1, 31));
      // a run that began the year before counts in full
      const c = Habit(id: 'c', name: 'C', color: 0, createdOn: '2025-12-30');
      final rc = longestRun(c, const {'2025-12-30', '2025-12-31', '2026-01-01', '2026-01-02'}, 2026, today)!;
      expect(rc.length, 4);
      expect(rc.start, DateTime(2025, 12, 30));
      expect(longestRun(c, const {'2025-12-30'}, 2026, today), isNull);
    });

    test('years with data', () {
      expect(dataYears(data, today), [2026]);
      expect(dataYears(_twoYears(), kShotToday), [2026, 2025]);
      expect(dataYears(AppData.empty(), today), [2026]);
      expect(yearEnd(2025, today), DateTime(2025, 12, 31));
      expect(yearEnd(2026, today), today);
    });

    test('year in review: order, streak, best month and weekday', () {
      final r = yearReview(data, 2026, today: today);
      expect(r.total, 28);
      // both have 14 days: the higher rate comes first
      expect(r.habits.map((h) => h.habit.id), ['b', 'a']);
      expect(r.top!.habit.id, 'b');
      expect(r.streakOf!.habit.id, 'b');
      expect(r.streakOf!.run!.length, 14);
      expect(r.bestMonth, 0);
      expect(r.bestWeekday, isNotNull);
      expect(reviewKinds(r), ReviewKind.values);
    });

    test('year in review: a thin year gets fewer cards, never empty ones', () {
      final r = yearReview(_thin(), 2026, today: kShotToday);
      expect(r.hasData, isTrue);
      expect(r.streakOf, isNull);
      expect(r.bestMonth, isNull);
      expect(r.bestWeekday, isNull);
      expect(reviewKinds(r), [ReviewKind.open, ReviewKind.total, ReviewKind.top, ReviewKind.close]);
      expect(yearReview(_thin(), 2025, today: kShotToday).hasData, isFalse);
    });

    test('one circle for all habits', () {
      final r = yearReview(data, 2026, today: today), st = mixedStates(data, [for (final h in r.habits) h.habit], 2026, r.end);
      expect(st.length, 365);
      expect(st[10], 0); // 11 January: nothing done
      expect(st[4], 2); // 5 January: only a, the second in the list
      expect({st[0], st[2]}.difference({1, 2}), isEmpty);
      expect(st.last, -1);
    });

    test('a habit to quit: every day counts, today too, a slip ends the run', () {
      // clean since 1 November, slips on 10 November and on the day itself
      const q = Habit(id: 'q', name: 'Q', color: 0xFF6C8FC7, createdOn: '2026-11-01', quit: true);
      final day = DateTime(2026, 11, 30);
      final d = AppData(
        habits: const [q],
        done: const {},
        notes: const {},
        settings: const Settings(onboardingDone: true),
        slips: const {
          'q': {'2026-11-10', '2026-11-30'},
        },
        asOf: day,
      );
      final done = d.doneOf('q');
      expect(done.length, 28);
      expect(monthCounts(done, 2026)[10], 28);
      // 30 days planned, the slip of today counts against the month
      expect(monthRates(q, done, 2026, today: day)[10], closeTo(28 / 30, 1e-9));
      final all = allYear(d, 2026, today: day);
      expect(all.rate, closeTo(28 / 30, 1e-9));
      expect(all.shares[day.difference(DateTime(2026, 1, 1)).inDays], 0);
      final run = longestRun(q, done, 2026, day)!;
      expect(run.length, 19); // 11 to 29 November
      expect(Dates.key(run.start!), '2026-11-11');
      expect(Dates.key(run.end!), '2026-11-29');
    });
  });

  group('strings', () {
    test('both languages have the same keys', () {
      expect(statsEn.keys.toSet().difference(statsDe.keys.toSet()), isEmpty);
      expect(statsDe.keys.toSet().difference(statsEn.keys.toSet()), isEmpty);
      expect(S.keysEn.containsAll(statsEn.keys), isTrue);
    });

    test('plural pairs are complete, no dashes as punctuation', () {
      for (final table in [statsEn, statsDe]) {
        for (final k in table.keys) {
          if (k.endsWith('_one')) expect(table.containsKey('${k.substring(0, k.length - 4)}_many'), isTrue, reason: k);
        }
        expect(table.values.where((v) => v.contains('–') || v.contains('—') || v.contains(' - ')), isEmpty);
      }
    });
  });

  // ---------------------------------------------------------------------------
  // Pictures

  final demo = Demo.data(today: kShotToday), walk = demo.habits[0], yoga = demo.habits[2];

  testWidgets('statistics: all habits', (t) async {
    await shot(t, 'stats_all', const OverviewScreen());
    await scrolledShot(t, 'stats_all_scrolled');
    await shot(t, 'stats_all_de', const OverviewScreen(), locale: _de);
    await scrolledShot(t, 'stats_all_de_scrolled');
    await shot(t, 'stats_all_small', const OverviewScreen(), size: _small);
    await scrolledShot(t, 'stats_all_small_scrolled');
  });

  testWidgets('statistics: one habit', (t) async {
    await shot(t, 'stats_habit', OverviewScreen(habitId: walk.id));
    await scrolledShot(t, 'stats_habit_scrolled');
    await shot(t, 'stats_habit_de', OverviewScreen(habitId: yoga.id), locale: _de);
    await scrolledShot(t, 'stats_habit_de_scrolled');
    await shot(t, 'stats_habit_small', OverviewScreen(habitId: demo.habits[3].id), size: _small);
    await scrolledShot(t, 'stats_habit_small_scrolled');
    // a habit to quit: clean days, no strength legend
    final sugar = demo.habits.firstWhere((h) => h.quit);
    await shot(t, 'stats_quit', OverviewScreen(habitId: sugar.id));
    expect(find.text('Clean days'), findsOneWidget);
    await shot(t, 'stats_quit_small_de', OverviewScreen(habitId: sugar.id), size: _small, locale: _de);
  });

  testWidgets('statistics: switching the habit and the year, reading a month', (t) async {
    await shot(t, 'stats_years', const OverviewScreen(), data: _twoYears());
    expect(find.text('2026'), findsWidgets);
    // the chip of the second habit
    await t.tap(find.byWidgetPredicate((w) => w.runtimeType.toString() == '_Chip').at(2));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text(demo.habits[1].name), findsOneWidget);
    // a tap on the curve reads that month
    await t.ensureVisible(find.byType(MonthCurve));
    await t.pump(const Duration(milliseconds: 400));
    final curve = t.getRect(find.byType(MonthCurve));
    await t.tapAt(Offset(curve.left + 12 + (curve.width - 24) / 11 * 2, curve.bottom - 60));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('March'), findsOneWidget);
    debugDisableShadows = false;
    await capture(t, 'stats_curve_picked');
    debugDisableShadows = true;
    // back one year
    final pos = t.state<ScrollableState>(find.byType(Scrollable).first).position;
    pos.jumpTo(0);
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.descendant(of: find.byWidgetPredicate((w) => w.runtimeType.toString() == '_YearPill'), matching: find.byType(GestureDetector)).first);
    for (var i = 0; i < 3; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
      await t.pump(const Duration(milliseconds: 400));
    }
    expect(find.text('2025'), findsWidgets);
    debugDisableShadows = false;
    await capture(t, 'stats_year_before');
    debugDisableShadows = true;
  });

  testWidgets('statistics: a thin year and no habits', (t) async {
    await shot(t, 'stats_thin', const OverviewScreen(), data: _thin());
    await shot(t, 'stats_empty', const OverviewScreen(), data: const AppData(habits: [], done: {}, notes: {}, settings: Settings(onboardingDone: true)));
  });

  testWidgets('year in review: every card, 1080 x 1920', (t) async {
    for (final kind in ReviewKind.values) {
      await cardShot(t, 'review_${kind.index + 1}_${kind.name}', kind);
      await cardShot(t, 'review_${kind.index + 1}_${kind.name}_de', kind, locale: _de);
    }
  });

  testWidgets('year in review: a thin year, other colours, while it plays', (t) async {
    for (final kind in [ReviewKind.open, ReviewKind.total, ReviewKind.top, ReviewKind.close]) {
      await cardShot(t, 'review_thin_${kind.name}', kind, data: _thin());
    }
    await cardShot(t, 'review_thin_top_de', ReviewKind.top, data: _thin(de: true), locale: _de);
    // the top habit in a dark colour, the accent the same as the top habit
    final topId = yearReview(demo, 2026, today: kShotToday).top!.habit.id;
    final plum = demo.copyWith(habits: [for (final h in demo.habits) h.id == topId ? h.copyWith(color: 0xFF8E5A7E) : h]);
    await cardShot(t, 'review_plum_top', ReviewKind.top, data: plum);
    await cardShot(t, 'review_plum_month', ReviewKind.month, data: plum, accent: const Color(0xFF8E5A7E));
    await cardShot(t, 'review_teal_month', ReviewKind.month, accent: PixiColors.accents[4]);
    // nine habits in the grid
    final many = demo.copyWith(
      habits: [...demo.habits, for (var i = 0; i < 4; i++) demo.habits[i].copyWith(color: PixiColors.habit[5 + i * 2].toARGB32(), name: ['Stretch', 'Water', 'No sugar', 'Piano'][i]).withId('x$i')],
      done: {
        for (final h in demo.habits) h.id: demo.doneOf(h.id),
        for (var i = 0; i < 4; i++) 'x$i': demo.doneOf(demo.habits[i].id).where((k) => k.hashCode % (i + 2) != 0).toSet(),
      },
    );
    await cardShot(t, 'review_many_grid', ReviewKind.grid, data: many);
    await cardShot(t, 'review_many_open', ReviewKind.open, data: many);
    // frames from the middle of the animation
    await cardShot(t, 'review_play_open', ReviewKind.open, time: .45);
    await cardShot(t, 'review_play_total', ReviewKind.total, time: .4);
    await cardShot(t, 'review_play_top', ReviewKind.top, time: .5);
    await cardShot(t, 'review_play_streak', ReviewKind.streak, time: .6);
  });

  testWidgets('year in review: the viewer', (t) async {
    await shot(t, 'review_viewer', const ReviewStory(year: 2026, autoPlay: false));
    await shot(t, 'review_viewer_dark_de', const ReviewStory(year: 2026, startAt: 1, autoPlay: false), locale: _de);
    await shot(t, 'review_viewer_small', const ReviewStory(year: 2026, startAt: 2, autoPlay: false), size: _small);
    await shot(t, 'review_viewer_last', const ReviewStory(year: 2026, startAt: 99, autoPlay: false));
    await shot(t, 'review_viewer_last_small_de', const ReviewStory(year: 2026, startAt: 99, autoPlay: false), size: _small, locale: _de);
  });

  testWidgets('year in review: taps move, the last card stays', (t) async {
    await shot(t, 'review_viewer_tap', const ReviewStory(year: 2026, autoPlay: false));
    expect(find.text('Share'), findsOneWidget);
    for (var i = 0; i < 9; i++) {
      await t.tapAt(const Offset(300, 420));
      await t.pump(const Duration(milliseconds: 300));
    }
    expect(find.text('Share all'), findsOneWidget);
    expect(find.text('Save all'), findsOneWidget);
    await t.tapAt(const Offset(40, 420));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('Share all'), findsNothing);
  });

  testWidgets('year in review: "Save all" hands over every card as 1080 x 1920', (t) async {
    final got = <Uint8List>[];
    bool? saved;
    await shot(
      t,
      'review_viewer_export',
      ReviewStory(
        year: 2026,
        startAt: 99,
        autoPlay: false,
        deliver: (pngs, {required save, required year, origin}) async {
          got.addAll(pngs);
          saved = save;
          return true;
        },
      ),
    );
    await t.tap(find.text('Save all'));
    for (var i = 0; i < 80 && saved == null; i++) {
      await t.pump(const Duration(milliseconds: 100));
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    }
    await t.pump(const Duration(milliseconds: 100));
    expect(saved, isTrue);
    expect(got.length, ReviewKind.values.length);
    for (var i = 0; i < got.length; i++) {
      expect(pngSize(got[i]), (1080, 1920));
      File('build/shots/review_export_${i + 1}.png').writeAsBytesSync(got[i]);
    }
    expect(find.text('7 pictures saved to your photos'), findsOneWidget);
    await t.pump(const Duration(seconds: 3));
  });

  testWidgets('share screen: the way into the year in review', (t) async {
    await shot(t, 'share_review', ShareScreen(habitId: walk.id));
    expect(find.text('Your 2026 in Pixi'), findsOneWidget);
    await shot(t, 'share_review_small_de', ShareScreen(habitId: walk.id), size: _small, locale: _de);
    expect(find.text('Dein 2026 in Pixi'), findsOneWidget);
  });
}

extension on Habit {
  /// A copy under another id (copyWith keeps the id).
  Habit withId(String id) => Habit.fromJson({...toJson(), 'id': id});
}

// Renders the screens with demo data to build/shots/*.png. Not a real test:
// it only has to run through. Look at the pictures.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixi/core/dates.dart';
import 'package:pixi/core/demo_data.dart';
import 'package:pixi/core/theme.dart';
import 'package:pixi/data/providers.dart';
import 'package:pixi/data/repository.dart';
import 'package:pixi/features/habit/edit_days_screen.dart';
import 'package:pixi/features/habit/habit_screen.dart';
import 'package:pixi/features/habit/habit_sheet.dart';
import 'package:pixi/features/home/home_screen.dart';
import 'package:pixi/features/overview/overview_screen.dart';
import 'package:pixi/features/settings/settings_pages.dart';
import 'package:pixi/features/settings/settings_screen.dart';
import 'package:pixi/features/share/share_screen.dart';
import 'package:pixi/models/habit.dart';
import 'package:pixi/widgets/quit_tick.dart';
import 'package:pixi/widgets/ui.dart';

import 'shot_util.dart';

/// Opens [sheet] as a bottom sheet over an empty page, like the app does.
class _SheetHost extends StatefulWidget {
  const _SheetHost(this.sheet);
  final Widget sheet;

  @override
  State<_SheetHost> createState() => _SheetHostState();
}

class _SheetHostState extends State<_SheetHost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showModalBottomSheet<void>(context: context, isScrollControlled: true, useSafeArea: true, barrierColor: PixiColors.ink.withValues(alpha: .18), builder: (_) => widget.sheet);
    });
  }

  @override
  Widget build(BuildContext context) => const Scaffold();
}

/// The "How much?" chooser the way the app opens it: the home screen, then a
/// long press on the check button of habit number [card].
Future<void> chooserShot(WidgetTester t, String name, {int card = 0, AppData? data, Locale locale = const Locale('en'), Size size = const Size(390, 844)}) async {
  await shot(t, name, const HomeScreen(), data: data, locale: locale, size: size);
  debugDisableShadows = false;
  await t.longPress(find.byType(Tick).at(card));
  for (var i = 0; i < 4; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
    await t.pump(const Duration(milliseconds: 400));
  }
  await capture(t, name);
  debugDisableShadows = true;
}

/// Lets a picture tap something that saves.
class _FakeRepository implements Repository {
  @override
  Future<AppData> load() async => AppData.empty();

  @override
  Future<void> save(AppData data) async {}

  @override
  Future<String> exportJson(AppData data) async => '';
}

/// A few frames after a tap, then the picture.
Future<void> settle(WidgetTester t, String name) async {
  debugDisableShadows = false;
  for (var i = 0; i < 4; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
    await t.pump(const Duration(milliseconds: 400));
  }
  await capture(t, name);
  debugDisableShadows = true;
}

void main() {
  setUpAll(loadFonts);
  const small = Size(375, 667), de = Locale('de');
  final demo = Demo.data(today: kShotToday), walk = demo.habits[0], yoga = demo.habits[2];
  final todayKey = Dates.key(kShotToday);

  testWidgets('home', (t) async {
    await shot(t, 'home', const HomeScreen());
    await shot(t, 'home_de', const HomeScreen(), locale: de);
    await shot(t, 'home_small', const HomeScreen(), size: small);
    await shot(t, 'home_empty', const HomeScreen(), data: const AppData(habits: [], done: {}, notes: {}, settings: Settings(onboardingDone: true)));
  });

  testWidgets('habit', (t) async {
    await shot(t, 'habit', HabitScreen(habitId: walk.id));
    await shot(t, 'habit_de', HabitScreen(habitId: yoga.id), locale: de);
    await shot(t, 'habit_weeks', HabitScreen(habitId: walk.id));
    await t.tap(find.text('Weeks'));
    await settle(t, 'habit_weeks');
    await shot(t, 'habit_small', HabitScreen(habitId: walk.id), size: small);
  });

  testWidgets('edit days', (t) async {
    await shot(t, 'edit', EditDaysScreen(habitId: walk.id, day: DateTime(2026, 11, 14)));
    await shot(t, 'edit_de', EditDaysScreen(habitId: walk.id, day: DateTime(2026, 12, 7)), locale: de);
    await shot(t, 'edit_small', EditDaysScreen(habitId: walk.id, day: DateTime(2026, 11, 14)), size: small);
  });

  testWidgets('levels', (t) async {
    // today done lightly (walk), half (read) and in full (meditate): the check buttons take the shade
    AppData mixed({bool german = false}) {
      final d = Demo.data(today: kShotToday, de: german);
      return d.withLevel(d.habits[0].id, todayKey, 1).withLevel(d.habits[1].id, todayKey, 2);
    }

    await shot(t, 'home_levels', const HomeScreen(), data: mixed());
    // the chooser: on a full day, on a light day, on a day that is still open
    await chooserShot(t, 'level_sheet');
    await chooserShot(t, 'level_sheet_de', data: mixed(german: true), locale: de);
    await chooserShot(t, 'level_sheet_small', card: 2, size: small);
    // edit days with the strength control: a medium day, a light one, a full one
    await shot(t, 'edit_level', EditDaysScreen(habitId: walk.id, day: DateTime(2026, 11, 13)), data: demo.withLevel(walk.id, '2026-11-13', 2));
    await shot(t, 'edit_level_de', EditDaysScreen(habitId: walk.id, day: DateTime(2026, 12, 7)), data: Demo.data(today: kShotToday, de: true).withLevel(walk.id, '2026-12-07', 1), locale: de);
    await shot(t, 'edit_level_small', EditDaysScreen(habitId: walk.id, day: DateTime(2026, 11, 20)), data: demo.withLevel(walk.id, '2026-11-20', 3), size: small);
    await shot(t, 'edit_level_small_de', EditDaysScreen(habitId: walk.id, day: DateTime(2026, 9, 24)), data: Demo.data(today: kShotToday, de: true).withLevel(walk.id, '2026-09-24', 2), locale: de, size: small);
  });

  testWidgets('sheet', (t) async {
    await shot(t, 'sheet_new', const _SheetHost(HabitSheet()));
    await shot(t, 'sheet_edit_de', _SheetHost(HabitSheet(habit: yoga)), locale: de);
    await shot(t, 'sheet_small', _SheetHost(HabitSheet(habit: walk)), size: small);
  });

  // The demo year with the quit habit moved to the top, where a picture shows it.
  AppData quitFirst({bool german = false, bool slip = false, bool premium = true}) {
    final d = Demo.data(today: kShotToday, de: german), q = d.habits.firstWhere((h) => h.quit);
    final out = d.copyWith(habits: [q, ...d.habits.where((h) => !h.quit)], settings: d.settings.copyWith(premium: premium));
    return slip ? out.withSlip(q.id, todayKey, true) : out;
  }

  final sugar = demo.habits.firstWhere((h) => h.quit);

  testWidgets('quit habit', (t) async {
    // home: today clean by default, and after a tap on the button
    await shot(t, 'home_quit', const HomeScreen(), data: quitFirst());
    await shot(t, 'home_quit_de', const HomeScreen(), data: quitFirst(german: true), locale: de);
    await shot(t, 'home_quit_slip', const HomeScreen(), data: quitFirst(slip: true));
    await shot(t, 'home_quit_slip_de', const HomeScreen(), data: quitFirst(german: true, slip: true), locale: de);
    await shot(t, 'home_quit_slip_small', const HomeScreen(), data: quitFirst(slip: true), size: small);
    await shot(t, 'home_quit_slip_small_de', const HomeScreen(), data: quitFirst(german: true, slip: true), locale: de, size: small);

    // the first slip ever: one line says what happened
    for (final lang in const ['en', 'de']) {
      final first = quitFirst(german: lang == 'de');
      await shot(t, 'home_quit_hint_$lang', const HomeScreen(),
          data: first.copyWith(settings: first.settings.copyWith(slipHintShown: false)), locale: Locale(lang), size: small, overrides: [repositoryProvider.overrideWithValue(_FakeRepository())]);
      await t.tap(find.byType(QuitTick).first);
      await settle(t, 'home_quit_hint_$lang');
    }

    // its own screen
    await shot(t, 'habit_quit', HabitScreen(habitId: sugar.id));
    await shot(t, 'habit_quit_de', HabitScreen(habitId: sugar.id), locale: de);
    await shot(t, 'habit_quit_small_de', HabitScreen(habitId: sugar.id), locale: de, size: small);

    // edit days: a slip, a clean day, today, a day before it began
    final slipDay = Dates.parse((demo.slipsOf(sugar.id).toList()..sort()).last);
    await shot(t, 'edit_quit', EditDaysScreen(habitId: sugar.id, day: slipDay));
    await shot(t, 'edit_quit_de', EditDaysScreen(habitId: sugar.id, day: DateTime(2026, 12, 5)), locale: de);
    await shot(t, 'edit_quit_small', EditDaysScreen(habitId: sugar.id, day: kShotToday), size: small);
    await shot(t, 'edit_quit_small_de', EditDaysScreen(habitId: sugar.id, day: slipDay), locale: de, size: small);
    await shot(t, 'edit_quit_before', EditDaysScreen(habitId: sugar.id, day: DateTime(2026, 1, 10)));
  });

  testWidgets('sheet: build or quit, reminders', (t) async {
    // a new habit with "Quit a habit" chosen
    for (final lang in const ['en', 'de']) {
      await shot(t, 'sheet_quit_new_$lang', const _SheetHost(HabitSheet()), locale: Locale(lang));
      await t.tap(find.text(lang == 'de' ? 'Aufhören' : 'Quit a habit'));
      await settle(t, 'sheet_quit_new_$lang');
    }
    await shot(t, 'sheet_quit_new_small_de', const _SheetHost(HabitSheet()), locale: de, size: small);
    await t.tap(find.text('Aufhören'));
    await settle(t, 'sheet_quit_new_small_de');

    // reminders: none yet, one (free: the next one is locked), three (the most there are)
    const three = [Reminder(hour: 7, minute: 30), Reminder(hour: 13, minute: 0, days: [1, 2, 3, 4, 5]), Reminder(hour: 21, minute: 15, days: [6, 7])];
    final free = demo.copyWith(settings: demo.settings.copyWith(premium: false));
    await shot(t, 'sheet_reminders_one', _SheetHost(HabitSheet(habit: walk)));
    await shot(t, 'sheet_reminders_free', _SheetHost(HabitSheet(habit: walk)), data: free);
    await shot(t, 'sheet_reminders_free_small_de', _SheetHost(HabitSheet(habit: Demo.data(today: kShotToday, de: true).habits[0])), data: free, locale: de, size: small);
    await shot(t, 'sheet_reminders_three', _SheetHost(HabitSheet(habit: walk.copyWith(reminders: three))));
    await shot(t, 'sheet_reminders_three_small_de', _SheetHost(HabitSheet(habit: yoga.copyWith(reminders: three))), locale: de, size: small);
    await shot(t, 'sheet_quit_edit', _SheetHost(HabitSheet(habit: sugar.copyWith(reminders: const [Reminder()]))));

    // the sheet of one reminder: time on the wheel, weekdays as chips
    await shot(t, 'reminder_sheet', _SheetHost(HabitSheet(habit: walk.copyWith(reminders: three))));
    await t.tap(find.text('13:00'));
    await settle(t, 'reminder_sheet');
    await shot(t, 'reminder_sheet_small_de', _SheetHost(HabitSheet(habit: yoga.copyWith(reminders: three))), locale: de, size: small);
    await t.ensureVisible(find.text('21:15'));
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.text('21:15'));
    await settle(t, 'reminder_sheet_small_de');
  });

  testWidgets('overview', (t) async {
    await shot(t, 'overview', const OverviewScreen());
    await shot(t, 'overview_de', const OverviewScreen(), locale: de);
    await shot(t, 'overview_small', const OverviewScreen(), size: small);
  });

  testWidgets('share', (t) async {
    await shot(t, 'share', ShareScreen(habitId: walk.id));
    await shot(t, 'share_de', ShareScreen(habitId: yoga.id), locale: de);
    await shot(t, 'share_small', ShareScreen(habitId: walk.id), size: small);
  });

  testWidgets('settings', (t) async {
    final free = demo.copyWith(settings: demo.settings.copyWith(premium: false));
    await shot(t, 'settings', const SettingsScreen(), data: free);
    await shot(t, 'settings_de', const SettingsScreen(), locale: de);
    await shot(t, 'settings_small', const SettingsScreen(), size: small, data: free);
    await shot(t, 'set_reminders', const RemindersPage());
    // the daily check-in switched on, with its time and text
    AppData checkIn({bool german = false, String text = ''}) {
      final d = Demo.data(today: kShotToday, de: german);
      return d.copyWith(
        habits: [for (final h in d.habits) h.id == 'demo-read' ? h.copyWith(reminders: const [Reminder(hour: 13, minute: 0, days: [1, 2, 3, 4, 5]), Reminder(hour: 21, minute: 15)]) : h],
        settings: d.settings.copyWith(checkIn: true, checkInHour: 21, checkInMinute: 30, checkInText: text),
      );
    }

    await shot(t, 'set_reminders_checkin', const RemindersPage(), data: checkIn());
    await shot(t, 'set_reminders_checkin_de', const RemindersPage(), data: checkIn(german: true), locale: de);
    await shot(t, 'set_reminders_checkin_small', const RemindersPage(), data: checkIn(text: 'Lights low, phone away. How was today?'), size: small);
    await shot(t, 'set_reminders_checkin_small_de', const RemindersPage(), data: checkIn(german: true), locale: de, size: small);
    // the reminders of one habit, and the time of the check-in
    await shot(t, 'set_reminders_habit', const RemindersPage(), data: checkIn());
    await t.tap(find.text('Read'));
    await settle(t, 'set_reminders_habit');
    await shot(t, 'set_reminders_time_de', const RemindersPage(), data: checkIn(german: true), locale: de, size: small);
    await t.tap(find.text('Uhrzeit'));
    await settle(t, 'set_reminders_time_de');
    await shot(t, 'settings_checkin', const SettingsScreen(), data: checkIn());
    await shot(t, 'set_reorder', const ReorderPage());
    await shot(t, 'set_categories', const CategoriesPage(), locale: de);
    await shot(t, 'set_archive', const ArchivePage());
  });
}

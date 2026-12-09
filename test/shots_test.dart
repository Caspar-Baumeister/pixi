// Renders the screens with demo data to build/shots/*.png. Not a real test:
// it only has to run through. Look at the pictures.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixi/core/dates.dart';
import 'package:pixi/core/demo_data.dart';
import 'package:pixi/core/theme.dart';
import 'package:pixi/features/habit/edit_days_screen.dart';
import 'package:pixi/features/habit/habit_screen.dart';
import 'package:pixi/features/habit/habit_sheet.dart';
import 'package:pixi/features/home/home_screen.dart';
import 'package:pixi/features/overview/overview_screen.dart';
import 'package:pixi/features/settings/settings_pages.dart';
import 'package:pixi/features/settings/settings_screen.dart';
import 'package:pixi/features/share/share_screen.dart';
import 'package:pixi/models/habit.dart';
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
    await shot(t, 'set_reorder', const ReorderPage());
    await shot(t, 'set_categories', const CategoriesPage(), locale: de);
    await shot(t, 'set_archive', const ArchivePage());
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dates.dart';
import '../../core/icons.dart';
import '../../core/stats.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/providers.dart';
import '../../models/habit.dart';
import '../../services/analytics.dart';
import '../../widgets/level_picker.dart';
import '../../widgets/quit_tick.dart';
import '../../widgets/ui.dart';
import '../../widgets/year_mosaic.dart';
import '../feedback/feedback_sheet.dart';
import '../habit/habit_screen.dart';
import '../habit/habit_sheet.dart';
import '../overview/overview_screen.dart';
import '../settings/settings_screen.dart';

/// All habits at a glance: one card each, the year as a circle, the check
/// mark for today in its middle.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> with WidgetsBindingObserver {
  /// Category filter, '' = all.
  String _category = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
    Analytics.instance.screen('home');
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
    if (state == AppLifecycleState.paused) ref.read(appProvider.notifier).flush();
  }

  /// A new day may have begun, and widgets may have been ticked meanwhile.
  void _refresh() {
    if (!mounted) return;
    final today = ref.read(clockProvider)();
    if (!Dates.sameDay(ref.read(todayProvider), today)) ref.read(todayProvider.notifier).state = today;
    ref.read(appProvider.notifier).collectWidgetToggles();
  }

  /// A tap on the check button: done in full, or not done again.
  void _toggle(Habit h) => h.quit ? _slip(h) : _mark(h, ref.read(appProvider).isDone(h.id, ref.read(todayProvider)) ? 0 : 3);

  /// A tap on the button of a quit habit: today was a slip, or it was not
  /// after all. Nothing is asked; the first time one line says what happened.
  void _slip(Habit h) {
    final today = ref.read(todayProvider), notifier = ref.read(appProvider.notifier), data = ref.read(appProvider);
    final slip = !data.isSlip(h.id, today);
    notifier.setSlip(h.id, today, slip);
    if (!slip) return;
    Analytics.instance.track('habit_slip', {'source': 'home'});
    if (!data.settings.slipHintShown) {
      notifier.updateSettings((s) => s.copyWith(slipHintShown: true));
      showPixiSnack(context, S.of(context).t('quit_slip_hint'));
    }
  }

  /// A long press on the check button: how much was it today?
  Future<void> _choose(Habit h) async {
    final level = await LevelSheet.show(context, habit: h, level: ref.read(appProvider).levelOf(h.id, ref.read(todayProvider)));
    if (level != null && mounted) _mark(h, level);
  }

  /// Sets today's level of [h]: 0 not done, 1 light, 2 medium, 3 full.
  void _mark(Habit h, int level) {
    final today = ref.read(todayProvider), notifier = ref.read(appProvider.notifier);
    final wasDone = ref.read(appProvider).isDone(h.id, today);
    notifier.setLevel(h.id, today, level);
    if (wasDone || level == 0) return;
    Analytics.instance.track('habit_checked', {'source': 'home', 'level': level});
    // Once, after a first small streak: ask how it is going.
    final data = ref.read(appProvider);
    if (!data.settings.feedbackShown && data.settings.checks >= 12 && habitStats(h, data.doneOf(h.id)).current >= 3) {
      notifier.updateSettings((s) => s.copyWith(feedbackShown: true));
      Future<void>.delayed(const Duration(milliseconds: 700), () {
        if (mounted) FeedbackSheet.show(context, kind: FeedbackKind.streak);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final data = ref.watch(appProvider), today = ref.watch(todayProvider), stats = ref.watch(statsProvider);
    final all = data.active, cats = data.categories;
    if (_category.isNotEmpty && !cats.contains(_category)) _category = '';
    final habits = _category.isEmpty ? all : all.where((h) => h.category == _category).toList();
    final doneCount = habits.where((h) => data.isDone(h.id, today)).length;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          SizedBox(
            height: 50,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(children: [
                RoundBtn('sliders', stroke: 1.8, onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen()))),
                const SizedBox(width: 12),
                Expanded(child: Text('Pixi', style: PixiText.w(21, 800, spacing: -.4))),
                RoundBtn('chart', iconSize: 19, onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const OverviewScreen()))),
                const SizedBox(width: 8),
                RoundBtn('plus', dark: true, stroke: 2.3, onTap: () => HabitSheet.show(context, ref)),
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 10),
            child: Row(children: [
              Expanded(child: Text(s.date(today), style: PixiText.label(size: 13.5))),
              if (habits.isNotEmpty) Text(s.t('n_of_m_done', {'n': '$doneCount', 'm': '${habits.length}'}), style: PixiText.w(13.5, 700)),
            ]),
          ),
          if (cats.length >= 2)
            SizedBox(
              height: 38,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
                children: [
                  for (final c in ['', ...cats])
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: GestureDetector(
                        onTap: () => setState(() => _category = c),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: c == _category ? PixiColors.ink : PixiColors.card,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: c == _category ? null : kCardShadow,
                          ),
                          alignment: Alignment.center,
                          child: Text(c.isEmpty ? s.t('all') : c, style: PixiText.w(13, 700, color: c == _category ? Colors.white : PixiColors.inkSoft)),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          Expanded(
            child: all.isEmpty
                ? _Empty(onAdd: () => HabitSheet.show(context, ref))
                : ListView.separated(
                    padding: EdgeInsets.fromLTRB(16, 0, 16, 24 + MediaQuery.of(context).padding.bottom),
                    itemCount: habits.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final h = habits[i];
                      return HabitCard(
                        key: ValueKey(h.id),
                        habit: h,
                        states: yearStates(h, data.doneOf(h.id), today.year, today: today),
                        strength: yearStrength(data.doneOf(h.id), data.levelsOf(h.id), today.year),
                        year: today.year,
                        stats: stats[h.id] ?? const HabitStats(),
                        done: data.isDone(h.id, today),
                        level: data.levelOf(h.id, today),
                        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => HabitScreen(habitId: h.id))),
                        onToggle: () => _toggle(h),
                        onLevel: () => _choose(h),
                      );
                    },
                  ),
          ),
        ]),
      ),
    );
  }
}

class HabitCard extends StatelessWidget {
  const HabitCard({
    super.key,
    required this.habit,
    required this.states,
    required this.year,
    required this.stats,
    required this.done,
    this.level,
    this.strength,
    this.onTap,
    this.onToggle,
    this.onLevel,
  });

  final Habit habit;
  final List<int> states;
  final int year;
  final HabitStats stats;
  final bool done;

  /// How strongly today was done (1 light, 2 medium, else full), for the
  /// shade of the check button.
  final int? level;

  /// Per day of the year, the shades of the circle (stats.dart, yearStrength).
  final List<int>? strength;
  final VoidCallback? onTap;
  final VoidCallback? onToggle;

  /// Long press on the check button.
  final VoidCallback? onLevel;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context), c = Color(habit.color);
    return PCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(16, 12, 6, 12),
      child: SizedBox(
        height: 100,
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
              Row(children: [
                IconTile(habit.icon, color: c, ground: c.tint(.15), size: 40, radius: 13, iconSize: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                    Text(habit.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.title()),
                    Text(habit.note.isEmpty ? s.rhythm(habit) : habit.note, maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.label()),
                  ]),
                ),
              ]),
              const SizedBox(height: 14),
              Row(children: [
                _Chip(icon: 'flame', color: c, text: s.streak(habit, stats.current)),
                const SizedBox(width: 6),
                _Chip(text: '${(stats.rate * 100).round()}%'),
              ]),
            ]),
          ),
          const SizedBox(width: 4),
          YearMosaic(
            year: year,
            states: states,
            strength: strength,
            color: c,
            size: 100,
            // a quit habit has no levels, so no long press either
            center: habit.quit ? QuitTick(clean: done, color: c, onTap: onToggle) : Tick(done: done, level: level, color: c, onTap: onToggle, onLongPress: onLevel),
          ),
        ]),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.text, this.icon, this.color});
  final String text;
  final String? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(color: PixiColors.soft, borderRadius: BorderRadius.circular(10)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[PixiIcon(icon!, size: 13, stroke: 2.2, color: color ?? PixiColors.ink), const SizedBox(width: 4)],
          Text(text, style: PixiText.w(12.5, 700, color: PixiColors.inkSoft)),
        ]),
      );
}

class _Empty extends StatelessWidget {
  const _Empty({required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context), year = Dates.today().year;
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 0, 32, 80),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        YearMosaic(
          year: year,
          states: List<int>.filled(Dates.daysInYear(year), -1),
          color: PixiColors.accents[0],
          size: 190,
          r0: 40,
          ground: PixiColors.paper,
        ),
        const SizedBox(height: 26),
        Text(s.t('empty_title'), textAlign: TextAlign.center, style: PixiText.heavy(24)),
        const SizedBox(height: 8),
        Text(s.t('empty_body'), textAlign: TextAlign.center, style: PixiText.label(size: 15)),
        const SizedBox(height: 24),
        SizedBox(width: 220, child: PrimaryBtn(label: s.t('add_habit'), color: PixiColors.ink, icon: 'plus', onTap: onAdd)),
      ]),
    );
  }
}

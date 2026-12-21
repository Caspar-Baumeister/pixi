import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_review/in_app_review.dart';

import '../../core/dates.dart';
import '../../core/demo_data.dart';
import '../../core/dev_flow.dart';
import '../../core/icons.dart';
import '../../core/stats.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/providers.dart';
import '../../models/habit.dart';
import '../../models/habit_templates.dart';
import '../../services/analytics.dart';
import '../../services/notification_service.dart';
import '../../services/plan_links.dart';
import '../../widgets/ui.dart';
import '../../widgets/year_mosaic.dart';
import '../home/home_screen.dart' show HabitCard;
import '../plan/plan_import.dart';
import 'widget_demo.dart';

/// The steps, in order. The enum names are the `name` of
/// `onboarding_step_viewed`, so renaming one changes the funnel.
enum _Step { welcome, quoteDo, goals, pace, pick, tick, quoteSystem, preview, widgets, reminder, review }

/// First run: a promise, two light questions, pick up to four habits, tick
/// the first one, see where it leads, see the home screen widgets, allow a
/// reminder, done. Nothing is
/// written before the end: the habits, today's check mark and
/// `onboardingDone` are stored together in [_OnboardingState._finish]. The
/// app shell shows the paywall once afterwards, then the home screen.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingState();
}

class _OnboardingState extends ConsumerState<OnboardingScreen> {
  _Step _step = _Step.welcome;
  bool _forward = true;

  final Set<String> _goals = {};
  String? _pace;

  /// Template keys, at most [kFreeHabitLimit].
  final Set<String> _picked = {};
  bool _pickTouched = false;

  /// What fits the answers, shown first in the list.
  List<String> _suggested = const [];

  /// Today's check mark of the first habit, and whether it was ever set.
  bool _ticked = false, _tickedOnce = false;
  String? _tickKey;

  int _hour = 20, _minute = 0;
  bool _timeTouched = false;
  bool _reminderOn = false;
  bool _busy = false, _finished = false;

  /// The habits of a plan from the resolution calculator (website). With a
  /// plan the questions and the suggestions are skipped: its habits take
  /// the place of the picked ones, from the first check mark on.
  List<Habit>? _plan;
  bool _planOpen = false;

  @override
  void initState() {
    super.initState();
    _trackStep();
    PlanLinks.instance.pending.addListener(_planLink);
    WidgetsBinding.instance.addPostFrameCallback((_) => _planLink());
  }

  @override
  void dispose() {
    PlanLinks.instance.pending.removeListener(_planLink);
    super.dispose();
  }

  /// A plan link was opened while the onboarding is up.
  void _planLink() {
    if (!mounted || _finished || _planOpen || PlanLinks.instance.pending.value == null) return;
    final link = PlanLinks.instance.take();
    if (link != null) _offerPlan(link, 'link');
  }

  /// The small button on the first screen: the plan the calculator copied.
  /// The clipboard is only read on this tap.
  Future<void> _pastePlan() async {
    if (_busy || _planOpen) return;
    var text = '';
    try {
      text = (await Clipboard.getData(Clipboard.kTextPlain))?.text ?? '';
    } catch (e) {
      debugPrint('Reading the clipboard failed: $e');
    }
    if (mounted) await _offerPlan(text, 'clipboard');
  }

  /// Shows what is in the plan. After a yes its habits become the chosen
  /// ones and the flow goes on where it goes after picking habits.
  Future<void> _offerPlan(String text, String source) async {
    if (_planOpen) return;
    final plan = PlanImport.read(context, text, source: source, quiet: source == 'link');
    if (plan == null) return;
    _planOpen = true;
    final habits = planHabits(plan, id: (i) => 'ob-plan-$i', today: ref.read(todayProvider));
    final check = checkPlan(habits, ref.read(appProvider));
    Analytics.instance.track('plan_import_shown', {'count': habits.length, 'source': source});
    final yes = await PlanSheet.show(context, plan: plan, habits: habits, check: check);
    _planOpen = false;
    if (!yes || !mounted || _finished) return;
    if (check.add.isEmpty) {
      // only on top of existing data: nothing new fits
      showPixiSnack(context, S.of(context).t(check.over.isEmpty ? 'plan_all_twins' : 'limit_snack'));
      return;
    }
    Analytics.instance.track('plan_imported', {'count': check.add.length, 'skipped': check.skipped, 'source': source});
    _answer('habits', 'plan');
    final rem = check.add.first.reminders.firstOrNull;
    setState(() {
      _plan = check.add;
      _tickKey = 'plan';
      _ticked = _tickedOnce = false;
      if (!_timeTouched) {
        _hour = rem?.hour ?? 20;
        _minute = rem == null ? 0 : rem.minute - rem.minute % 5; // the wheel turns in steps of five
      }
    });
    if (check.over.isNotEmpty) showPixiSnack(context, S.of(context).t('ob_pick_limit'));
    _go(_Step.tick);
  }

  int get _index => _step.index;

  void _trackStep() => Analytics.instance.track('onboarding_step_viewed', {'step': _index + 1, 'name': _step.name});

  void _answer(String question, String answer) => Analytics.instance.track('onboarding_answer', {'question': question, 'answer': answer});

  void _go(_Step s, {bool forward = true}) {
    HapticFeedback.selectionClick();
    setState(() {
      _forward = forward;
      _step = s;
    });
    _trackStep();
  }

  void _back() {
    if (_index == 0 || _busy) return;
    // with a plan there are no questions between the welcome and the first check mark
    if (_plan != null && _step == _Step.tick) return _go(_Step.welcome, forward: false);
    _go(_Step.values[_index - 1], forward: false);
  }

  /// The chosen templates in the order of the list (morning to evening).
  List<HabitTemplate> get _chosen => [for (final t in kHabitTemplates) if (_picked.contains(t.key)) t];

  void _next() {
    switch (_step) {
      case _Step.welcome:
        _go(_plan != null ? _Step.tick : _Step.quoteDo);
      case _Step.quoteDo:
        _go(_Step.goals);
      case _Step.goals:
        _answer('goals', _goals.isEmpty ? 'none' : (_goals.toList()..sort()).join(','));
        _go(_Step.pace);
      case _Step.pace:
        final pace = _pace;
        if (pace == null) return;
        _answer('pace', pace);
        final count = switch (pace) { 'one' => 1, 'four' => 4, _ => _goals.length >= 3 ? 3 : 2 };
        _suggested = suggestTemplates(_goals, 4);
        if (!_pickTouched) {
          _picked
            ..clear()
            ..addAll(_suggested.take(count));
        }
        _go(_Step.pick);
      case _Step.pick:
        final chosen = _chosen;
        if (chosen.isEmpty) return;
        _answer('habits', chosen.map((t) => t.key).join(','));
        if (_tickKey != chosen.first.key) {
          _tickKey = chosen.first.key;
          _ticked = _tickedOnce = false;
        }
        if (!_timeTouched) {
          final (h, m) = switch (chosen.first.group) { 'morning' => (7, 30), 'body' => (18, 0), 'evening' => (21, 0), _ => (20, 0) };
          _hour = h;
          _minute = m;
        }
        _go(_Step.tick);
      case _Step.tick:
        if (!_tickedOnce) return;
        _go(_Step.quoteSystem);
      case _Step.quoteSystem:
        _go(_Step.preview);
      case _Step.preview:
        _go(_Step.widgets);
      case _Step.widgets:
        _go(_Step.reminder);
      case _Step.reminder:
        _askReminder();
      case _Step.review:
        _rate();
    }
  }

  void _toggleGoal(String key) {
    HapticFeedback.selectionClick();
    setState(() => _goals.contains(key) ? _goals.remove(key) : _goals.add(key));
  }

  void _choosePace(String key) {
    HapticFeedback.selectionClick();
    setState(() => _pace = key);
    // a single choice needs no second tap
    Future<void>.delayed(const Duration(milliseconds: 260), () {
      if (mounted && _step == _Step.pace && _pace == key) _next();
    });
  }

  void _togglePick(String key) {
    if (!_picked.contains(key) && _picked.length >= kFreeHabitLimit) {
      HapticFeedback.heavyImpact();
      showPixiSnack(context, S.of(context).t('ob_pick_limit'));
      return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      _pickTouched = true;
      _picked.contains(key) ? _picked.remove(key) : _picked.add(key);
    });
  }

  void _toggleTick() {
    setState(() {
      _ticked = !_ticked;
      if (_ticked && !_tickedOnce) {
        _tickedOnce = true;
        Analytics.instance.track('onboarding_first_tick', {'habit': _tickKey ?? ''});
      }
    });
  }

  // Counts the permission requests, so an answer that arrives after the
  // user already chose "Not now" is ignored.
  int _askRun = 0;

  Future<void> _askReminder() async {
    if (_busy) return;
    final run = ++_askRun;
    setState(() => _busy = true);
    var ok = false;
    try {
      ok = await NotificationService.instance.requestPermission();
    } catch (e) {
      debugPrint('Notification permission failed: $e');
    }
    if (!mounted || run != _askRun) return;
    Analytics.instance.track('onboarding_notifications', {'choice': ok ? 'allowed' : 'denied'});
    setState(() {
      _busy = false;
      _reminderOn = ok;
    });
    _go(_Step.review);
  }

  /// Also works while the system has not answered the permission request
  /// yet, so nobody is ever stuck on this step.
  void _skipReminder() {
    _askRun++;
    _busy = false;
    _reminderOn = false;
    Analytics.instance.track('onboarding_notifications', {'choice': 'later'});
    _go(_Step.review);
  }

  /// Apple's own rating sheet (it decides whether it shows). Never blocks:
  /// the flow goes on either way.
  Future<void> _rate() async {
    if (_busy) return;
    setState(() => _busy = true);
    Analytics.instance.track('onboarding_review_prompted');
    try {
      final review = InAppReview.instance;
      if (await review.isAvailable()) await review.requestReview();
    } catch (e) {
      debugPrint('In-app review failed: $e');
    }
    _finish();
  }

  /// Stores everything in one go and hands over to the app shell.
  void _finish() {
    if (_finished) return;
    _finished = true;
    final s = S.of(context);
    final notifier = ref.read(appProvider.notifier), today = ref.read(todayProvider);
    final existing = ref.read(appProvider).active;
    final plan = _plan;
    final chosen = plan ?? [for (final t in _chosen) habitFromTemplate(t, id: '', s: s, today: today)];
    String? firstId;
    for (var i = 0; i < chosen.length; i++) {
      final own = chosen[i].reminders;
      var h = _withId(chosen[i], '${notifier.newId()}$i', Dates.key(today));
      // the chosen time for the first habit; a plan may bring times of its own for the others
      h = h.copyWith(reminders: !_reminderOn ? const [] : (i > 0 && own.isNotEmpty ? own : [Reminder(hour: _hour, minute: _minute, days: h.reminderDays)]));
      // The dev flow runs the onboarding on top of existing data: no doubles.
      final twin = existing.where((e) => e.name == h.name && e.icon == h.icon).firstOrNull;
      if (twin == null && notifier.canAddHabit) notifier.addHabit(h);
      if (i == 0) firstId = twin?.id ?? h.id;
    }
    if (_ticked && firstId != null && ref.read(appProvider).habits.any((h) => h.id == firstId)) {
      notifier.toggle(firstId, today, true);
    }
    Analytics.instance.track('onboarding_completed', {'reminder': _reminderOn, 'habits': chosen.length, 'ticked': _ticked, 'plan': plan != null});
    DevFlow.onboardingDone.value = true;
    notifier.updateSettings((x) => x.copyWith(onboardingDone: true));
    unawaited(notifier.flush().catchError((Object e) => debugPrint('Saving after onboarding failed: $e')));
  }

  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final s = S.of(context), accent = ref.watch(accentProvider), today = ref.watch(todayProvider);
    final chosen = _chosen;
    // "ob-" ids only live inside this screen; the real ones are made at the end.
    final habits = _plan ?? [for (final t in chosen) habitFromTemplate(t, id: 'ob-${t.key}', s: s, today: today)];

    final Widget body = switch (_step) {
      _Step.welcome => _Welcome(accent: accent, today: today),
      _Step.quoteDo => _Quote(text: s.t('ob_q1_text'), by: s.t('ob_q1_by'), source: s.t('ob_q1_src'), accent: accent),
      _Step.goals => _Goals(selected: _goals, onToggle: _toggleGoal),
      _Step.pace => _Pace(selected: _pace, onSelect: _choosePace),
      _Step.pick => _Pick(selected: _picked, suggested: _suggested, onToggle: _togglePick),
      _Step.tick => _TickStage(habits: habits, today: today, done: _ticked, everDone: _tickedOnce, onToggle: _toggleTick),
      _Step.quoteSystem => _Quote(
          lead: s.t('ob_q2_lead'),
          text: s.t('ob_q2_text'),
          by: s.t('ob_q2_by'),
          source: s.t('ob_q2_src'),
          after: s.t('ob_q2_after'),
          accent: accent,
        ),
      _Step.preview => _Preview(today: today),
      _Step.widgets => _Widgets(chosen: chosen, plan: _plan, today: today),
      _Step.reminder => _Reminder(
          habit: habits.isEmpty ? null : habits.first,
          accent: accent,
          hour: _hour,
          minute: _minute,
          onChanged: (h, m) => setState(() {
            _timeTouched = true;
            _hour = h;
            _minute = m;
          }),
        ),
      _Step.review => const _Review(),
    };

    final (String label, bool enabled) = switch (_step) {
      _Step.welcome => (s.t('ob_welcome_cta'), true),
      _Step.pace => (s.t('flow_continue'), _pace != null),
      _Step.pick => (chosen.isEmpty ? s.t('ob_pick_cta_none') : s.n('ob_pick_cta', chosen.length), chosen.isNotEmpty),
      _Step.tick => (s.t('flow_continue'), _tickedOnce),
      _Step.reminder => (s.t('ob_rem_cta'), !_busy),
      _Step.review => (s.t('ob_review_cta'), !_busy),
      _ => (s.t('flow_continue'), true),
    };
    final (String? second, VoidCallback? onSecond) = switch (_step) {
      _Step.welcome => (s.t('ob_plan_paste'), _pastePlan),
      _Step.reminder => (s.t('ob_rem_later'), _skipReminder),
      _Step.review => (s.t('ob_review_later'), _busy ? null : _finish),
      _ => (null, null),
    };
    final first = _index == 0;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        backgroundColor: PixiColors.paper,
        body: SafeArea(
          child: Column(children: [
            SizedBox(
              height: 50,
              child: IgnorePointer(
                ignoring: first,
                child: AnimatedOpacity(
                  opacity: first ? 0 : 1,
                  duration: const Duration(milliseconds: 250),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Row(children: [
                      RoundBtn('back', stroke: 2.2, onTap: _back),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          child: _Progress(value: (_index + 1) / _Step.values.length, color: accent),
                        ),
                      ),
                      const SizedBox(width: 40),
                    ]),
                  ),
                ),
              ),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 340),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                layoutBuilder: (current, previous) => Stack(fit: StackFit.expand, children: [...previous, if (current != null) current]),
                transitionBuilder: (child, anim) {
                  final incoming = child.key == ValueKey(_step);
                  final dx = (incoming ? 1 : -1) * (_forward ? 1 : -1) * .07;
                  return FadeTransition(
                    opacity: anim,
                    child: SlideTransition(position: Tween(begin: Offset(dx, 0), end: Offset.zero).animate(anim), child: child),
                  );
                },
                child: KeyedSubtree(key: ValueKey(_step), child: body),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                PrimaryBtn(label: label, color: PixiColors.ink, onTap: enabled ? _next : null),
                AnimatedSize(
                  duration: const Duration(milliseconds: 200),
                  alignment: Alignment.topCenter,
                  child: second == null
                      ? const SizedBox(width: double.infinity)
                      : GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: onSecond,
                          child: Container(
                            height: 46,
                            width: double.infinity,
                            alignment: Alignment.center,
                            child: first
                                // the quiet way in for someone who comes from the calculator
                                ? FittedBox(fit: BoxFit.scaleDown, child: Text(second, maxLines: 1, style: PixiText.w(14, 600, color: PixiColors.muted)))
                                : Text(second, style: PixiText.w(15.5, 700, color: PixiColors.inkSoft)),
                          ),
                        ),
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

/// [h] under the id it is stored with, beginning on [createdOn].
Habit _withId(Habit h, String id, String createdOn) => Habit(
      id: id,
      name: h.name,
      note: h.note,
      icon: h.icon,
      color: h.color,
      period: h.period,
      days: h.days,
      times: h.times,
      reminders: h.reminders,
      category: h.category,
      createdOn: createdOn,
      quit: h.quit,
    );

// -----------------------------------------------------------------------------
// Shared pieces

class _Progress extends StatelessWidget {
  const _Progress({required this.value, required this.color});
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(end: value),
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
        builder: (context, v, _) => Container(
          height: 6,
          decoration: BoxDecoration(color: PixiColors.line, borderRadius: BorderRadius.circular(3)),
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: v.clamp(0.0, 1.0),
            child: Container(decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
          ),
        ),
      );
}

/// Headline and one explaining line of a step.
class _Head extends StatelessWidget {
  const _Head(this.title, this.sub, {super.key, this.center = false});
  final String title, sub;
  final bool center;

  @override
  Widget build(BuildContext context) {
    final small = MediaQuery.sizeOf(context).height < 700;
    final align = center ? TextAlign.center : TextAlign.start;
    return Column(crossAxisAlignment: center ? CrossAxisAlignment.center : CrossAxisAlignment.start, children: [
      Text(title, textAlign: align, style: PixiText.serif(small ? 26 : 29)),
      const SizedBox(height: 9),
      Text(sub, textAlign: align, style: PixiText.w(15, 500, color: PixiColors.inkSoft, height: 1.38)),
    ]);
  }
}

/// A complete demo year (the one before [today]'s), so previews look the same
/// in January as in December.
({int year, AppData data, DateTime end}) _demoYear(DateTime today, bool de) {
  final year = today.year - 1, end = DateTime(year, 12, 31);
  return (year: year, data: Demo.data(today: end, de: de), end: end);
}

// -----------------------------------------------------------------------------
// 1. Welcome

class _Welcome extends StatelessWidget {
  const _Welcome({required this.accent, required this.today});
  final Color accent;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context), small = MediaQuery.sizeOf(context).height < 700;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 26),
      child: Column(children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, c) => Center(
              child: _FillingCircle(size: min(c.maxWidth - 8, c.maxHeight - 12).clamp(150.0, 340.0), first: accent, today: today),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(s.t('ob_welcome_title'), textAlign: TextAlign.center, style: PixiText.serif(small ? 25 : 28.5)),
        const SizedBox(height: 10),
        Text(s.t('ob_welcome_sub'), textAlign: TextAlign.center, style: PixiText.w(15, 500, color: PixiColors.inkSoft, height: 1.38)),
        SizedBox(height: small ? 10 : 22),
      ]),
    );
  }
}

/// A year circle that fills from January to December, pops its check mark
/// and then starts over in the colour of the next habit.
class _FillingCircle extends StatefulWidget {
  const _FillingCircle({required this.size, required this.first, required this.today});
  final double size;
  final Color first;
  final DateTime today;

  @override
  State<_FillingCircle> createState() => _FillingCircleState();
}

class _FillingCircleState extends State<_FillingCircle> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 5200));
  late final int _year;
  late final List<List<int>> _patterns;
  late final List<Color> _colors;
  int _k = 0;

  @override
  void initState() {
    super.initState();
    final demo = _demoYear(widget.today, false);
    _year = demo.year;
    // the habits that are planned for every day give the fullest pictures
    _patterns = [
      for (final i in const [0, 1, 4, 3]) yearStates(demo.data.habits[i], demo.data.doneOf(demo.data.habits[i].id), _year, today: demo.end),
    ];
    _colors = [widget.first, PixiColors.habit[4], PixiColors.habit[0], PixiColors.habit[3]];
    _c
      ..addStatusListener((st) {
        if (st != AnimationStatus.completed || !mounted) return;
        setState(() => _k++);
        _c.forward(from: 0);
      })
      ..forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = _patterns.length, cur = _patterns[_k % n], prev = _patterns[(_k + n - 1) % n];
    final colCur = _colors[_k % n], colPrev = _colors[(_k + n - 1) % n];
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final sweep = Curves.easeInOutCubic.transform((_c.value / .56).clamp(0.0, 1.0));
        final front = (sweep * cur.length).round();
        final states = List<int>.generate(cur.length, (i) {
          if (i < front) return cur[i] > 0 ? 2 : cur[i];
          if (_k == 0) return -1;
          return i < prev.length ? prev[i].clamp(-1, 1) : -1;
        });
        return YearMosaic(
          year: _year,
          states: states,
          color: colCur,
          levels: [colPrev, colCur],
          size: widget.size,
          r0: 40,
          ground: PixiColors.paper,
          center: Tick(done: _c.value > .6, color: colCur, size: widget.size * .29, border: 3.5),
        );
      },
    );
  }
}

// -----------------------------------------------------------------------------
// A quote, set large

/// One sentence somebody else said better, with who said it and where.
/// [lead] and [after] are Pixi's own words around it.
class _Quote extends StatelessWidget {
  const _Quote({required this.text, required this.by, required this.source, required this.accent, this.lead, this.after});
  final String text, by, source;
  final String? lead, after;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final small = MediaQuery.sizeOf(context).height < 700;
    Widget rise(int i, Widget child) => TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: Duration(milliseconds: 520 + i * 160),
          curve: Interval(i * .16 / (.52 + i * .16), 1, curve: Curves.easeOutCubic),
          builder: (context, t, c) => Opacity(opacity: t, child: Transform.translate(offset: Offset(0, 14 * (1 - t)), child: c)),
          child: child,
        );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (lead != null) ...[
          rise(0, Text(lead!, style: PixiText.w(16, 600, color: PixiColors.inkSoft, height: 1.35))),
          const SizedBox(height: 4),
        ],
        // the opening mark, large and in the accent colour
        rise(0, SizedBox(height: small ? 58 : 70, child: Text('\u201C', style: PixiText.serif(small ? 92 : 112, color: accent, weight: 700)))),
        rise(1, Text(text, style: PixiText.serif(small ? 27 : 32, weight: 600).copyWith(height: 1.2))),
        const SizedBox(height: 26),
        rise(
          2,
          Row(children: [
            Container(width: 26, height: 3, decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(2))),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(by, style: PixiText.title(size: 16)),
                const SizedBox(height: 2),
                Text(source, style: PixiText.label(size: 13.5)),
              ]),
            ),
          ]),
        ),
        if (after != null) ...[
          const SizedBox(height: 34),
          rise(3, Text(after!, style: PixiText.w(16, 600, color: PixiColors.inkSoft, height: 1.35))),
        ],
        const SizedBox(height: 30),
      ]),
    );
  }
}

// -----------------------------------------------------------------------------
// 2. What would you like more of?

class _Goals extends StatelessWidget {
  const _Goals({required this.selected, required this.onToggle});
  final Set<String> selected;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 10, 24, 12),
      children: [
        _Head(s.t('ob_goals_title'), s.t('ob_goals_sub')),
        const SizedBox(height: 20),
        for (var i = 0; i < kHabitGoals.length; i += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(children: [
              for (final g in kHabitGoals.skip(i).take(2)) ...[
                if (g != kHabitGoals[i]) const SizedBox(width: 10),
                Expanded(
                  child: _GoalTile(
                    icon: g.$2,
                    color: PixiColors.habit[g.$3],
                    label: s.t('ob_goal_${g.$1}'),
                    selected: selected.contains(g.$1),
                    onTap: () => onToggle(g.$1),
                  ),
                ),
              ],
            ]),
          ),
      ],
    );
  }
}

class _GoalTile extends StatelessWidget {
  const _GoalTile({required this.icon, required this.color, required this.label, required this.selected, required this.onTap});
  final String icon, label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 170),
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: 11),
        decoration: BoxDecoration(
          color: selected ? color.tint(.11) : PixiColors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? color : Colors.transparent, width: 1.8),
          boxShadow: selected ? null : kCardShadow,
        ),
        child: Row(children: [
          Stack(clipBehavior: Clip.none, children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 170),
              width: 38,
              height: 38,
              decoration: BoxDecoration(color: selected ? color : color.tint(.15), borderRadius: BorderRadius.circular(12)),
              alignment: Alignment.center,
              child: PixiIcon(icon, size: 19, color: selected ? Colors.white : color),
            ),
            Positioned(
              right: -6,
              top: -6,
              child: AnimatedScale(
                scale: selected ? 1 : 0,
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutBack,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(color: PixiColors.card, shape: BoxShape.circle, border: Border.all(color: color, width: 1.6)),
                  alignment: Alignment.center,
                  child: PixiIcon('check', size: 10, stroke: 3.4, color: color),
                ),
              ),
            ),
          ]),
          const SizedBox(width: 10),
          Expanded(child: Text(label, maxLines: 2, overflow: TextOverflow.ellipsis, style: PixiText.w(14.5, 700, height: 1.15, spacing: -.1))),
        ]),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// 3. How many to start with?

class _Pace extends StatelessWidget {
  const _Pace({required this.selected, required this.onSelect});
  final String? selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 10, 24, 12),
      children: [
        _Head(s.t('ob_pace_title'), s.t('ob_pace_sub')),
        const SizedBox(height: 22),
        for (final (key, count) in const [('one', 1), ('few', 3), ('four', 4)])
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onSelect(key),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 170),
                height: 78,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                decoration: BoxDecoration(
                  color: PixiColors.card,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: selected == key ? PixiColors.ink : Colors.transparent, width: 1.8),
                  boxShadow: kCardShadow,
                ),
                child: Row(children: [
                  SizedBox(width: 46, height: 46, child: CustomPaint(painter: _RingsPainter(count))),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(s.t('ob_pace_$key'), style: PixiText.title(size: 17)),
                      const SizedBox(height: 2),
                      Text(s.t('ob_pace_${key}_note'), maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.label(size: 13.5)),
                    ]),
                  ),
                  _Radio(on: selected == key),
                ]),
              ),
            ),
          ),
      ],
    );
  }
}

/// One, three or four small habit circles.
class _RingsPainter extends CustomPainter {
  _RingsPainter(this.count);
  final int count;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final spots = switch (count) {
      1 => [c],
      3 => [c + const Offset(-10.5, -9), c + const Offset(10.5, -9), c + const Offset(0, 9.5)],
      _ => [c + const Offset(-10.5, -10.5), c + const Offset(10.5, -10.5), c + const Offset(-10.5, 10.5), c + const Offset(10.5, 10.5)],
    };
    final r = count == 1 ? 15.0 : 7.6, w = count == 1 ? 8.5 : 4.4;
    for (var i = 0; i < spots.length; i++) {
      canvas.drawCircle(
          spots[i],
          r - w / 2,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = w
            ..color = PixiColors.habit[const [2, 0, 4, 3][i]]);
    }
  }

  @override
  bool shouldRepaint(covariant _RingsPainter old) => old.count != count;
}

class _Radio extends StatelessWidget {
  const _Radio({required this.on, this.color});
  final bool on;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? PixiColors.ink;
    return AnimatedContainer(
        duration: const Duration(milliseconds: 170),
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: on ? color : Colors.transparent,
          border: Border.all(color: on ? color : PixiColors.faint, width: 1.8),
        ),
        alignment: Alignment.center,
        child: on ? PixiIcon('check', size: 14, stroke: 3, color: color == PixiColors.ink ? PixiColors.onInk : Colors.white) : null,
      );
  }
}

// -----------------------------------------------------------------------------
// 4. Pick the first habits

class _Pick extends StatelessWidget {
  const _Pick({required this.selected, required this.suggested, required this.onToggle});
  final Set<String> selected;
  final List<String> suggested;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
      children: [
        Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: _Head(s.t('ob_pick_title'), s.t('ob_pick_sub'))),
        const SizedBox(height: 4),
        if (suggested.isNotEmpty) ...[
          CapsLabel(s.t('ob_pick_suggested')),
          for (final t in suggested.map(templateByKey).nonNulls)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _PickRow(template: t, selected: selected.contains(t.key), onTap: () => onToggle(t.key)),
            ),
        ],
        for (final group in kTemplateGroups) ...[
          CapsLabel(s.t('tpl_group_$group')),
          for (final t in kHabitTemplates.where((t) => t.group == group && !suggested.contains(t.key)))
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _PickRow(template: t, selected: selected.contains(t.key), onTap: () => onToggle(t.key)),
            ),
        ],
      ],
    );
  }
}

class _PickRow extends StatelessWidget {
  const _PickRow({required this.template, required this.selected, required this.onTap});
  final HabitTemplate template;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context), c = PixiColors.habit[template.colorIndex];
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 170),
        height: 62,
        padding: const EdgeInsets.fromLTRB(11, 0, 14, 0),
        decoration: BoxDecoration(
          color: selected ? c.tint(.09) : PixiColors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? c : Colors.transparent, width: 1.8),
          boxShadow: selected ? null : kCardShadow,
        ),
        child: Row(children: [
          IconTile(template.icon, color: c, ground: selected ? PixiColors.card : c.tint(.15), size: 40, radius: 13, iconSize: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(s.t(template.nameKey), maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.title(size: 16)),
              Text(s.t(template.noteKey), maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.label()),
            ]),
          ),
          const SizedBox(width: 8),
          _Radio(on: selected, color: c),
        ]),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// 5. Tick it

class _TickStage extends StatefulWidget {
  const _TickStage({required this.habits, required this.today, required this.done, required this.everDone, required this.onToggle});
  final List<Habit> habits;
  final DateTime today;
  final bool done, everDone;
  final VoidCallback onToggle;

  @override
  State<_TickStage> createState() => _TickStageState();
}

class _TickStageState extends State<_TickStage> with TickerProviderStateMixin {
  late final AnimationController _pop = AnimationController(vsync: this, duration: const Duration(milliseconds: 1150));
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1700));

  @override
  void initState() {
    super.initState();
    if (!widget.everDone) _pulse.repeat();
    if (widget.done) _pop.value = 1;
  }

  @override
  void didUpdateWidget(covariant _TickStage old) {
    super.didUpdateWidget(old);
    if (widget.done && !old.done) {
      _pulse.stop();
      _pop.forward(from: 0);
      // the cell lands a moment after the tap
      Future<void>.delayed(const Duration(milliseconds: 170), HapticFeedback.lightImpact);
    }
  }

  @override
  void dispose() {
    _pop.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    if (widget.habits.isEmpty) return const SizedBox.shrink();
    final h = widget.habits.first, c = PixiColors.hue(h.color), year = widget.today.year;
    final doneSet = widget.done ? {Dates.key(widget.today)} : <String>{};
    final geo = MosaicGeo.of(year, 46, 98, 1.7), doy = Dates.dayOfYear(widget.today);
    final others = widget.habits.skip(1).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      children: [
        // the card must not jump when the text changes
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 132),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 520),
              switchInCurve: const Interval(.5, 1, curve: Curves.easeOut),
              switchOutCurve: const Interval(.5, 1, curve: Curves.easeIn),
              layoutBuilder: (current, previous) => Stack(alignment: Alignment.topCenter, children: [...previous, if (current != null) current]),
              child: _Head(
                key: ValueKey(widget.everDone),
                s.t(widget.everDone ? 'ob_tick_done_title' : 'ob_tick_title'),
                s.t(widget.everDone ? 'ob_tick_done_sub' : 'ob_tick_sub'),
                center: true,
              ),
            ),
          ),
        ),
        const SizedBox(height: 30),
        AnimatedBuilder(
          animation: Listenable.merge([_pop, _pulse]),
          builder: (context, card) => Stack(clipBehavior: Clip.none, children: [
            Transform.scale(scale: 1 + .028 * sin(pi * (_pop.value * 2.4).clamp(0.0, 1.0)), child: card),
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _TickFx(
                    pop: widget.done ? _pop.value : null,
                    pulse: widget.everDone ? null : _pulse.value,
                    color: c,
                    label: s.t('ob_tick_today'),
                    cell: doy < geo.cells.length ? geo.cells[doy] : const [],
                    centre: doy < geo.centres.length ? geo.centres[doy] : Offset.zero,
                  ),
                ),
              ),
            ),
          ]),
          child: HabitCard(
            habit: h,
            states: yearStates(h, doneSet, year, today: widget.today),
            year: year,
            stats: habitStats(h, doneSet, today: widget.today),
            done: widget.done,
            // the whole card works too, for anyone who misses the button
            onTap: () {
              widget.done ? HapticFeedback.selectionClick() : HapticFeedback.mediumImpact();
              widget.onToggle();
            },
            onToggle: widget.onToggle,
          ),
        ),
        if (others.isNotEmpty) ...[
          const SizedBox(height: 26),
          Center(child: Text(s.t('ob_tick_others').toUpperCase(), style: PixiText.caps())),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final o in others)
                Container(
                  padding: const EdgeInsets.fromLTRB(8, 7, 13, 7),
                  decoration: BoxDecoration(color: PixiColors.card, borderRadius: BorderRadius.circular(16), boxShadow: kCardShadow),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    IconTile(o.icon, color: PixiColors.hue(o.color), ground: PixiColors.hue(o.color).tint(.15), size: 26, radius: 9, iconSize: 14),
                    const SizedBox(width: 8),
                    Text(o.name, style: PixiText.w(13.5, 700, color: PixiColors.inkSoft)),
                  ]),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// What happens around the habit card: a soft ring that invites the first
/// tap, and when it lands, today's cell jumps out of the circle, a few
/// shards fly, a ring runs outwards and a small flag names the cell.
/// Everything starts at the real position of the cell and of the button (the
/// circle sits 6 px from the card's right edge and is 100 px wide, see
/// [HabitCard]).
class _TickFx extends CustomPainter {
  _TickFx({required this.pop, required this.pulse, required this.color, required this.cell, required this.centre, required this.label});

  /// 0..1 from the tap on (1 = settled), null while the day is open.
  final double? pop;

  /// 0..1 looping before the first tap, null afterwards.
  final double? pulse;
  final Color color;

  /// Today's cell in the units of [MosaicGeo] (radius 100).
  final List<Offset> cell;
  final Offset centre;

  /// "Today"
  final String label;

  @override
  void paint(Canvas canvas, Size size) {
    final mid = Offset(size.width - 56, size.height / 2);
    final p = pulse;
    if (p != null) {
      final e = Curves.easeOut.transform(p);
      canvas.drawCircle(
          mid,
          23 + 13 * e,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2
            ..color = color.withValues(alpha: .5 * (1 - e)));
    }
    final t = pop;
    if (t == null || cell.length < 3) return;
    final at = mid + centre * .5;

    if (t < 1) {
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
    }

    // the flag: above the cell in the upper half of the circle, below it otherwise
    final show = Curves.easeOutBack.transform(((t - .5) / .3).clamp(0.0, 1.0));
    if (show > 0) {
      final tp = TextPainter(text: TextSpan(text: label, style: PixiText.w(11.5, 700, color: Colors.white)), textDirection: TextDirection.ltr)..layout();
      final w = tp.width + 18, up = centre.dy <= 0, dir = up ? -1.0 : 1.0;
      final cx = at.dx.clamp(w / 2 + 4, size.width - w / 2 - 4), cy = at.dy + dir * 31;
      canvas.save();
      canvas.translate(at.dx, at.dy);
      canvas.scale(show.clamp(0.0, 1.2));
      canvas.translate(-at.dx, -at.dy);
      final ink = Paint()..color = PixiColors.ink.withValues(alpha: show.clamp(0.0, 1.0));
      canvas.drawPath(
          Path()..addPolygon([Offset(at.dx, at.dy + dir * 8), Offset(at.dx - 5.5, cy - dir * 9), Offset(at.dx + 5.5, cy - dir * 9)], true),
          ink);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx, cy), width: w, height: 22), const Radius.circular(11)), ink);
      tp.paint(canvas, Offset(cx - tp.width / 2, cy - tp.height / 2));
      canvas.restore();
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
  bool shouldRepaint(covariant _TickFx old) => old.pop != pop || old.pulse != pulse || old.color != color || old.label != label || !listEquals(old.cell, cell);
}

// -----------------------------------------------------------------------------
// 6. Where it leads: the home screen after a year (takes the place of a video)

class _Preview extends StatefulWidget {
  const _Preview({required this.today});
  final DateTime today;

  @override
  State<_Preview> createState() => _PreviewState();
}

class _PreviewState extends State<_Preview> with SingleTickerProviderStateMixin {
  late final AnimationController _in = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..forward();

  @override
  void dispose() {
    _in.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context), demo = _demoYear(widget.today, s.isDe);
    final habits = [for (final i in const [0, 1, 3]) demo.data.habits[i]];
    final cards = Column(mainAxisSize: MainAxisSize.min, children: [
      for (var i = 0; i < habits.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: AnimatedBuilder(
            animation: _in,
            builder: (context, child) {
              final v = Curves.easeOutCubic.transform(((_in.value - i * .2) / .6).clamp(0.0, 1.0));
              return Opacity(opacity: v, child: Transform.translate(offset: Offset(0, 22 * (1 - v)), child: child));
            },
            child: HabitCard(
              habit: habits[i],
              states: yearStates(habits[i], demo.data.doneOf(habits[i].id), demo.year, today: demo.end),
              year: demo.year,
              stats: habitStats(habits[i], demo.data.doneOf(habits[i].id), today: demo.end),
              done: demo.data.isDone(habits[i].id, demo.end),
            ),
          ),
        ),
    ]);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(padding: const EdgeInsets.fromLTRB(24, 10, 24, 0), child: _Head(s.t('ob_preview_title'), s.t('ob_preview_sub'))),
      Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
        child: Text(s.t('ob_preview_eyebrow').toUpperCase(), style: PixiText.caps()),
      ),
      Expanded(
        child: LayoutBuilder(builder: (context, c) {
          final clipped = ClipRect(
            child: OverflowBox(
              alignment: Alignment.topCenter,
              maxHeight: double.infinity,
              child: IgnorePointer(child: Padding(padding: const EdgeInsets.fromLTRB(16, 2, 16, 0), child: cards)),
            ),
          );
          // three cards are 3 x 124 + 2 x 10 high; on small phones the list fades out
          if (c.maxHeight >= 396) return clipped;
          return ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (r) => const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.white, Colors.white, Colors.transparent],
              stops: [0, .72, 1],
            ).createShader(r),
            child: clipped,
          );
        }),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(30, 10, 30, 4),
        child: Text(s.t('ob_preview_promise'), textAlign: TextAlign.center, style: PixiText.label(size: 13.5)),
      ),
    ]);
  }
}

// -----------------------------------------------------------------------------
// 7. The widgets on the home screen (the film itself is in widget_demo.dart)

class _Widgets extends StatelessWidget {
  const _Widgets({required this.chosen, required this.today, this.plan});
  final List<HabitTemplate> chosen;

  /// The habits of a plan, shown instead of the chosen templates.
  final List<Habit>? plan;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context), small = MediaQuery.sizeOf(context).height < 700;
    // the habits picked before, filled up to three if there are fewer
    // (a plan brings its own habits, the gentle all-round ones fill it up the same way)
    final own = plan?.take(4).toList();
    final templates = own == null ? widgetDemoTemplates(chosen) : widgetDemoTemplates(const []).take((3 - own.length).clamp(0, 3));
    final habits = [...?own, for (final t in templates) habitFromTemplate(t, id: 'ob-${t.key}', s: s, today: today)];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(padding: const EdgeInsets.fromLTRB(24, 10, 24, 0), child: _Head(s.t('ob_widgets_title'), s.t('ob_widgets_sub'))),
      Expanded(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, small ? 12 : 20, 16, small ? 2 : 10),
          child: WidgetDemo(habits: habits, today: today),
        ),
      ),
    ]);
  }
}

// -----------------------------------------------------------------------------
// 8. Reminder

class _Reminder extends StatelessWidget {
  const _Reminder({required this.habit, required this.accent, required this.hour, required this.minute, required this.onChanged});
  final Habit? habit;
  final Color accent;
  final int hour, minute;
  final void Function(int hour, int minute) onChanged;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context), h = habit;
    final tight = MediaQuery.sizeOf(context).height < 700;
    return ListView(
      padding: EdgeInsets.fromLTRB(24, 10, 24, tight ? 4 : 12),
      children: [
        _Head(s.t('ob_rem_title'), s.t('ob_rem_sub')),
        SizedBox(height: tight ? 14 : 22),
        if (h != null)
          // what the reminder will look like: the habit's name, its note
          PCard(
            radius: 22,
            padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
            child: Row(children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: PixiColors.hue(h.color).tint(.15), borderRadius: BorderRadius.circular(11)),
                alignment: Alignment.center,
                child: PixiIcon(h.icon, size: 20, color: PixiColors.hue(h.color)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text(h.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.title(size: 15.5))),
                    const SizedBox(width: 8),
                    Text(s.time(hour, minute), style: PixiText.label(size: 12.5)),
                  ]),
                  const SizedBox(height: 1),
                  Text(h.note, maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.label(size: 13.5, color: PixiColors.inkSoft)),
                ]),
              ),
            ]),
          ),
        SizedBox(height: tight ? 8 : 12),
        PCard(
          radius: 24,
          padding: EdgeInsets.symmetric(vertical: tight ? 0 : 4),
          child: _TimeWheel(hour: hour, minute: minute, accent: accent, onChanged: onChanged),
        ),
        SizedBox(height: tight ? 8 : 12),
        Text(s.t('ob_rem_note'), textAlign: TextAlign.center, style: PixiText.label(size: 13)),
      ],
    );
  }
}

/// Two wheels, hours and minutes in steps of five.
class _TimeWheel extends StatefulWidget {
  const _TimeWheel({required this.hour, required this.minute, required this.accent, required this.onChanged});
  final int hour, minute;
  final Color accent;
  final void Function(int hour, int minute) onChanged;

  @override
  State<_TimeWheel> createState() => _TimeWheelState();
}

class _TimeWheelState extends State<_TimeWheel> {
  late final FixedExtentScrollController _h = FixedExtentScrollController(initialItem: widget.hour);
  late final FixedExtentScrollController _m = FixedExtentScrollController(initialItem: widget.minute ~/ 5);

  @override
  void dispose() {
    _h.dispose();
    _m.dispose();
    super.dispose();
  }

  Widget _wheel(FixedExtentScrollController c, int count, int step, int current, ValueChanged<int> onChanged) => SizedBox(
        width: 76,
        child: ListWheelScrollView.useDelegate(
          controller: c,
          itemExtent: 42,
          diameterRatio: 1.7,
          perspective: .004,
          physics: const FixedExtentScrollPhysics(),
          overAndUnderCenterOpacity: .3,
          onSelectedItemChanged: (i) {
            HapticFeedback.selectionClick();
            onChanged((i % count) * step);
          },
          childDelegate: ListWheelChildLoopingListDelegate(children: [
            for (var i = 0; i < count; i++)
              Center(child: Text((i * step).toString().padLeft(2, '0'), style: PixiText.heavy(28, color: i * step == current ? PixiColors.ink : PixiColors.inkSoft))),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 132,
      child: Stack(alignment: Alignment.center, children: [
        Container(
          height: 46,
          margin: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(color: widget.accent.tint(.12), borderRadius: BorderRadius.circular(15)),
        ),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          _wheel(_h, 24, 1, widget.hour, (v) => widget.onChanged(v, widget.minute)),
          Padding(padding: const EdgeInsets.only(bottom: 3), child: Text(':', style: PixiText.heavy(26))),
          _wheel(_m, 12, 5, widget.minute, (v) => widget.onChanged(widget.hour, v)),
        ]),
      ]),
    );
  }
}

// -----------------------------------------------------------------------------
// 9. A rating, if you like

class _Review extends StatelessWidget {
  const _Review();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(26, 10, 26, 12),
        child: Transform.rotate(
          angle: -.022,
          child: PCard(
            radius: 26,
            padding: const EdgeInsets.fromLTRB(24, 26, 24, 26),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Row(mainAxisSize: MainAxisSize.min, children: [
                for (var i = 0; i < 5; i++)
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: Duration(milliseconds: 420 + i * 110),
                    curve: Interval(i * 110 / (420 + i * 110), 1, curve: Curves.easeOutBack),
                    builder: (context, v, child) => Transform.scale(scale: v, child: child),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: CustomPaint(size: const Size.square(30), painter: _StarPainter(PixiColors.habit[0])),
                    ),
                  ),
              ]),
              const SizedBox(height: 20),
              Text(s.t('ob_review_title'), textAlign: TextAlign.center, style: PixiText.serif(26)),
              const SizedBox(height: 10),
              Text(s.t('ob_review_sub'), textAlign: TextAlign.center, style: PixiText.w(15, 500, color: PixiColors.inkSoft, height: 1.4)),
            ]),
          ),
        ),
      ),
    );
  }
}

class _StarPainter extends CustomPainter {
  _StarPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero), ro = size.width * .44, ri = ro * .46;
    final path = Path()
      ..addPolygon([
        for (var i = 0; i < 10; i++) c + Offset(cos(-pi / 2 + i * pi / 5), sin(-pi / 2 + i * pi / 5)) * (i.isEven ? ro : ri),
      ], true);
    final paint = Paint()..color = color;
    canvas.drawPath(path, paint);
    // a stroke in the same colour rounds the points
    canvas.drawPath(
        path,
        paint
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = size.width * .12);
  }

  @override
  bool shouldRepaint(covariant _StarPainter old) => old.color != color;
}

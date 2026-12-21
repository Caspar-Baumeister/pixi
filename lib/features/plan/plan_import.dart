import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dates.dart';
import '../../core/icons.dart';
import '../../core/plan_link.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/providers.dart';
import '../../models/habit.dart';
import '../../services/analytics.dart';
import '../../services/notification_service.dart';
import '../../widgets/ui.dart';
import '../premium/paywall_screen.dart';

/// Reads a plan out of [text] with the icons and colours this app has.
PlanResult readPlan(String text) => parsePlan(text, hasIcon: kIconPaths.containsKey, colors: PixiColors.habit.length);

/// The habits of a plan as habits of this phone, beginning [today].
/// [id] makes the id of the habit at a position.
List<Habit> planHabits(Plan plan, {required String Function(int index) id, required DateTime today}) => [
      for (var i = 0; i < plan.habits.length; i++) _habit(plan.habits[i], id(i), today),
    ];

Habit _habit(PlanHabit p, String id, DateTime today) {
  final h = Habit(
    id: id,
    name: p.name,
    note: p.note,
    icon: p.icon,
    color: PixiColors.habit[p.color].toARGB32(),
    period: p.period,
    days: p.days,
    times: p.times,
    createdOn: Dates.key(today),
    quit: p.quit,
  );
  return p.hasReminder ? h.copyWith(reminders: [Reminder(hour: p.remHour!, minute: p.remMinute!, days: h.reminderDays)]) : h;
}

String _fold(String name) => name.trim().toLowerCase();

/// What becomes of the habits of a plan on this phone.
class PlanCheck {
  const PlanCheck({required this.add, required this.twins, required this.over});

  /// These are taken over.
  final List<Habit> add;

  /// Skipped: a habit of that name is already there (or twice in the plan).
  final List<Habit> twins;

  /// Beyond the free limit: they need Pixi Pro.
  final List<Habit> over;

  int get skipped => twins.length + over.length;

  /// 0 taken over, 1 already there, 2 needs Pixi Pro.
  int stateOf(Habit h) => twins.contains(h) ? 1 : (over.contains(h) ? 2 : 0);
}

/// Sorts [habits] into what fits: no doubles by name, and without Pixi Pro
/// only as many as the free version has room for.
PlanCheck checkPlan(List<Habit> habits, AppData data) {
  final names = {for (final h in data.active) _fold(h.name)};
  final room = data.settings.premium ? habits.length : (kFreeHabitLimit - data.active.length).clamp(0, habits.length);
  final add = <Habit>[], twins = <Habit>[], over = <Habit>[];
  for (final h in habits) {
    if (!names.add(_fold(h.name))) {
      twins.add(h);
    } else if (add.length < room) {
      add.add(h);
    } else {
      over.add(h);
    }
  }
  return PlanCheck(add: add, twins: twins, over: over);
}

/// Takes a plan of the resolution calculator over: reads it, shows what is
/// in it and, after a yes, creates the habits the way the habit editor does
/// (so widgets and reminders follow).
class PlanImport {
  PlanImport._();

  static bool _busy = false;

  /// Tests only: forget a sheet a test left open.
  @visibleForTesting
  static void reset() => _busy = false;

  /// Reads [text] and tells the user when it holds a link that cannot be
  /// read. Returns the plan, or null. [quiet]: say nothing when there is no
  /// plan link at all.
  static Plan? read(BuildContext context, String text, {required String source, bool quiet = true}) {
    final res = readPlan(text);
    final plan = res.plan;
    if (plan != null) return plan;
    Analytics.instance.track('plan_import_failed', {'reason': res.error!.name, 'source': source});
    if (res.error == PlanError.none) {
      if (!quiet) showPixiSnack(context, S.of(context).t('plan_none'));
    } else {
      showPixiSnack(context, S.of(context).t('plan_broken'));
    }
    return null;
  }

  /// The whole way for someone who already uses Pixi: sheet, habits, and the
  /// paywall when the free version has no room for all of them.
  static Future<void> run(BuildContext context, WidgetRef ref, String text, {required String source}) async {
    if (_busy) return;
    final plan = read(context, text, source: source, quiet: source == 'link');
    if (plan == null) return;
    _busy = true;
    try {
      await _run(context, ref, plan, source);
    } finally {
      _busy = false;
    }
  }

  static Future<void> _run(BuildContext context, WidgetRef ref, Plan plan, String source) async {
    final notifier = ref.read(appProvider.notifier), stamp = notifier.newId();
    final habits = planHabits(plan, id: (i) => '$stamp$i', today: ref.read(clockProvider)());
    final check = checkPlan(habits, ref.read(appProvider));
    Analytics.instance.track('plan_import_shown', {'count': habits.length, 'source': source});
    final yes = await PlanSheet.show(context, plan: plan, habits: habits, check: check);
    if (!yes || !context.mounted) return;

    // the first reminder is the moment to ask for notifications
    var reminders = true;
    if ([...check.add, ...check.over].any((h) => h.reminders.isNotEmpty)) {
      try {
        reminders = await NotificationService.instance.requestPermission();
      } catch (e) {
        debugPrint('Notification permission failed: $e');
        reminders = false;
      }
    }
    Habit ready(Habit h) => reminders ? h : h.copyWith(reminders: const []);

    for (final h in check.add) {
      notifier.addHabit(ready(h));
    }
    var added = check.add.length;
    if (added > 0) HapticFeedback.mediumImpact();
    Analytics.instance.track('plan_imported', {'count': added, 'skipped': check.skipped, 'source': source});
    if (!context.mounted) return;

    if (check.over.isNotEmpty) {
      await Navigator.of(context).push(MaterialPageRoute<void>(fullscreenDialog: true, builder: (_) => const PaywallScreen(source: 'plan_import')));
      if (ref.read(isPremiumProvider)) {
        for (final h in check.over) {
          notifier.addHabit(ready(h));
        }
        added += check.over.length;
      }
      if (!context.mounted) return;
    }
    final s = S.of(context);
    if (added == 0) return;
    // one message: what was added, and what did not work out
    final more = !reminders ? s.t('notif_denied') : (check.over.isNotEmpty && !ref.read(isPremiumProvider) ? s.t('limit_snack') : null);
    showPixiSnack(context, more == null ? s.n('plan_added', added) : '${s.n('plan_added', added)}. $more');
  }
}

/// "Your plan for 2027": the habits of a plan, each with icon, note and
/// rhythm, and one button that takes them over.
class PlanSheet extends StatelessWidget {
  const PlanSheet({super.key, required this.plan, required this.habits, required this.check});

  final Plan plan;
  final List<Habit> habits;
  final PlanCheck check;

  /// True when the user said yes: take over what fits, or, when nothing
  /// fits without Pixi Pro, look at Pixi Pro.
  static Future<bool> show(BuildContext context, {required Plan plan, required List<Habit> habits, required PlanCheck check}) async {
    final yes = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      barrierColor: PixiColors.barrier,
      builder: (_) => PlanSheet(plan: plan, habits: habits, check: check),
    );
    return yes ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context), year = plan.year, add = check.add.length, over = check.over.length;
    final String? info = over > 0 ? s.n('plan_over', over) : (add == 0 ? s.t('plan_all_twins') : null);
    final label = add > 0 ? s.n('plan_add', add) : (over > 0 ? s.t('plan_see_pro') : s.t('plan_ok'));
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 8 + MediaQuery.of(context).padding.bottom),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SheetGrab(),
        const SizedBox(height: 6),
        Text(year == null ? s.t('plan_title_plain') : s.t('plan_title', {'year': '$year'}), textAlign: TextAlign.center, style: PixiText.serif(25)),
        const SizedBox(height: 7),
        Text(s.t('plan_sub'), textAlign: TextAlign.center, style: PixiText.w(14.5, 500, color: PixiColors.inkSoft, height: 1.35)),
        const SizedBox(height: 16),
        Flexible(
          child: ListView.separated(
            shrinkWrap: true,
            clipBehavior: Clip.none,
            padding: const EdgeInsets.only(bottom: 4),
            itemCount: habits.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) => _PlanRow(habits[i], state: check.stateOf(habits[i])),
          ),
        ),
        if (info != null) ...[
          const SizedBox(height: 12),
          Text(info, textAlign: TextAlign.center, style: PixiText.label(size: 13.5, color: PixiColors.inkSoft)),
        ],
        const SizedBox(height: 16),
        PrimaryBtn(label: label, color: PixiColors.ink, onTap: () => Navigator.of(context).pop(add > 0 || over > 0)),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => Navigator.of(context).pop(false),
          child: Container(
            height: 46,
            alignment: Alignment.center,
            child: Text(s.t('cancel'), style: PixiText.w(15.5, 700, color: PixiColors.inkSoft)),
          ),
        ),
      ]),
    );
  }
}

class _PlanRow extends StatelessWidget {
  const _PlanRow(this.habit, {required this.state});
  final Habit habit;

  /// 0 taken over, 1 already there, 2 needs Pixi Pro.
  final int state;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context), h = habit, c = PixiColors.hue(h.color);
    final rem = h.reminders.firstOrNull;
    return Opacity(
      opacity: state == 0 ? 1 : .55,
      child: PCard(
        radius: 20,
        padding: const EdgeInsets.fromLTRB(12, 11, 14, 11),
        child: Row(children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(color: c.tint(.15), borderRadius: BorderRadius.circular(12)),
            alignment: Alignment.center,
            child: PixiIcon(h.icon, size: 21, color: c),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(h.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.title(size: 15.5)),
              if (h.note.isNotEmpty) ...[
                const SizedBox(height: 1),
                Text(h.note, maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.label(size: 13.5, color: PixiColors.inkSoft)),
              ],
              const SizedBox(height: 3),
              Row(children: [
                Flexible(child: Text(h.quit ? s.t('plan_quit') : s.rhythm(h), maxLines: 1, overflow: TextOverflow.ellipsis, style: PixiText.label(size: 12.5))),
                if (rem != null) ...[
                  const SizedBox(width: 10),
                  PixiIcon('bell', size: 13, stroke: 2, color: PixiColors.muted),
                  const SizedBox(width: 3),
                  Text(s.time(rem.hour, rem.minute), style: PixiText.label(size: 12.5)),
                ],
              ]),
            ]),
          ),
          if (state != 0) ...[
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(color: PixiColors.soft, borderRadius: BorderRadius.circular(10)),
              child: Text(s.t(state == 1 ? 'plan_tag_twin' : 'plan_tag_pro'), style: PixiText.w(12, 700, color: PixiColors.inkSoft)),
            ),
          ],
        ]),
      ),
    );
  }
}

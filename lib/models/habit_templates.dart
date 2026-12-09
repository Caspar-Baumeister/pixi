import '../core/dates.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import 'habit.dart';

/// A suggested habit for the first-run flow (and, later, the "new habit"
/// sheet). Name and note live in the string tables as `tpl_<key>` and
/// `tpl_<key>_note`.
class HabitTemplate {
  const HabitTemplate({
    required this.key,
    required this.icon,
    required this.colorIndex,
    required this.group,
    this.period = GoalPeriod.day,
    this.days = const [1, 2, 3, 4, 5, 6, 7],
    this.times = 3,
    this.goals = const [],
  });

  final String key;

  /// From [kHabitIcons].
  final String icon;

  /// Index into [PixiColors.habit].
  final int colorIndex;

  /// 'morning', 'body', 'mind' or 'evening' (label: `tpl_group_<group>`).
  final String group;
  final GoalPeriod period;
  final List<int> days;
  final int times;

  /// Answers of the onboarding question "what would you like more of" this
  /// habit fits to (see [kHabitGoals]).
  final List<String> goals;

  String get nameKey => 'tpl_$key';
  String get noteKey => 'tpl_${key}_note';
  int get color => colorToInt(PixiColors.habit[colorIndex]);
}

/// Groups in display order.
const List<String> kTemplateGroups = ['morning', 'body', 'mind', 'evening'];

/// What someone may want more of: key, icon, index into [PixiColors.habit].
/// Labels: `ob_goal_<key>`.
const List<(String, String, int)> kHabitGoals = [
  ('move', 'run', 1),
  ('calm', 'lotus', 3),
  ('sleep', 'moon', 5),
  ('read', 'book', 4),
  ('offline', 'phone', 10),
  ('eat', 'apple', 6),
  ('order', 'broom', 8),
  ('create', 'brush', 2),
];

const List<HabitTemplate> kHabitTemplates = [
  // morning
  HabitTemplate(key: 'walk', icon: 'sun', colorIndex: 0, group: 'morning', goals: ['move', 'calm']),
  HabitTemplate(key: 'water', icon: 'drop', colorIndex: 10, group: 'morning', goals: ['eat']),
  HabitTemplate(key: 'bed', icon: 'bed', colorIndex: 8, group: 'morning', goals: ['order']),
  // body
  HabitTemplate(key: 'workout', icon: 'dumbbell', colorIndex: 1, group: 'body', days: [1, 3, 5], goals: ['move']),
  HabitTemplate(key: 'run', icon: 'run', colorIndex: 7, group: 'body', period: GoalPeriod.week, times: 3, goals: ['move']),
  HabitTemplate(key: 'yoga', icon: 'lotus', colorIndex: 3, group: 'body', period: GoalPeriod.week, times: 2, goals: ['move', 'calm']),
  HabitTemplate(key: 'fruit', icon: 'apple', colorIndex: 11, group: 'body', goals: ['eat']),
  // mind
  HabitTemplate(key: 'read', icon: 'book', colorIndex: 4, group: 'mind', goals: ['read', 'sleep', 'offline']),
  HabitTemplate(key: 'meditate', icon: 'leaf', colorIndex: 6, group: 'mind', goals: ['calm']),
  HabitTemplate(key: 'journal', icon: 'pen', colorIndex: 2, group: 'mind', goals: ['calm', 'create']),
  HabitTemplate(key: 'learn', icon: 'spark', colorIndex: 5, group: 'mind', days: [1, 2, 3, 4, 5], goals: ['read']),
  HabitTemplate(key: 'create', icon: 'brush', colorIndex: 9, group: 'mind', period: GoalPeriod.week, times: 2, goals: ['create']),
  // evening
  HabitTemplate(key: 'gratitude', icon: 'heart', colorIndex: 1, group: 'evening', goals: ['calm']),
  HabitTemplate(key: 'phone', icon: 'phone', colorIndex: 5, group: 'evening', goals: ['offline', 'sleep']),
  HabitTemplate(key: 'tidy', icon: 'broom', colorIndex: 11, group: 'evening', goals: ['order']),
  HabitTemplate(key: 'sleep', icon: 'moon', colorIndex: 3, group: 'evening', goals: ['sleep']),
];

HabitTemplate? templateByKey(String key) {
  for (final t in kHabitTemplates) {
    if (t.key == key) return t;
  }
  return null;
}

/// What to suggest first for each goal, best match first.
const Map<String, List<String>> _goalOrder = {
  'move': ['walk', 'workout', 'yoga', 'run'],
  'calm': ['meditate', 'journal', 'gratitude', 'yoga'],
  'sleep': ['sleep', 'phone', 'read'],
  'read': ['read', 'learn'],
  'offline': ['phone', 'read', 'walk'],
  'eat': ['water', 'fruit'],
  'order': ['tidy', 'bed'],
  'create': ['create', 'journal'],
};

/// Up to [count] template keys that fit the chosen [goals]: one per goal
/// first, then the second-best of each, so every goal is represented.
List<String> suggestTemplates(Iterable<String> goals, int count) {
  final wanted = [for (final g in kHabitGoals) if (goals.contains(g.$1)) g.$1];
  final out = <String>[];
  for (var round = 0; round < 4 && out.length < count; round++) {
    for (final g in wanted) {
      final list = _goalOrder[g] ?? const <String>[];
      if (round < list.length && !out.contains(list[round]) && out.length < count) out.add(list[round]);
    }
  }
  // nothing chosen, or not enough: a gentle all-round start
  for (final k in const ['walk', 'read', 'water', 'sleep']) {
    if (out.length >= count) break;
    if (!out.contains(k)) out.add(k);
  }
  return out;
}

/// The habit a template stands for, in the language of [s], starting [today].
Habit habitFromTemplate(HabitTemplate t, {required String id, required S s, DateTime? today}) => Habit(
      id: id,
      name: s.t(t.nameKey),
      note: s.t(t.noteKey),
      icon: t.icon,
      color: t.color,
      period: t.period,
      days: t.days,
      times: t.times,
      createdOn: Dates.key(today ?? Dates.today()),
    );

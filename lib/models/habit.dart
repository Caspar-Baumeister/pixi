import '../core/dates.dart';

/// How often a habit should happen.
/// day: on the chosen weekdays. week / month: [Habit.times] times per week / month.
enum GoalPeriod { day, week, month }

class Habit {
  const Habit({
    required this.id,
    required this.name,
    this.note = '',
    this.icon = 'sun',
    required this.color,
    this.period = GoalPeriod.day,
    this.days = const [1, 2, 3, 4, 5, 6, 7],
    this.times = 3,
    this.reminder = false,
    this.remHour = 8,
    this.remMinute = 0,
    this.category = '',
    required this.createdOn,
    this.archived = false,
  });

  final String id;
  final String name;

  /// Short description under the name ("20 minutes before work").
  final String note;

  /// Key into the icon set (core/icons.dart).
  final String icon;

  /// ARGB.
  final int color;
  final GoalPeriod period;

  /// Weekdays for [GoalPeriod.day], Monday = 1.
  final List<int> days;

  /// Times per week / month for the other two periods.
  final int times;
  final bool reminder;
  final int remHour;
  final int remMinute;
  final String category;

  /// yyyy-MM-dd. Days before it are not counted as missed.
  final String createdOn;
  final bool archived;

  bool get everyDay => period == GoalPeriod.day && days.length == 7;

  /// True when [d] is a day this habit is planned for. Week and month goals
  /// have no fixed days.
  bool scheduledOn(DateTime d) => period != GoalPeriod.day || days.contains(d.weekday);

  Habit copyWith({
    String? name,
    String? note,
    String? icon,
    int? color,
    GoalPeriod? period,
    List<int>? days,
    int? times,
    bool? reminder,
    int? remHour,
    int? remMinute,
    String? category,
    String? createdOn,
    bool? archived,
  }) =>
      Habit(
        id: id,
        name: name ?? this.name,
        note: note ?? this.note,
        icon: icon ?? this.icon,
        color: color ?? this.color,
        period: period ?? this.period,
        days: days ?? this.days,
        times: times ?? this.times,
        reminder: reminder ?? this.reminder,
        remHour: remHour ?? this.remHour,
        remMinute: remMinute ?? this.remMinute,
        category: category ?? this.category,
        createdOn: createdOn ?? this.createdOn,
        archived: archived ?? this.archived,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'note': note,
        'icon': icon,
        'color': color,
        'period': period.name,
        'days': days,
        'times': times,
        'reminder': reminder,
        'remHour': remHour,
        'remMinute': remMinute,
        'category': category,
        'createdOn': createdOn,
        'archived': archived,
      };

  factory Habit.fromJson(Map<String, dynamic> j) => Habit(
        id: j['id'] as String,
        name: (j['name'] as String?) ?? '',
        note: (j['note'] as String?) ?? '',
        icon: (j['icon'] as String?) ?? 'sun',
        color: (j['color'] as num?)?.toInt() ?? 0xFFE9A13B,
        period: GoalPeriod.values.firstWhere((p) => p.name == j['period'], orElse: () => GoalPeriod.day),
        days: ((j['days'] as List?) ?? const [1, 2, 3, 4, 5, 6, 7]).map((e) => (e as num).toInt()).toList(),
        times: (j['times'] as num?)?.toInt() ?? 3,
        reminder: (j['reminder'] as bool?) ?? false,
        remHour: (j['remHour'] as num?)?.toInt() ?? 8,
        remMinute: (j['remMinute'] as num?)?.toInt() ?? 0,
        category: (j['category'] as String?) ?? '',
        createdOn: (j['createdOn'] as String?) ?? Dates.key(Dates.today()),
        archived: (j['archived'] as bool?) ?? false,
      );
}

class Settings {
  const Settings({
    this.onboardingDone = false,
    this.premium = false,
    this.weekStart = 1,
    this.accent = 0,
    this.checks = 0,
    this.feedbackShown = false,
    this.shareNumbers = true,
  });

  final bool onboardingDone;

  /// Cached entitlement, so paying users never wait for the store.
  final bool premium;

  /// First day of the week in calendars: 1 Monday, 7 Sunday.
  final int weekStart;

  /// Index into [PixiColors.accents].
  final int accent;

  /// Number of check marks ever set, for the feedback prompt.
  final int checks;
  final bool feedbackShown;

  /// Share image with or without the numbers.
  final bool shareNumbers;

  Settings copyWith({
    bool? onboardingDone,
    bool? premium,
    int? weekStart,
    int? accent,
    int? checks,
    bool? feedbackShown,
    bool? shareNumbers,
  }) =>
      Settings(
        onboardingDone: onboardingDone ?? this.onboardingDone,
        premium: premium ?? this.premium,
        weekStart: weekStart ?? this.weekStart,
        accent: accent ?? this.accent,
        checks: checks ?? this.checks,
        feedbackShown: feedbackShown ?? this.feedbackShown,
        shareNumbers: shareNumbers ?? this.shareNumbers,
      );

  Map<String, dynamic> toJson() => {
        'onboardingDone': onboardingDone,
        'premium': premium,
        'weekStart': weekStart,
        'accent': accent,
        'checks': checks,
        'feedbackShown': feedbackShown,
        'shareNumbers': shareNumbers,
      };

  factory Settings.fromJson(Map<String, dynamic> j) => Settings(
        onboardingDone: (j['onboardingDone'] as bool?) ?? false,
        premium: (j['premium'] as bool?) ?? false,
        weekStart: (j['weekStart'] as num?)?.toInt() ?? 1,
        accent: (j['accent'] as num?)?.toInt() ?? 0,
        checks: (j['checks'] as num?)?.toInt() ?? 0,
        feedbackShown: (j['feedbackShown'] as bool?) ?? false,
        shareNumbers: (j['shareNumbers'] as bool?) ?? true,
      );
}

/// Whole persisted state.
class AppData {
  const AppData({
    required this.habits,
    required this.done,
    required this.notes,
    required this.settings,
  });

  factory AppData.empty() => const AppData(habits: [], done: {}, notes: {}, settings: Settings());

  /// In display order, archived ones included.
  final List<Habit> habits;

  /// habitId -> days done (yyyy-MM-dd).
  final Map<String, Set<String>> done;

  /// habitId -> (yyyy-MM-dd -> note).
  final Map<String, Map<String, String>> notes;
  final Settings settings;

  List<Habit> get active => habits.where((h) => !h.archived).toList();
  List<Habit> get archived => habits.where((h) => h.archived).toList();

  Set<String> doneOf(String id) => done[id] ?? const {};
  bool isDone(String id, DateTime d) => done[id]?.contains(Dates.key(d)) ?? false;
  String noteOf(String id, DateTime d) => notes[id]?[Dates.key(d)] ?? '';

  /// Categories in use, in order of first appearance.
  List<String> get categories {
    final out = <String>[];
    for (final h in habits) {
      if (h.category.isNotEmpty && !h.archived && !out.contains(h.category)) out.add(h.category);
    }
    return out;
  }

  AppData copyWith({
    List<Habit>? habits,
    Map<String, Set<String>>? done,
    Map<String, Map<String, String>>? notes,
    Settings? settings,
  }) =>
      AppData(
        habits: habits ?? this.habits,
        done: done ?? this.done,
        notes: notes ?? this.notes,
        settings: settings ?? this.settings,
      );

  Map<String, dynamic> toJson() => {
        'version': 2,
        'habits': habits.map((h) => h.toJson()).toList(),
        'done': done.map((k, v) => MapEntry(k, v.toList()..sort())),
        'notes': notes,
        'settings': settings.toJson(),
      };

  factory AppData.fromJson(Map<String, dynamic> j) {
    final done = <String, Set<String>>{};
    ((j['done'] as Map<String, dynamic>?) ?? const {}).forEach((id, v) {
      done[id] = (v as List).map((e) => e as String).toSet();
    });
    final notes = <String, Map<String, String>>{};
    ((j['notes'] as Map<String, dynamic>?) ?? const {}).forEach((id, v) {
      notes[id] = (v as Map<String, dynamic>).map((k, t) => MapEntry(k, t as String));
    });
    return AppData(
      habits: ((j['habits'] as List?) ?? const []).map((e) => Habit.fromJson(e as Map<String, dynamic>)).toList(),
      done: done,
      notes: notes,
      settings: Settings.fromJson((j['settings'] as Map<String, dynamic>?) ?? const {}),
    );
  }
}

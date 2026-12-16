import '../core/dates.dart';

/// How often a habit should happen.
/// day: on the chosen weekdays. week / month: [Habit.times] times per week / month.
enum GoalPeriod { day, week, month }

/// A habit has at most this many reminders.
const int kMaxReminders = 3;

const List<int> _allDays = [1, 2, 3, 4, 5, 6, 7];

/// One reminder of a habit: a time on some weekdays.
class Reminder {
  const Reminder({this.hour = 20, this.minute = 0, this.days = _allDays});

  final int hour;
  final int minute;

  /// Weekdays, Monday = 1.
  final List<int> days;

  bool get everyDay => days.toSet().length == 7;

  Reminder copyWith({int? hour, int? minute, List<int>? days}) => Reminder(hour: hour ?? this.hour, minute: minute ?? this.minute, days: days ?? this.days);

  Map<String, dynamic> toJson() => {'hour': hour, 'minute': minute, 'days': days};

  /// Tolerant: a time out of range is pulled in, no weekdays means every day.
  factory Reminder.fromJson(Map<String, dynamic> j) {
    final raw = j['days'];
    final days = <int>{
      if (raw is List)
        for (final e in raw)
          if (e is num && e >= 1 && e <= 7) e.toInt(),
    }.toList()
      ..sort();
    return Reminder(
      hour: ((j['hour'] as num?)?.toInt() ?? 20).clamp(0, 23),
      minute: ((j['minute'] as num?)?.toInt() ?? 0).clamp(0, 59),
      days: days.isEmpty ? _allDays : days,
    );
  }

  @override
  bool operator ==(Object other) => other is Reminder && other.hour == hour && other.minute == minute && other.days.join() == days.join();

  @override
  int get hashCode => Object.hash(hour, minute, days.join());
}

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
    this.reminders = const [],
    this.category = '',
    required this.createdOn,
    this.archived = false,
    this.quit = false,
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

  /// Up to [kMaxReminders], each a time on some weekdays.
  final List<Reminder> reminders;
  final String category;

  /// yyyy-MM-dd. Days before it are not counted as missed.
  final String createdOn;
  final bool archived;

  /// A habit to quit ("No sugar") instead of one to build. Every day counts
  /// as clean and only the slips are entered (AppData.slips). It is always
  /// an every day habit and has no strength levels.
  final bool quit;

  bool get everyDay => quit || (period == GoalPeriod.day && days.length == 7);

  /// True when [d] is a day this habit is planned for. Week and month goals
  /// have no fixed days.
  bool scheduledOn(DateTime d) => quit || period != GoalPeriod.day || days.contains(d.weekday);

  /// The weekdays a new reminder of this habit starts with: its own days,
  /// or every day for a weekly or monthly goal and for a quit habit.
  List<int> get reminderDays => period == GoalPeriod.day && !quit ? days : _allDays;

  Habit copyWith({
    String? name,
    String? note,
    String? icon,
    int? color,
    GoalPeriod? period,
    List<int>? days,
    int? times,
    List<Reminder>? reminders,
    String? category,
    String? createdOn,
    bool? archived,
    bool? quit,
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
        reminders: reminders ?? this.reminders,
        category: category ?? this.category,
        createdOn: createdOn ?? this.createdOn,
        archived: archived ?? this.archived,
        quit: quit ?? this.quit,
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
        'reminders': [for (final r in reminders) r.toJson()],
        'category': category,
        'createdOn': createdOn,
        'archived': archived,
        'quit': quit,
      };

  factory Habit.fromJson(Map<String, dynamic> j) {
    final quit = j['quit'] == true;
    // a quit habit is always an every day habit, whatever the file says
    final period = quit ? GoalPeriod.day : GoalPeriod.values.firstWhere((p) => p.name == j['period'], orElse: () => GoalPeriod.day);
    final days = quit ? _allDays : ((j['days'] as List?) ?? _allDays).map((e) => (e as num).toInt()).toList();
    return Habit(
      id: j['id'] as String,
      name: (j['name'] as String?) ?? '',
      note: (j['note'] as String?) ?? '',
      icon: (j['icon'] as String?) ?? 'sun',
      color: (j['color'] as num?)?.toInt() ?? 0xFFE9A13B,
      period: period,
      days: days,
      times: (j['times'] as num?)?.toInt() ?? 3,
      reminders: _readReminders(j, period == GoalPeriod.day ? days : _allDays),
      category: (j['category'] as String?) ?? '',
      createdOn: (j['createdOn'] as String?) ?? Dates.key(Dates.today()),
      archived: (j['archived'] as bool?) ?? false,
      quit: quit,
    );
  }

  /// The list `reminders`, or, in files from before it, the one reminder
  /// with its switch (`reminder`, `remHour`, `remMinute`) on [days].
  static List<Reminder> _readReminders(Map<String, dynamic> j, List<int> days) {
    final raw = j['reminders'];
    if (raw is List) {
      return [
        for (final e in raw)
          if (e is Map) Reminder.fromJson(Map<String, dynamic>.from(e)),
      ].take(kMaxReminders).toList();
    }
    if (j['reminder'] != true) return const [];
    return [Reminder(hour: ((j['remHour'] as num?)?.toInt() ?? 8).clamp(0, 23), minute: ((j['remMinute'] as num?)?.toInt() ?? 0).clamp(0, 59), days: days)];
  }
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
    this.checkIn = false,
    this.checkInHour = 21,
    this.checkInMinute = 0,
    this.checkInText = '',
    this.slipHintShown = false,
    this.homeView = 2,
    this.look = 0,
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

  /// Daily check-in: one reminder a day for all habits together.
  final bool checkIn;
  final int checkInHour;
  final int checkInMinute;

  /// The user's own words for the check-in. Empty means the default text in
  /// the language of the phone.
  final String checkInText;

  /// The one line that explains a slip was shown.
  final bool slipHintShown;

  /// How the home screen shows the habits: 0 cards, 1 table, 2 circles.
  final int homeView;

  /// Light or dark: 0 like the iPhone, 1 always light, 2 always dark.
  final int look;

  Settings copyWith({
    bool? onboardingDone,
    bool? premium,
    int? weekStart,
    int? accent,
    int? checks,
    bool? feedbackShown,
    bool? shareNumbers,
    bool? checkIn,
    int? checkInHour,
    int? checkInMinute,
    String? checkInText,
    bool? slipHintShown,
    int? homeView,
    int? look,
  }) =>
      Settings(
        onboardingDone: onboardingDone ?? this.onboardingDone,
        premium: premium ?? this.premium,
        weekStart: weekStart ?? this.weekStart,
        accent: accent ?? this.accent,
        checks: checks ?? this.checks,
        feedbackShown: feedbackShown ?? this.feedbackShown,
        shareNumbers: shareNumbers ?? this.shareNumbers,
        checkIn: checkIn ?? this.checkIn,
        checkInHour: checkInHour ?? this.checkInHour,
        checkInMinute: checkInMinute ?? this.checkInMinute,
        checkInText: checkInText ?? this.checkInText,
        slipHintShown: slipHintShown ?? this.slipHintShown,
        homeView: homeView ?? this.homeView,
        look: look ?? this.look,
      );

  Map<String, dynamic> toJson() => {
        'onboardingDone': onboardingDone,
        'premium': premium,
        'weekStart': weekStart,
        'accent': accent,
        'checks': checks,
        'feedbackShown': feedbackShown,
        'shareNumbers': shareNumbers,
        'checkIn': checkIn,
        'checkInHour': checkInHour,
        'checkInMinute': checkInMinute,
        'checkInText': checkInText,
        'slipHintShown': slipHintShown,
        'homeView': homeView,
        'look': look,
      };

  factory Settings.fromJson(Map<String, dynamic> j) => Settings(
        onboardingDone: (j['onboardingDone'] as bool?) ?? false,
        premium: (j['premium'] as bool?) ?? false,
        weekStart: (j['weekStart'] as num?)?.toInt() ?? 1,
        accent: (j['accent'] as num?)?.toInt() ?? 0,
        checks: (j['checks'] as num?)?.toInt() ?? 0,
        feedbackShown: (j['feedbackShown'] as bool?) ?? false,
        shareNumbers: (j['shareNumbers'] as bool?) ?? true,
        checkIn: j['checkIn'] == true,
        checkInHour: ((j['checkInHour'] as num?)?.toInt() ?? 21).clamp(0, 23),
        checkInMinute: ((j['checkInMinute'] as num?)?.toInt() ?? 0).clamp(0, 59),
        checkInText: j['checkInText'] is String ? j['checkInText'] as String : '',
        slipHintShown: j['slipHintShown'] == true,
        homeView: ((j['homeView'] as num?)?.toInt() ?? 2).clamp(0, 2),
        look: ((j['look'] as num?)?.toInt() ?? 0).clamp(0, 2),
      );
}

/// Whole persisted state.
class AppData {
  const AppData({
    required this.habits,
    required this.done,
    required this.notes,
    required this.settings,
    this.levels = const {},
    this.slips = const {},
    this.asOf,
  });

  factory AppData.empty() => const AppData(habits: [], done: {}, notes: {}, settings: Settings());

  /// In display order, archived ones included.
  final List<Habit> habits;

  /// habitId -> days ticked (yyyy-MM-dd), as stored. Holds nothing for a
  /// quit habit. Read the days that count through [doneOf] and [isDone].
  final Map<String, Set<String>> done;

  /// habitId -> (yyyy-MM-dd -> note).
  final Map<String, Map<String, String>> notes;
  final Settings settings;

  /// How strongly a done day was done: habitId -> (yyyy-MM-dd -> 1 light or
  /// 2 medium). A done day without an entry is full (3), which is never
  /// stored. Every level counts as done; the numbers do not look at it.
  final Map<String, Map<String, int>> levels;

  /// The slips of the quit habits: habitId -> days (yyyy-MM-dd). Every other
  /// day since the habit began is a clean one and is not stored.
  final Map<String, Set<String>> slips;

  /// The day this data is looked at, which is where the clean days of a quit
  /// habit end. null is the day of the phone. Demo data and tests fix it;
  /// it is never stored.
  final DateTime? asOf;

  DateTime get today => asOf ?? Dates.today();

  List<Habit> get active => habits.where((h) => !h.archived).toList();
  List<Habit> get archived => habits.where((h) => h.archived).toList();

  /// The habit [id] when it is a quit habit.
  Habit? _quit(String id) {
    for (final h in habits) {
      if (h.id == id) return h.quit ? h : null;
    }
    return null;
  }

  bool isQuit(String id) => _quit(id) != null;

  /// The days of a habit that count as done, the same for every kind of
  /// habit: the ticked days, or for a quit habit every day from its first
  /// day ([quitStart]) up to and including [today], minus the slips.
  /// Streaks, rates, circles and widgets all read this.
  Set<String> doneOf(String id) {
    final h = _quit(id);
    return h == null ? (done[id] ?? const {}) : _cleanDays(h);
  }

  bool isDone(String id, DateTime d) => doneOf(id).contains(Dates.key(d));
  String noteOf(String id, DateTime d) => notes[id]?[Dates.key(d)] ?? '';

  /// The slips entered for a quit habit.
  Set<String> slipsOf(String id) => slips[id] ?? const {};
  bool isSlip(String id, DateTime d) => slips[id]?.contains(Dates.key(d)) ?? false;

  /// First day of a quit habit: the day it was created, or its earliest
  /// slip when that lies before.
  DateTime quitStart(Habit h) {
    var first = h.createdOn;
    for (final k in slipsOf(h.id)) {
      if (k.compareTo(first) < 0) first = k;
    }
    return Dates.parse(first);
  }

  // The clean days are worked out once per data set and day.
  static final Expando<Map<String, Set<String>>> _cleanCache = Expando();

  Set<String> _cleanDays(Habit h) {
    final end = today, cache = _cleanCache[this] ??= {};
    return cache['${h.id}|${Dates.key(end)}'] ??= Set.unmodifiable({
      for (var d = quitStart(h); !d.isAfter(end); d = Dates.addDays(d, 1))
        if (!slipsOf(h.id).contains(Dates.key(d))) Dates.key(d),
    });
  }

  /// The stored levels of one habit (only light and medium days).
  Map<String, int> levelsOf(String id) => levels[id] ?? const {};

  /// 0 not done, 1 light, 2 medium, 3 full.
  int levelOf(String id, DateTime d) => levelOfKey(id, Dates.key(d));

  int levelOfKey(String id, String key) {
    if (!doneOf(id).contains(key)) return 0;
    final l = levels[id]?[key];
    return l == 1 || l == 2 ? l! : 3;
  }

  /// This data with one day of a habit set to [level]: 0 takes the check
  /// mark (and its level) away, 1 to 3 mark the day done that strongly.
  /// A quit habit has no levels: 0 enters a slip, anything else a clean day.
  AppData withLevel(String id, String key, int level) {
    if (isQuit(id)) return withSlip(id, key, level <= 0);
    final set = {...?done[id]}, inner = {...levelsOf(id)};
    level <= 0 ? set.remove(key) : set.add(key);
    level == 1 || level == 2 ? inner[key] = level : inner.remove(key);
    final all = {...levels};
    inner.isEmpty ? all.remove(id) : all[id] = inner;
    return copyWith(done: {...done, id: set}, levels: all);
  }

  /// This data with one day of a quit habit entered as a slip, or as clean
  /// again. A day before the habit began moves its beginning back to that
  /// day, so the days from there on count.
  AppData withSlip(String id, String key, bool slip) {
    final set = {...slipsOf(id)};
    slip ? set.add(key) : set.remove(key);
    final all = {...slips};
    set.isEmpty ? all.remove(id) : all[id] = set;
    return copyWith(
      slips: all,
      habits: habits.any((h) => h.id == id && key.compareTo(h.createdOn) < 0) ? [for (final h in habits) h.id == id ? h.copyWith(createdOn: key) : h] : null,
    );
  }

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
    Map<String, Map<String, int>>? levels,
    Map<String, Set<String>>? slips,
    DateTime? asOf,
  }) =>
      AppData(
        habits: habits ?? this.habits,
        done: done ?? this.done,
        notes: notes ?? this.notes,
        settings: settings ?? this.settings,
        levels: levels ?? this.levels,
        slips: slips ?? this.slips,
        asOf: asOf ?? this.asOf,
      );

  Map<String, dynamic> toJson() => {
        'version': 2,
        'habits': habits.map((h) => h.toJson()).toList(),
        'done': done.map((k, v) => MapEntry(k, v.toList()..sort())),
        'notes': notes,
        'levels': levels,
        'slips': slips.map((k, v) => MapEntry(k, v.toList()..sort())),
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
    // Files from before the levels have none. Only light and medium days
    // that are done are kept, whatever the file holds.
    final levels = <String, Map<String, int>>{};
    final rawLevels = j['levels'];
    if (rawLevels is Map) {
      rawLevels.forEach((id, v) {
        if (v is! Map) return;
        final inner = <String, int>{};
        v.forEach((k, l) {
          if ((l == 1 || l == 2) && (done[id]?.contains(k) ?? false)) inner[k as String] = (l as num).toInt();
        });
        if (inner.isNotEmpty) levels[id as String] = inner;
      });
    }
    // Files from before the quit habits have no slips.
    final slips = <String, Set<String>>{};
    final rawSlips = j['slips'];
    if (rawSlips is Map) {
      rawSlips.forEach((id, v) {
        if (id is! String || v is! List) return;
        final days = v.whereType<String>().where((k) => RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(k)).toSet();
        if (days.isNotEmpty) slips[id] = days;
      });
    }
    return AppData(
      habits: ((j['habits'] as List?) ?? const []).map((e) => Habit.fromJson(e as Map<String, dynamic>)).toList(),
      done: done,
      notes: notes,
      settings: Settings.fromJson((j['settings'] as Map<String, dynamic>?) ?? const {}),
      levels: levels,
      slips: slips,
    );
  }
}

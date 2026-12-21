import 'dart:convert';

import '../models/habit.dart';

/// The plan link of the resolution calculator on the website:
///
///     pixi://plan?d=<base64url of UTF-8 JSON, padding optional>
///
/// JSON: `{"v":1,"y":2027,"h":[{"n":"Read 10 pages","t":"12 books in 2027",
/// "i":"book","c":4,"p":"d","w":[1,2,3,4,5,6,7],"x":3,"q":0,"r":"20:00"}]}`
///
///  - `n` name (required), `t` note, `i` icon key, `c` index of the colour
///  - `p` rhythm: `d` on the weekdays `w` (Monday = 1, none = every day),
///    `w` or `m`: `x` times a week or a month
///  - `q` 1: a habit to quit, `r` a reminder "HH:MM"
///
/// Pure Dart (no Flutter), so the rules are tested without a phone. The link
/// comes from outside the app: everything in it is cut to what a habit of
/// Pixi can hold.
const String kPlanScheme = 'pixi';
const String kPlanHost = 'plan';

/// A plan brings at most this many habits, the rest is ignored.
const int kPlanMaxHabits = 6;
const int kPlanNameMax = 40;
const int kPlanNoteMax = 60;

/// One habit of a plan, already cut to valid values.
class PlanHabit {
  const PlanHabit({
    required this.name,
    this.note = '',
    this.icon = 'sun',
    this.color = 0,
    this.period = GoalPeriod.day,
    this.days = const [1, 2, 3, 4, 5, 6, 7],
    this.times = 3,
    this.quit = false,
    this.remHour,
    this.remMinute,
  });

  final String name, note, icon;

  /// Index into the habit colours of the app.
  final int color;
  final GoalPeriod period;
  final List<int> days;
  final int times;
  final bool quit;

  /// The reminder, when the plan has one.
  final int? remHour, remMinute;

  bool get hasReminder => remHour != null && remMinute != null;
}

class Plan {
  const Plan({required this.habits, this.year});
  final List<PlanHabit> habits;

  /// The year the plan was made for, when the link says so.
  final int? year;
}

/// Why a text holds no plan (the `reason` of `plan_import_failed`).
enum PlanError {
  /// No `pixi://plan?d=` in the text.
  none,

  /// The link is there, but it is not base64 of JSON.
  broken,

  /// A plan of a newer website than this app knows.
  version,

  /// Readable, but without a single valid habit.
  empty,
}

class PlanResult {
  const PlanResult.ok(Plan this.plan) : error = null;
  const PlanResult.failed(PlanError this.error) : plan = null;
  final Plan? plan;
  final PlanError? error;
}

final RegExp _link = RegExp('$kPlanScheme://$kPlanHost/?\\?[^\\s"\'<>]*', caseSensitive: false);

/// True for every link of Pixi's own scheme, whatever it says.
bool isPixiLink(String text) => text.trimLeft().toLowerCase().startsWith('$kPlanScheme:');

/// Reads the plan out of [text]: the link itself, or a longer text that
/// holds one (the clipboard). [hasIcon] says which icon keys the app has,
/// [colors] how many habit colours.
PlanResult parsePlan(String text, {required bool Function(String key) hasIcon, required int colors}) {
  final m = _link.firstMatch(text);
  if (m == null) return const PlanResult.failed(PlanError.none);
  Object? json;
  try {
    final d = Uri.parse(m[0]!).queryParameters['d'] ?? '';
    if (d.isEmpty) return const PlanResult.failed(PlanError.broken);
    json = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(d.replaceAll('+', '-').replaceAll('/', '_')))));
  } catch (_) {
    return const PlanResult.failed(PlanError.broken);
  }
  if (json is! Map) return const PlanResult.failed(PlanError.broken);
  if (json['v'] != 1) return const PlanResult.failed(PlanError.version);
  final raw = json['h'];
  final habits = <PlanHabit>[];
  if (raw is List) {
    for (final e in raw) {
      if (habits.length >= kPlanMaxHabits) break;
      final h = e is Map ? _habit(e, habits.length, hasIcon, colors) : null;
      if (h != null) habits.add(h);
    }
  }
  if (habits.isEmpty) return const PlanResult.failed(PlanError.empty);
  final y = json['y'];
  return PlanResult.ok(Plan(habits: habits, year: y is int && y >= 2000 && y <= 2100 ? y : null));
}

// Control and formatting characters (line breaks, zero width, text direction).
final RegExp _control = RegExp('[\\u0000-\\u001F\\u007F-\\u009F\\u200B-\\u200F\\u2028-\\u202E\\u2060-\\u2069\\uFEFF]');

String _text(Object? v, int max) {
  if (v is! String) return '';
  final clean = v.replaceAll(_control, ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
  final runes = clean.runes;
  return runes.length <= max ? clean : String.fromCharCodes(runes.take(max)).trim();
}

int? _int(Object? v) => v is num && v.isFinite ? v.round() : null;

PlanHabit? _habit(Map<dynamic, dynamic> j, int index, bool Function(String) hasIcon, int colors) {
  final name = _text(j['n'], kPlanNameMax);
  if (name.isEmpty) return null;
  final icon = j['i'];
  final c = _int(j['c']);
  final quit = j['q'] == 1 || j['q'] == true;
  final period = quit ? GoalPeriod.day : switch (j['p']) { 'w' => GoalPeriod.week, 'm' => GoalPeriod.month, _ => GoalPeriod.day };
  final w = j['w'];
  final days = <int>{
    if (!quit && w is List)
      for (final e in w)
        if (e is num && e >= 1 && e <= 7 && e == e.roundToDouble()) e.toInt(),
  }.toList()
    ..sort();
  int? hour, minute;
  final r = j['r'];
  final t = r is String ? RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(r.trim()) : null;
  if (t != null) {
    final h = int.parse(t[1]!), m = int.parse(t[2]!);
    if (h <= 23 && m <= 59) {
      hour = h;
      minute = m;
    }
  }
  return PlanHabit(
    name: name,
    note: _text(j['t'], kPlanNoteMax),
    icon: icon is String && hasIcon(icon) ? icon : 'sun',
    color: colors <= 0 ? 0 : (c != null && c >= 0 && c < colors ? c : index % colors),
    period: period,
    days: days.isEmpty ? const [1, 2, 3, 4, 5, 6, 7] : days,
    // the same room the habit editor gives
    times: (_int(j['x']) ?? 3).clamp(1, period == GoalPeriod.month ? 28 : 7),
    quit: quit,
    remHour: hour,
    remMinute: minute,
  );
}

import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../core/dates.dart';
import '../core/stats.dart';
import '../core/theme.dart';
import '../models/habit.dart';

/// A check mark set or removed on a home screen widget while the app was not
/// in front. For a quit habit the check mark is the clean day: `done` false
/// is a slip entered on the widget, `done` true takes it back.
class WidgetToggle {
  const WidgetToggle({required this.habitId, required this.day, required this.done});
  final String habitId;

  /// yyyy-MM-dd
  final String day;
  final bool done;
}

/// Link to the home screen widgets (ios/PixiWidgets). The app is the source
/// of truth: after every change it hands the widgets a snapshot, and when it
/// comes to the front it collects what was ticked on a widget meanwhile.
///
/// iOS only, channel `pixi/widget` (native side: ios/Runner/WidgetBridge.swift,
/// shared rules: ios/Shared/PixiWidgetShared.swift). Everywhere else, and in
/// tests, both calls do nothing.
class WidgetBridge {
  WidgetBridge._();
  static final WidgetBridge instance = WidgetBridge._();

  static const _channel = MethodChannel('pixi/widget');

  /// Tests: act like an iPhone, so the calls reach the (mocked) channel.
  @visibleForTesting
  bool debugForceIos = false;

  bool get _available => debugForceIos || (!kIsWeb && Platform.isIOS);

  String? _last;

  /// Writes the snapshot the widgets draw from and reloads them. Cheap to
  /// call often: nothing is sent while the snapshot stays the same.
  Future<void> push(AppData data) async {
    if (!_available) return;
    try {
      final message = jsonEncode(widgetSnapshot(data));
      if (message == _last) return;
      await _channel.invokeMethod<void>('push', message);
      _last = message;
    } catch (e) {
      debugPrint('Widget push failed: $e');
    }
  }

  /// Returns and clears the check marks set on widgets since the last call.
  Future<List<WidgetToggle>> takePending() async {
    if (!_available) return const [];
    try {
      final raw = await _channel.invokeMethod<String>('takePending');
      final out = parsePending(raw);
      // The widget changed the stored snapshot; the next push must go through.
      if (out.isNotEmpty) _last = null;
      return out;
    } catch (e) {
      debugPrint('Widget takePending failed: $e');
      return const [];
    }
  }

  @visibleForTesting
  void debugReset() => _last = null;
}

/// Reads the `pending` list of the widgets: `[{"id","day","done"}]`.
/// Anything malformed is skipped.
List<WidgetToggle> parsePending(String? raw) {
  if (raw == null || raw.isEmpty) return const [];
  final Object? list;
  try {
    list = jsonDecode(raw);
  } catch (_) {
    return const [];
  }
  if (list is! List) return const [];
  final out = <WidgetToggle>[];
  for (final e in list) {
    if (e is! Map) continue;
    final id = e['id'], day = e['day'], done = e['done'];
    if (id is String && day is String && done is bool) {
      out.add(WidgetToggle(habitId: id, day: day, done: done));
    }
  }
  return out;
}

/// What the widgets show, as the JSON map the native side stores under the
/// key `snapshot` of the App Group:
///
///     v        1
///     year     the year of the circles
///     written  yyyy-MM-dd, the day the states were worked out for
///     lang     "en" or "de", for the few words inside the widgets
///     accent   ARGB of the app's accent colour
///     habits   the habits that are not archived, in display order:
///       id, name, icon, color (ARGB), period ("day", "week", "month"),
///       days (weekdays, Monday = 1), times
///       quit         true for a habit to quit: every day up to today is
///                    done ('1') unless a slip was entered, and a tap on
///                    the widget's button enters or takes back today's slip.
///                    The widgets fill the days since `written` themselves.
///                    Snapshots from before the quit habits have no such
///                    field, which reads as false.
///       short        short form of the name for the row of four
///       created      yyyy-MM-dd, the first day that counts
///       carry        the streak that was running on 31 December before
///       streakLabel  "23 days", "6 in a row", "5 weeks", "12 days clean"
///       states       one character per day of the year:
///                    '1' done, '0' planned but open, '.' neutral
///       levels       one character per day of the year, how strongly a
///                    done day was done: '1' light, '2' medium, '.' for
///                    every other day (a done day without a level is full).
///                    Snapshots from before the levels have no such field.
///
/// The widgets bring the states forward themselves when the day changes and
/// flip today's character when a check button is tapped (see
/// ios/Shared/PixiWidgetShared.swift), so the format must stay in step.
/// A check mark set on a widget is a full one.
Map<String, Object?> widgetSnapshot(AppData data, {DateTime? today, String? lang}) {
  final now = today ?? Dates.today(), year = now.year;
  final language = lang ?? (PlatformDispatcher.instance.locale.languageCode == 'de' ? 'de' : 'en');
  final lastYear = DateTime(year - 1, 12, 31);
  return {
    'v': 1,
    'year': year,
    'written': Dates.key(now),
    'lang': language,
    'look': data.settings.look,
    'accent': PixiColors.accent(data.settings.accent).toARGB32(),
    'habits': [
      for (final h in data.active)
        () {
          final done = data.doneOf(h.id);
          return <String, Object?>{
            'id': h.id,
            'name': h.name,
            'short': _short(h.name),
            'icon': h.icon,
            'color': h.color & 0xFFFFFFFF,
            'period': h.period.name,
            'days': h.days,
            'times': h.times,
            'quit': h.quit,
            'created': Dates.key(firstDay(h, done)),
            'carry': habitStats(h, done, today: lastYear).current,
            'streakLabel': _streakLabel(h, habitStats(h, done, today: now).current, language == 'de'),
            'states': String.fromCharCodes([
              for (final s in yearStates(h, done, year, today: now)) s > 0 ? 0x31 : (s == 0 ? 0x30 : 0x2E),
            ]),
            'levels': String.fromCharCodes([
              for (final l in yearStrength(done, data.levelsOf(h.id), year)) l == 1 ? 0x31 : (l == 2 ? 0x32 : 0x2E),
            ]),
          };
        }(),
    ],
  };
}

/// What fits under a small circle: the name itself when it is short, else
/// its last word ("Morning walk" -> "Walk"). Anything longer is cut by the
/// widget with an ellipsis.
String _short(String name) {
  final n = name.trim();
  if (n.runes.length <= 10) return n;
  final last = n.split(RegExp(r'\s+')).last;
  if (last == n || last.runes.length > 10 || last.runes.length < 3) return n;
  return last[0].toUpperCase() + last.substring(1);
}

/// Streak in the habit's own unit, like Strings.streak in core/strings.dart.
String _streakLabel(Habit h, int n, bool de) {
  if (h.quit) {
    if (n == 0) return de ? 'Neuer Anlauf' : 'Fresh start';
    return de ? 'Seit $n ${n == 1 ? 'Tag' : 'Tagen'}' : '$n ${n == 1 ? 'day' : 'days'} clean';
  }
  switch (h.period) {
    case GoalPeriod.week:
      return de ? '$n ${n == 1 ? 'Woche' : 'Wochen'}' : '$n ${n == 1 ? 'week' : 'weeks'}';
    case GoalPeriod.month:
      return de ? '$n ${n == 1 ? 'Monat' : 'Monate'}' : '$n ${n == 1 ? 'month' : 'months'}';
    case GoalPeriod.day:
      if (!h.everyDay) return de ? '$n in Folge' : '$n in a row';
      return de ? '$n ${n == 1 ? 'Tag' : 'Tage'}' : '$n ${n == 1 ? 'day' : 'days'}';
  }
}

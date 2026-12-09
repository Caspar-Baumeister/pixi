import 'package:flutter/widgets.dart';

import '../models/habit.dart';
import 'strings_flow.dart';

/// Tiny localisation layer (DE/EN) without code generation.
///
/// Usage: `final s = S.of(context); Text(s.t('save'))`.
/// Placeholders: `s.t('n_of_m', {'n': '3', 'm': '5'})` fills `{n}` and `{m}`.
class S {
  S(this.locale);

  final Locale locale;

  static S of(BuildContext context) => S(Localizations.localeOf(context));

  bool get isDe => locale.languageCode == 'de';

  String t(String key, [Map<String, String>? args]) {
    var v = (isDe ? _de[key] ?? flowDe[key] : null) ?? _en[key] ?? flowEn[key] ?? key;
    args?.forEach((k, a) => v = v.replaceAll('{$k}', a));
    return v;
  }

  /// "1 day" / "5 days" from the keys `<key>_one` and `<key>_many`.
  String n(String key, int count) => t(count == 1 ? '${key}_one' : '${key}_many', {'n': '$count'});

  String withName(String key, String name) {
    final v = t(key);
    if (name.trim().isEmpty) return v.replaceAll(', {name}', '').replaceAll(' {name}', '');
    return v.replaceAll('{name}', name.trim());
  }

  List<String> get monthsShort => isDe
      ? const ['Jan', 'Feb', 'Mär', 'Apr', 'Mai', 'Jun', 'Jul', 'Aug', 'Sep', 'Okt', 'Nov', 'Dez']
      : const ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

  List<String> get monthsLong => isDe
      ? const ['Januar', 'Februar', 'März', 'April', 'Mai', 'Juni', 'Juli', 'August', 'September', 'Oktober', 'November', 'Dezember']
      : const ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];

  /// Month names for the band of the year circle.
  List<String> get monthsUpper => monthsLong.map((m) => m.toUpperCase()).toList();

  /// Monday first.
  List<String> get weekdaysLong => isDe
      ? const ['Montag', 'Dienstag', 'Mittwoch', 'Donnerstag', 'Freitag', 'Samstag', 'Sonntag']
      : const ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

  List<String> get weekdays2 => isDe ? const ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'] : const ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];

  List<String> get weekdays1 => isDe ? const ['M', 'D', 'M', 'D', 'F', 'S', 'S'] : const ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  /// "On Mondays" / "montags"
  List<String> get weekdaysPlural => isDe
      ? const ['Montage', 'Dienstage', 'Mittwoche', 'Donnerstage', 'Freitage', 'Samstage', 'Sonntage']
      : const ['Mondays', 'Tuesdays', 'Wednesdays', 'Thursdays', 'Fridays', 'Saturdays', 'Sundays'];

  /// "Tuesday, 8 December" / "Dienstag, 8. Dezember"
  String date(DateTime d) => isDe
      ? '${weekdaysLong[d.weekday - 1]}, ${d.day}. ${monthsLong[d.month - 1]}'
      : '${weekdaysLong[d.weekday - 1]}, ${d.day} ${monthsLong[d.month - 1]}';

  String monthYear(int year, int month) => '${monthsLong[month - 1]} $year';

  /// "7:30" / "21:30"
  String time(int hour, int minute) => '$hour:${minute.toString().padLeft(2, '0')}';

  /// Streak in the habit's own unit: "23 days", "6 in a row", "5 weeks".
  String streak(Habit h, int count) {
    if (h.period == GoalPeriod.week) return n('weeks', count);
    if (h.period == GoalPeriod.month) return n('months', count);
    return h.everyDay ? n('days', count) : t('in_a_row', {'n': '$count'});
  }

  /// Short description of the rhythm: "Every day", "Mon, Wed, Fri", "3 times a week".
  String rhythm(Habit h) {
    if (h.period == GoalPeriod.week) return t('times_week', {'n': '${h.times}'});
    if (h.period == GoalPeriod.month) return t('times_month', {'n': '${h.times}'});
    if (h.everyDay) return t('every_day');
    final sorted = [...h.days]..sort();
    return sorted.map((d) => weekdays2[d - 1]).join(', ');
  }
}

const Map<String, String> _en = {
  'app_name': 'Pixi',
};

const Map<String, String> _de = {
  'app_name': 'Pixi',
};

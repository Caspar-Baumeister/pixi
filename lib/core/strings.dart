import 'package:flutter/widgets.dart';

import '../models/habit.dart';
import 'strings_flow.dart';
import 'strings_icons.dart';
import 'strings_stats.dart';

/// Tiny localisation layer (DE/EN) without code generation.
///
/// Usage: `final s = S.of(context); Text(s.t('save'))`.
/// Placeholders: `s.t('n_of_m', {'n': '3', 'm': '5'})` fills `{n}` and `{m}`.
class S {
  S(this.locale);

  final Locale locale;

  static S of(BuildContext context) => S(Localizations.localeOf(context));

  bool get isDe => locale.languageCode == 'de';

  /// Keys of the core tables (for the test that keeps both languages complete).
  static Set<String> get keysEn => {..._en.keys, ...flowEn.keys, ...iconsEn.keys, ...statsEn.keys};
  static Set<String> get keysDe => {..._de.keys, ...flowDe.keys, ...iconsDe.keys, ...statsDe.keys};

  String t(String key, [Map<String, String>? args]) {
    var v = (isDe ? _de[key] ?? flowDe[key] ?? iconsDe[key] ?? statsDe[key] : null) ?? _en[key] ?? flowEn[key] ?? iconsEn[key] ?? statsEn[key] ?? key;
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

  /// "Tuesday, 8 December" / "Dienstag, 8. Dezember"
  String date(DateTime d) => isDe
      ? '${weekdaysLong[d.weekday - 1]}, ${d.day}. ${monthsLong[d.month - 1]}'
      : '${weekdaysLong[d.weekday - 1]}, ${d.day} ${monthsLong[d.month - 1]}';

  String monthYear(int year, int month) => '${monthsLong[month - 1]} $year';

  /// "7:30" / "21:30"
  String time(int hour, int minute) => '$hour:${minute.toString().padLeft(2, '0')}';

  /// The weekdays of a reminder: "Every day", "Mo, We, Fr".
  String weekdayList(List<int> days) {
    final sorted = days.toSet().toList()..sort();
    return sorted.length == 7 ? t('every_day') : sorted.map((d) => weekdays2[d - 1]).join(', ');
  }

  /// Streak in the habit's own unit: "23 days", "6 in a row", "5 weeks".
  String streak(Habit h, int count) {
    // a quit habit: the days since the last slip
    if (h.quit) return count == 0 ? t('quit_days_zero') : n('quit_days', count);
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
  'n_of_m_done': '{n} of {m} done',
  'last_days': 'Last {n} days',
  'view_cards': 'Cards',
  'view_table': 'Table',
  'view_circles': 'Year circles',
  'show_weeks': 'Weeks',
  'show_year': 'Year',
  'all': 'All',
  'empty_title': 'Your year starts here',
  'empty_body': 'Add a habit and tick it off each day. Your circle fills up bit by bit.',
  'add_habit': 'Add a habit',
  'days_one': '{n} day',
  'days_many': '{n} days',
  'weeks_one': '{n} week',
  'weeks_many': '{n} weeks',
  'months_one': '{n} month',
  'months_many': '{n} months',
  'habits_one': '{n} habit',
  'habits_many': '{n} habits',
  'days_done_n_one': '{n} day done',
  'days_done_n_many': '{n} days done',
  'unit_days_one': 'day',
  'unit_days_many': 'days',
  'unit_weeks_one': 'week',
  'unit_weeks_many': 'weeks',
  'unit_months_one': 'month',
  'unit_months_many': 'months',
  'in_a_row': '{n} in a row',
  'times_week': '{n}× a week',
  'times_month': '{n}× a month',
  'every_day': 'Every day',
  'days_done': 'Days done',
  'best_streak': 'Best streak',
  'completed': 'Completed',
  'tap_day_hint': 'Tap a day to fill it in or add a note',
  'edit_days': 'Edit days',
  'edit_days_hint': 'Tap a day, then choose how much you did',
  'finish': 'Done',
  'done': 'Done',
  'not_done': 'Not done',
  'day_done': 'Done',
  'day_open_today': 'Still open today',
  'day_open': 'Not done',
  'level_q': 'How much?',
  'level_1': 'Light',
  'level_2': 'Medium',
  'level_3': 'Full',
  'less': 'Less',
  'more': 'More',
  'note_hint': 'Add a note',
  'new_habit': 'New habit',
  'edit_habit': 'Edit habit',
  'create_habit': 'Create habit',
  'cancel': 'Cancel',
  'save': 'Save',
  'habit_name_hint': 'Name',
  'habit_note_hint': 'Description (optional)',
  'icon': 'Icon',
  'color': 'Color',
  'repeat': 'Repeat',
  'rep_day': 'Every day',
  'rep_week': 'Per week',
  'rep_month': 'Per month',
  'reminder': 'Reminder',
  'category': 'Category',
  'category_new': 'New category',
  'none': 'None',
  'archive': 'Archive',
  'archived_snack': 'Moved to the archive',
  'delete': 'Delete',
  'delete_title': 'Delete {name}?',
  'delete_body': 'The habit and its whole year are removed for good. To keep the year, archive it instead.',
  'notif_denied': 'Notifications are off for Pixi. You can turn them on in the iPhone settings.',
  'overview': 'Overview',
  'all_habits': 'all habits',
  'checkins': 'Check marks',
  'perfect_days': 'Perfect days',
  'by_weekday': 'By weekday',
  'best_weekday': 'Best day: {day}',
  'share_title': 'Share your year',
  'share': 'Share',
  'save_image': 'Save image',
  'show_numbers': 'Show numbers',
  'fmt_story': 'Story',
  'fmt_square': 'Square',
  'fmt_poster': 'Poster',
  'my_year': 'My {year}',
  'current_streak': 'current streak',
  'best_streak_l': 'best streak',
  'completed_l': 'completed',
  'saved_to_photos': 'Saved to your photos',
  'save_failed': 'Saving did not work. Allow Pixi to add photos in the iPhone settings.',
  'share_failed': 'Sharing did not work.',
  'settings': 'Settings',
  'pro_banner': 'Unlimited habits and all color themes',
  'see_plans': 'See plans',
  'pro_active': 'Pixi Pro is active. Thank you!',
  'theme': 'Theme',
  'theme_rose': 'Rose',
  'theme_coral': 'Coral',
  'theme_apricot': 'Apricot',
  'theme_plum': 'Plum',
  'theme_teal': 'Teal',
  'look': 'Appearance',
  'look_0': 'Automatic',
  'look_1': 'Light',
  'look_2': 'Dark',
  'week_starts': 'Week starts on',
  'reminders': 'Reminders',
  'off': 'Off',
  'n_active': '{n} active',
  'reorder': 'Reorder habits',
  'categories': 'Categories',
  'categories_empty': 'No categories yet. You give a habit its category when you edit it.',
  'rename': 'Rename',
  'remove': 'Remove',
  'archive_title': 'Archive',
  'archive_empty': 'Nothing here. Archived habits keep their year and can come back any time.',
  'restore_habit': 'Restore',
  'limit_snack': 'The free version holds four habits. Pixi Pro has no limit.',
  'no_habits': 'No habits yet.',
  'export_data': 'Export data',
  'export_csv': 'CSV table',
  'export_csv_sub': 'One row per done day or slip. Opens in Numbers or Excel.',
  'export_json': 'Full backup (JSON)',
  'export_json_sub': 'Everything, ready to import again.',
  'export_failed': 'The export did not work.',
  'import_data': 'Import data',
  'import_title': 'Replace your data?',
  'import_body': 'The backup holds {n} habits. It replaces everything that is in Pixi right now.',
  'import_go': 'Replace',
  'import_done': 'Backup imported',
  'import_failed': 'That file is not a Pixi backup.',
  'send_feedback': 'Send feedback',
  'rate_pixi': 'Rate Pixi',
  'restore': 'Restore purchases',
  'restore_ok': 'Pixi Pro restored',
  'restore_none': 'No purchase found for this Apple ID.',
  'privacy': 'Privacy policy',
  'licenses': 'Licenses',
  'terms': 'Terms of use',

  // ---------- quit habits ----------
  'kind_build': 'Build a habit',
  'kind_quit': 'Quit a habit',
  'kind_quit_hint': 'Every day counts as clean. You only note the slips.',
  'quit_name_hint': 'No sugar',
  'quit_clean': 'Clean',
  'quit_slip': 'Slip',
  'quit_day_clean_today': 'Clean so far today',
  'quit_day_before': 'Before you started',
  'quit_slip_hint': 'Slip noted. Tap again to take it back.',
  'quit_days_zero': 'Fresh start',
  'quit_days_one': '{n} day clean',
  'quit_days_many': '{n} days clean',
  'quit_unit_one': 'day clean',
  'quit_unit_many': 'days clean',
  'quit_days_total': 'Clean days',
  'quit_tap_day_hint': 'Tap a day to note a slip or add a note',
  'quit_edit_days_hint': 'Tap a day, then say how it went',

  // ---------- reminders ----------
  'rem_add': 'Add reminder',
  'rem_new': 'New reminder',
  'rem_days': 'On these days',
  'rem_pro': 'Up to three with Pixi Pro',
  'rem_quiet': 'A reminder stays quiet once the day is done.',
  'rem_per_habit': 'Per habit',
  'rem_body': 'Ready when you are.',
  'rem_body_quit': 'You are doing well. Stay with it.',
  'checkin': 'Daily check-in',
  'checkin_sub': 'One reminder for all your habits. It stays quiet when everything is done.',
  'checkin_time': 'Time',
  'checkin_text_hint': 'Your own words',
  'checkin_default': 'How did today go? Take a moment for your habits.',
  'pw_tag_reminders': 'One reminder per habit is free. With Pro you can set up to three.',
};

const Map<String, String> _de = {
  'app_name': 'Pixi',
  'n_of_m_done': '{n} von {m} erledigt',
  'last_days': 'Letzte {n} Tage',
  'view_cards': 'Karten',
  'view_table': 'Tabelle',
  'view_circles': 'Jahreskreise',
  'show_weeks': 'Wochen',
  'show_year': 'Jahr',
  'all': 'Alle',
  'empty_title': 'Dein Jahr beginnt hier',
  'empty_body': 'Lege eine Gewohnheit an und hake sie jeden Tag ab. Dein Kreis füllt sich Stück für Stück.',
  'add_habit': 'Gewohnheit anlegen',
  'days_one': '{n} Tag',
  'days_many': '{n} Tage',
  'weeks_one': '{n} Woche',
  'weeks_many': '{n} Wochen',
  'months_one': '{n} Monat',
  'months_many': '{n} Monate',
  'habits_one': '{n} Gewohnheit',
  'habits_many': '{n} Gewohnheiten',
  'days_done_n_one': '{n} Tag erledigt',
  'days_done_n_many': '{n} Tage erledigt',
  'unit_days_one': 'Tag',
  'unit_days_many': 'Tage',
  'unit_weeks_one': 'Woche',
  'unit_weeks_many': 'Wochen',
  'unit_months_one': 'Monat',
  'unit_months_many': 'Monate',
  'in_a_row': '{n} in Folge',
  'times_week': '{n}× pro Woche',
  'times_month': '{n}× im Monat',
  'every_day': 'Jeden Tag',
  'days_done': 'Tage erledigt',
  'best_streak': 'Beste Serie',
  'completed': 'Geschafft',
  'tap_day_hint': 'Tippe einen Tag an, um ihn nachzutragen oder eine Notiz zu schreiben',
  'edit_days': 'Tage nachtragen',
  'edit_days_hint': 'Tippe einen Tag an und wähle die Stärke',
  'finish': 'Fertig',
  'done': 'Erledigt',
  'not_done': 'Nicht erledigt',
  'day_done': 'Erledigt',
  'day_open_today': 'Heute noch offen',
  'day_open': 'Nicht erledigt',
  'level_q': 'Wie stark?',
  'level_1': 'Leicht',
  'level_2': 'Mittel',
  'level_3': 'Voll',
  'less': 'Weniger',
  'more': 'Mehr',
  'note_hint': 'Notiz hinzufügen',
  'new_habit': 'Neue Gewohnheit',
  'edit_habit': 'Bearbeiten',
  'create_habit': 'Gewohnheit anlegen',
  'cancel': 'Abbrechen',
  'save': 'Speichern',
  'habit_name_hint': 'Name',
  'habit_note_hint': 'Beschreibung (optional)',
  'icon': 'Symbol',
  'color': 'Farbe',
  'repeat': 'Wiederholen',
  'rep_day': 'Jeden Tag',
  'rep_week': 'Pro Woche',
  'rep_month': 'Pro Monat',
  'reminder': 'Erinnerung',
  'category': 'Kategorie',
  'category_new': 'Neue Kategorie',
  'none': 'Keine',
  'archive': 'Archivieren',
  'archived_snack': 'Ins Archiv verschoben',
  'delete': 'Löschen',
  'delete_title': '{name} löschen?',
  'delete_body': 'Die Gewohnheit und ihr ganzes Jahr werden endgültig entfernt. Wenn du das Jahr behalten willst, archiviere sie lieber.',
  'notif_denied': 'Mitteilungen sind für Pixi aus. Du kannst sie in den iPhone Einstellungen einschalten.',
  'overview': 'Übersicht',
  'all_habits': 'insgesamt',
  'checkins': 'Häkchen',
  'perfect_days': 'Perfekte Tage',
  'by_weekday': 'Nach Wochentag',
  'best_weekday': 'Bester Tag: {day}',
  'share_title': 'Dein Jahr teilen',
  'share': 'Teilen',
  'save_image': 'Bild sichern',
  'show_numbers': 'Zahlen zeigen',
  'fmt_story': 'Story',
  'fmt_square': 'Quadrat',
  'fmt_poster': 'Poster',
  'my_year': 'Mein {year}',
  'current_streak': 'aktuelle Serie',
  'best_streak_l': 'beste Serie',
  'completed_l': 'geschafft',
  'saved_to_photos': 'In deinen Fotos gesichert',
  'save_failed': 'Sichern hat nicht geklappt. Erlaube Pixi in den iPhone Einstellungen, Fotos hinzuzufügen.',
  'share_failed': 'Teilen hat nicht geklappt.',
  'settings': 'Einstellungen',
  'pro_banner': 'Unbegrenzt viele Gewohnheiten und alle Farbthemen',
  'see_plans': 'Ansehen',
  'pro_active': 'Pixi Pro ist aktiv. Danke dir!',
  'theme': 'Farbthema',
  'theme_rose': 'Rosé',
  'theme_coral': 'Koralle',
  'theme_apricot': 'Aprikose',
  'theme_plum': 'Pflaume',
  'theme_teal': 'Petrol',
  'look': 'Darstellung',
  'look_0': 'Automatisch',
  'look_1': 'Hell',
  'look_2': 'Dunkel',
  'week_starts': 'Woche beginnt am',
  'reminders': 'Erinnerungen',
  'off': 'Aus',
  'n_active': '{n} aktiv',
  'reorder': 'Reihenfolge ändern',
  'categories': 'Kategorien',
  'categories_empty': 'Noch keine Kategorien. Du vergibst sie beim Bearbeiten einer Gewohnheit.',
  'rename': 'Umbenennen',
  'remove': 'Entfernen',
  'archive_title': 'Archiv',
  'archive_empty': 'Hier ist nichts. Archivierte Gewohnheiten behalten ihr Jahr und können jederzeit zurückkommen.',
  'restore_habit': 'Zurückholen',
  'limit_snack': 'Die kostenlose Version fasst vier Gewohnheiten. Pixi Pro hat kein Limit.',
  'no_habits': 'Noch keine Gewohnheiten.',
  'export_data': 'Daten exportieren',
  'export_csv': 'CSV Tabelle',
  'export_csv_sub': 'Eine Zeile pro erledigtem Tag oder Ausrutscher. Für Numbers oder Excel.',
  'export_json': 'Vollständige Sicherung (JSON)',
  'export_json_sub': 'Alles, bereit zum Wiedereinspielen.',
  'export_failed': 'Der Export hat nicht geklappt.',
  'import_data': 'Daten importieren',
  'import_title': 'Daten ersetzen?',
  'import_body': 'Die Sicherung enthält {n} Gewohnheiten. Sie ersetzt alles, was gerade in Pixi ist.',
  'import_go': 'Ersetzen',
  'import_done': 'Sicherung eingespielt',
  'import_failed': 'Diese Datei ist keine Sicherung von Pixi.',
  'send_feedback': 'Feedback senden',
  'rate_pixi': 'Pixi bewerten',
  'restore': 'Käufe wiederherstellen',
  'restore_ok': 'Pixi Pro wiederhergestellt',
  'restore_none': 'Kein Kauf für diese Apple-ID gefunden.',
  'privacy': 'Datenschutz',
  'licenses': 'Lizenzen',
  'terms': 'Nutzungsbedingungen',

  // ---------- quit habits ----------
  'kind_build': 'Aufbauen',
  'kind_quit': 'Aufhören',
  'kind_quit_hint': 'Jeder Tag zählt als durchgehalten. Du trägst nur die Ausrutscher ein.',
  'quit_name_hint': 'Kein Zucker',
  'quit_clean': 'Durchgehalten',
  'quit_slip': 'Ausrutscher',
  'quit_day_clean_today': 'Heute bisher durchgehalten',
  'quit_day_before': 'Vor deinem Start',
  'quit_slip_hint': 'Ausrutscher notiert. Tippen nimmt ihn zurück.',
  'quit_days_zero': 'Neuer Anlauf',
  'quit_days_one': 'Seit {n} Tag',
  'quit_days_many': 'Seit {n} Tagen',
  'quit_unit_one': 'Tag in Folge',
  'quit_unit_many': 'Tage in Folge',
  'quit_days_total': 'Gute Tage',
  'quit_tap_day_hint': 'Tippe einen Tag an, um einen Ausrutscher oder eine Notiz einzutragen',
  'quit_edit_days_hint': 'Tippe einen Tag an und trage ein, wie er war',

  // ---------- reminders ----------
  'rem_add': 'Erinnerung hinzufügen',
  'rem_new': 'Neue Erinnerung',
  'rem_days': 'An diesen Tagen',
  'rem_pro': 'Bis zu drei mit Pixi Pro',
  'rem_quiet': 'Eine Erinnerung bleibt still, sobald der Tag erledigt ist.',
  'rem_per_habit': 'Pro Gewohnheit',
  'rem_body': 'Bereit, wenn du es bist.',
  'rem_body_quit': 'Du machst das gut. Bleib dran.',
  'checkin': 'Täglicher Check-in',
  'checkin_sub': 'Eine Erinnerung für alle Gewohnheiten. Sie bleibt still, wenn alles erledigt ist.',
  'checkin_time': 'Uhrzeit',
  'checkin_text_hint': 'Deine eigenen Worte',
  'checkin_default': 'Wie lief dein Tag? Nimm dir kurz Zeit für deine Gewohnheiten.',
  'pw_tag_reminders': 'Eine Erinnerung pro Gewohnheit ist gratis. Mit Pro sind es bis zu drei.',
};

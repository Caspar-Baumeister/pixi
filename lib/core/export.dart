import '../models/habit.dart';

/// One line per entry: date, habit, note, level, entry. For a habit to build
/// that is every done day ("done", level 1 light, 2 medium, 3 full). For a
/// quit habit it is every slip ("slip", level 0): its clean days are all the
/// other days since it began and are not listed one by one.
String exportCsv(AppData data) {
  String q(String v) => '"${v.replaceAll('"', '""')}"';
  final rows = <List<String>>[];
  for (final h in data.habits) {
    if (h.quit) {
      for (final day in data.slipsOf(h.id)) {
        rows.add([day, h.name, data.notes[h.id]?[day] ?? '', '0', 'slip']);
      }
    } else {
      for (final day in data.doneOf(h.id)) {
        rows.add([day, h.name, data.notes[h.id]?[day] ?? '', '${data.levelOfKey(h.id, day)}', 'done']);
      }
    }
  }
  rows.sort((a, b) => a[0] != b[0] ? a[0].compareTo(b[0]) : a[1].compareTo(b[1]));
  return (['date,habit,note,level,entry', for (final r in rows) '${r[0]},${q(r[1])},${q(r[2])},${r[3]},${r[4]}']).join('\n');
}

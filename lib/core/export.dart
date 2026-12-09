import '../models/habit.dart';

/// One line per done day: date, habit, note, level (1 light, 2 medium, 3 full).
String exportCsv(AppData data) {
  String q(String v) => '"${v.replaceAll('"', '""')}"';
  final rows = <List<String>>[];
  for (final h in data.habits) {
    for (final day in data.doneOf(h.id)) {
      rows.add([day, h.name, data.notes[h.id]?[day] ?? '', '${data.levelOfKey(h.id, day)}']);
    }
  }
  rows.sort((a, b) => a[0] != b[0] ? a[0].compareTo(b[0]) : a[1].compareTo(b[1]));
  return (['date,habit,note,level', for (final r in rows) '${r[0]},${q(r[1])},${q(r[2])},${r[3]}']).join('\n');
}

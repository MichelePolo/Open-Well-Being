String _two(int n) => n.toString().padLeft(2, '0');

/// Chiave giornaliera stabile per la history delle abitudini.
String dateKey(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${_two(d.month)}-${_two(d.day)}';

/// Inizio (00:00:00.000) e fine (23:59:59.999) del giorno locale di [day].
({DateTime start, DateTime end}) dayBounds(DateTime day) {
  final start = DateTime(day.year, day.month, day.day);
  final end = DateTime(day.year, day.month, day.day, 23, 59, 59, 999);
  return (start: start, end: end);
}

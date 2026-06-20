String _two(int n) => n.toString().padLeft(2, '0');

/// Chiave giornaliera stabile per la history delle abitudini.
String dateKey(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${_two(d.month)}-${_two(d.day)}';

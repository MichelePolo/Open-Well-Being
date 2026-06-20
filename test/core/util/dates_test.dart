import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/core/util/dates.dart';

void main() {
  test('dayBounds ritorna inizio e fine del giorno', () {
    final b = dayBounds(DateTime(2026, 6, 20, 15, 30));
    expect(b.start, DateTime(2026, 6, 20, 0, 0, 0, 0));
    expect(b.end, DateTime(2026, 6, 20, 23, 59, 59, 999));
  });
}

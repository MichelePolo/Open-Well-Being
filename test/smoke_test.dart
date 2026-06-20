import 'package:flutter_test/flutter_test.dart';
import 'package:open_well_being/main.dart';

void main() {
  testWidgets('app si avvia e mostra il titolo', (tester) async {
    await tester.pumpWidget(const OpenWellBeingApp());
    expect(find.text('Open Well-Being'), findsOneWidget);
  });
}

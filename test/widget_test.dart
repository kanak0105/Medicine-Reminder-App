import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_reminder/app.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MedicineReminderApp());
    // Basic smoke test - app renders without crashing
    expect(find.byType(MedicineReminderApp), findsOneWidget);
  });
}

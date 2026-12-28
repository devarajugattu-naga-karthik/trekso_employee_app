import 'package:flutter_test/flutter_test.dart';
import 'package:trekso_employee_app/main.dart';

void main() {
  testWidgets('Trekso Employee app starts with session verification',
      (WidgetTester tester) async {
    await tester.pumpWidget(const TreksoEmployeeApp());

    expect(find.text('Checking your session...'), findsOneWidget);
  });
}

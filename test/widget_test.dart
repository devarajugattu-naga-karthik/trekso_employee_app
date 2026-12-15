
import 'package:flutter_test/flutter_test.dart';
import 'package:trekso_employee_app/main.dart';

void main() {
  testWidgets('Trekso Employee login screen test',
      (WidgetTester tester) async {
    // Launch the Trekso Employee application
    await tester.pumpWidget(const TreksoEmployeeApp());

    // Verify that the login screen is displayed
    expect(find.text('Welcome to Trekso'), findsOneWidget);
    expect(find.text('Employee Login'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });
}

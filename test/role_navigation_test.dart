import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trekso_employee_app/models/user_model.dart';
import 'package:trekso_employee_app/utils/app_routes.dart';
import 'package:trekso_employee_app/utils/role_navigation.dart';

void main() {
  group('UserRole.tryParse', () {
    test('parses backend role names case-insensitively', () {
      expect(UserRole.tryParse('Employee'), UserRole.employee);
      expect(UserRole.tryParse('DRIVER'), UserRole.driver);
      expect(UserRole.tryParse(' admin '), UserRole.admin);
    });

    test('returns null for missing or unknown roles', () {
      expect(UserRole.tryParse(null), isNull);
      expect(UserRole.tryParse(''), isNull);
      expect(UserRole.tryParse('   '), isNull);
      expect(UserRole.tryParse('SuperAdmin'), isNull);
      expect(UserRole.tryParse('manager'), isNull);
    });
  });

  group('navigateByRole', () {
    Future<void> pumpHost(WidgetTester tester, String? role) async {
      await tester.pumpWidget(
        MaterialApp(
          routes: {
            '/': (context) => Scaffold(
                  body: ElevatedButton(
                    onPressed: () => navigateByRole(context, role),
                    child: const Text('Go'),
                  ),
                ),
            ...AppRoutes.routes,

            // Lightweight destinations isolate role-navigation tests
            // from backend authentication and protected-route guards.
            AppRoutes.employeeDashboard: (context) => const Scaffold(
                  body: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Employee Dashboard'),
                      Text('Welcome, Employee!'),
                    ],
                  ),
                ),
            AppRoutes.driverDashboard: (context) => const Scaffold(
                  body: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Driver Dashboard'),
                      Text('Welcome, Driver!'),
                    ],
                  ),
                ),
            AppRoutes.adminDashboard: (context) => const Scaffold(
                  body: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Admin Dashboard'),
                      Text('Welcome, Admin!'),
                    ],
                  ),
                ),
          },
        ),
      );
    }

    Future<void> tapGo(WidgetTester tester) async {
      await tester.tap(find.text('Go'));
      await tester.pumpAndSettle();
    }

    testWidgets('routes Employee to the Employee Dashboard', (tester) async {
      await pumpHost(tester, 'Employee');
      await tapGo(tester);

      expect(find.text('Employee Dashboard'), findsOneWidget);
      expect(find.text('Welcome, Employee!'), findsOneWidget);
    });

    testWidgets('routes Driver to the Driver Dashboard', (tester) async {
      await pumpHost(tester, 'driver');
      await tapGo(tester);

      expect(find.text('Driver Dashboard'), findsOneWidget);
      expect(find.text('Welcome, Driver!'), findsOneWidget);
    });

    testWidgets('routes Admin to the Admin Dashboard', (tester) async {
      await pumpHost(tester, 'ADMIN');
      await tapGo(tester);

      expect(find.text('Admin Dashboard'), findsOneWidget);
      expect(find.text('Welcome, Admin!'), findsOneWidget);
    });

    testWidgets('shows Invalid user role and stays put for unknown role',
        (tester) async {
      await pumpHost(tester, 'SuperAdmin');
      await tapGo(tester);

      expect(find.text('Invalid user role'), findsOneWidget);
      expect(find.text('Go'), findsOneWidget);
      expect(find.text('Employee Dashboard'), findsNothing);
      expect(find.text('Driver Dashboard'), findsNothing);
      expect(find.text('Admin Dashboard'), findsNothing);

      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('shows Invalid user role and stays put for missing role',
        (tester) async {
      await pumpHost(tester, null);
      await tapGo(tester);

      expect(find.text('Invalid user role'), findsOneWidget);
      expect(find.text('Go'), findsOneWidget);
      expect(find.text('Employee Dashboard'), findsNothing);
      expect(find.text('Driver Dashboard'), findsNothing);
      expect(find.text('Admin Dashboard'), findsNothing);

      await tester.pump(const Duration(seconds: 5));
    });
  });
}

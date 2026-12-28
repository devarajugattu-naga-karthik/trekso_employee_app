import 'package:flutter_test/flutter_test.dart';
import 'package:trekso_employee_app/utils/validators.dart';

void main() {
  group('Validators.validateEmail', () {
    test('rejects empty or whitespace-only email', () {
      expect(Validators.validateEmail(null), 'Email is required');
      expect(Validators.validateEmail(''), 'Email is required');
      expect(Validators.validateEmail('   '), 'Email is required');
    });

    test('rejects invalid email formats', () {
      const invalidEmails = [
        'not-an-email',
        'user@',
        '@example.com',
        'user@example',
        'user name@example.com',
      ];
      for (final email in invalidEmails) {
        expect(
          Validators.validateEmail(email),
          'Enter a valid email address',
          reason: 'Expected "$email" to be rejected',
        );
      }
    });

    test('accepts valid email addresses', () {
      const validEmails = [
        'employee@trekso.test',
        'employee1@example.test',
        'first.last+tag@sub.domain.co',
        '  padded@example.com  ',
      ];
      for (final email in validEmails) {
        expect(
          Validators.validateEmail(email),
          isNull,
          reason: 'Expected "$email" to be accepted',
        );
      }
    });
  });

  group('Validators.validatePassword', () {
    test('rejects empty password', () {
      expect(Validators.validatePassword(null), 'Password is required');
      expect(Validators.validatePassword(''), 'Password is required');
    });

    test('rejects passwords shorter than 8 characters', () {
      expect(
        Validators.validatePassword('123'),
        'Password must contain at least 8 characters',
      );
      expect(
        Validators.validatePassword('1234567'),
        'Password must contain at least 8 characters',
      );
    });

    test('accepts passwords with 8 or more characters', () {
      expect(Validators.validatePassword('12345678'), isNull);
      expect(Validators.validatePassword('TreksoDev@2026!'), isNull);
    });
  });

  group('Other validators', () {
    test('requiredField rejects blank values and uses the field name', () {
      expect(
        Validators.requiredField('  ', fieldName: 'Full name'),
        'Full name is required',
      );
      expect(Validators.requiredField('Ravi Kumar'), isNull);
    });

    test('confirmPassword requires a matching value', () {
      expect(
        Validators.confirmPassword('', 'secret123'),
        'Please confirm your password',
      );
      expect(
        Validators.confirmPassword('secret124', 'secret123'),
        'Passwords do not match',
      );
      expect(Validators.confirmPassword('secret123', 'secret123'), isNull);
    });
  });
}

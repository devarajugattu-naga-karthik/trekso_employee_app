import 'package:flutter_test/flutter_test.dart';
import 'package:trekso_employee_app/services/auth_storage_service.dart';

void main() {
  group('AuthStorageService token validation', () {
    test('uses the access_token secure-storage key', () {
      expect(AuthStorageService.tokenKey, 'access_token');
    });

    test('accepts non-empty tokens without whitespace', () {
      expect(AuthStorageService.isValidToken('1|abcDEF123456'), isTrue);
      expect(AuthStorageService.isValidToken('plainToken'), isTrue);
      expect(AuthStorageService.isValidToken('  padded-token  '), isTrue);
    });

    test('rejects missing, blank, and malformed tokens', () {
      expect(AuthStorageService.isValidToken(null), isFalse);
      expect(AuthStorageService.isValidToken(''), isFalse);
      expect(AuthStorageService.isValidToken('   '), isFalse);
      expect(AuthStorageService.isValidToken('two words'), isFalse);
      expect(AuthStorageService.isValidToken('line\nbreak'), isFalse);
    });

    test('saveToken rejects empty or malformed tokens before writing',
        () async {
      final storage = AuthStorageService();

      await expectLater(() => storage.saveToken(''), throwsArgumentError);
      await expectLater(() => storage.saveToken('   '), throwsArgumentError);
      await expectLater(
        () => storage.saveToken('bad token'),
        throwsArgumentError,
      );
    });
  });
}

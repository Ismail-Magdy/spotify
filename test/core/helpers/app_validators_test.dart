import 'package:flutter_test/flutter_test.dart';
import 'package:spotify/core/helpers/app_strings.dart';
import 'package:spotify/core/helpers/app_validators.dart';

void main() {
  group('AppValidators.fullName', () {
    test('requires a non-blank value', () {
      expect(AppValidators.fullName(null), AppStrings.fullNameRequired);
      expect(AppValidators.fullName('   '), AppStrings.fullNameRequired);
      expect(AppValidators.fullName('Ismail'), isNull);
    });
  });

  group('AppValidators.email', () {
    test('requires a value', () {
      expect(AppValidators.email(null), AppStrings.emailRequired);
      expect(AppValidators.email('  '), AppStrings.emailRequired);
    });

    test('rejects malformed addresses', () {
      for (final value in ['user', 'user@', 'user@mail', '@mail.com']) {
        expect(AppValidators.email(value), AppStrings.invalidEmail, reason: value);
      }
    });

    test('accepts valid addresses, ignoring surrounding spaces', () {
      for (final value in [
        'user@mail.com',
        'first.last+tag@sub.domain.io',
        ' user@mail.com ',
      ]) {
        expect(AppValidators.email(value), isNull, reason: value);
      }
    });
  });

  group('AppValidators.newPassword', () {
    test("enforces Firebase's minimum length", () {
      expect(AppValidators.newPassword(''), AppStrings.passwordRequired);
      expect(AppValidators.newPassword('12345'), AppStrings.passwordTooShort);
      expect(AppValidators.newPassword('123456'), isNull);
    });
  });

  group('AppValidators.password', () {
    test('only requires a value when signing in', () {
      expect(AppValidators.password(''), AppStrings.passwordRequired);
      expect(AppValidators.password('1'), isNull);
    });
  });
}

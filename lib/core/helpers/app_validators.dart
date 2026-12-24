import 'package:spotify/core/helpers/app_strings.dart';

/// Form validators: each returns an error message, or null when valid.
class AppValidators {
  /// Firebase rejects shorter passwords with 'weak-password'.
  static const int minPasswordLength = 6;

  static final RegExp _emailRegex = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');

  static String? fullName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.fullNameRequired;
    }
    return null;
  }

  static String? email(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return AppStrings.emailRequired;
    if (!_emailRegex.hasMatch(email)) return AppStrings.invalidEmail;
    return null;
  }

  /// For registration: enforces the minimum length before hitting Firebase.
  static String? newPassword(String? value) {
    if (value == null || value.isEmpty) return AppStrings.passwordRequired;
    if (value.length < minPasswordLength) return AppStrings.passwordTooShort;
    return null;
  }

  /// For sign in: only requires a value; Firebase decides if it's correct.
  static String? password(String? value) {
    if (value == null || value.isEmpty) return AppStrings.passwordRequired;
    return null;
  }
}

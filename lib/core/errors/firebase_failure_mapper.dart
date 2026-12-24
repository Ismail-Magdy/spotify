import 'package:firebase_auth/firebase_auth.dart';
import 'package:spotify/core/errors/failure.dart';
import 'package:spotify/core/helpers/app_strings.dart';

/// Translates Firebase exceptions into [Failure]s carrying user-facing
/// messages, so raw exception text never reaches the UI.
class FirebaseFailureMapper {
  static Failure map(Object error) {
    // FirebaseAuthException extends FirebaseException: check it first.
    if (error is FirebaseAuthException) return _fromAuthException(error);
    if (error is FirebaseException) return _fromFirebaseException(error);
    return const ServerFailure(AppStrings.someThingWrong);
  }

  static Failure _fromAuthException(FirebaseAuthException exception) {
    return switch (exception.code) {
      'network-request-failed' => const OfflineFailure(
        AppStrings.noInternetConnection,
      ),
      // With email enumeration protection (default for new projects),
      // Firebase reports both wrong password and unknown user as
      // 'invalid-credential'.
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' => const ServerFailure(AppStrings.invalidCredentials),
      'invalid-email' => const ServerFailure(AppStrings.invalidEmail),
      'email-already-in-use' => const ServerFailure(
        AppStrings.emailAlreadyInUse,
      ),
      'weak-password' || 'password-does-not-meet-requirements' =>
        const ServerFailure(AppStrings.weakPassword),
      'user-disabled' => const ServerFailure(AppStrings.userDisabled),
      'too-many-requests' => const ServerFailure(AppStrings.tooManyRequests),
      'operation-not-allowed' => const ServerFailure(
        AppStrings.signInMethodDisabled,
      ),
      'account-exists-with-different-credential' => const ServerFailure(
        AppStrings.accountExistsWithDifferentCredential,
      ),
      _ => ServerFailure(exception.message ?? AppStrings.someThingWrong),
    };
  }

  static Failure _fromFirebaseException(FirebaseException exception) {
    return switch (exception.code) {
      'unavailable' || 'network-request-failed' => const OfflineFailure(
        AppStrings.noInternetConnection,
      ),
      'permission-denied' => const ServerFailure(AppStrings.permissionDenied),
      _ => ServerFailure(exception.message ?? AppStrings.someThingWrong),
    };
  }
}

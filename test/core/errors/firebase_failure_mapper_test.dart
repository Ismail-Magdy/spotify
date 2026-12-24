import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotify/core/errors/failure.dart';
import 'package:spotify/core/errors/firebase_failure_mapper.dart';
import 'package:spotify/core/helpers/app_strings.dart';

void main() {
  group('FirebaseFailureMapper', () {
    test('maps wrong credentials to a friendly message', () {
      for (final code in ['invalid-credential', 'wrong-password']) {
        final failure = FirebaseFailureMapper.map(
          FirebaseAuthException(code: code),
        );

        expect(failure, isA<ServerFailure>(), reason: code);
        expect(failure.message, AppStrings.invalidCredentials, reason: code);
      }
    });

    test('maps an email that is already registered', () {
      final failure = FirebaseFailureMapper.map(
        FirebaseAuthException(code: 'email-already-in-use'),
      );

      expect(failure.message, AppStrings.emailAlreadyInUse);
    });

    test('maps network errors to OfflineFailure', () {
      final authFailure = FirebaseFailureMapper.map(
        FirebaseAuthException(code: 'network-request-failed'),
      );
      final firestoreFailure = FirebaseFailureMapper.map(
        FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'),
      );

      expect(authFailure, isA<OfflineFailure>());
      expect(firestoreFailure, isA<OfflineFailure>());
    });

    test('maps Firestore permission errors', () {
      final failure = FirebaseFailureMapper.map(
        FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
      );

      expect(failure.message, AppStrings.permissionDenied);
    });

    test("falls back to Firebase's own message for unknown codes", () {
      final failure = FirebaseFailureMapper.map(
        FirebaseAuthException(code: 'brand-new-code', message: 'Details'),
      );

      expect(failure.message, 'Details');
    });

    test('never exposes the text of non-Firebase errors', () {
      final failure = FirebaseFailureMapper.map(StateError('internal detail'));

      expect(failure.message, AppStrings.someThingWrong);
    });
  });
}

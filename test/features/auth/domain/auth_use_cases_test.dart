import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotify/core/errors/failure.dart';
import 'package:spotify/core/helpers/app_strings.dart';
import 'package:spotify/features/auth/domain/use_cases/get_signed_in_user_usecase.dart';
import 'package:spotify/features/auth/domain/use_cases/register_usecase.dart';
import 'package:spotify/features/auth/domain/use_cases/resend_verification_email_usecase.dart';
import 'package:spotify/features/auth/domain/use_cases/sign_in_usecase.dart';

import '../../../helpers/fake_auth_repository.dart';

Failure? _failureOf<T>(Either<Failure, T> result) {
  return result.fold((failure) => failure, (_) => null);
}

void main() {
  late FakeAuthRepository repository;

  setUp(() => repository = FakeAuthRepository());

  group('RegisterUsecase', () {
    Future<Either<Failure, Object>> register() {
      return RegisterUsecase(repository)(
        fullName: 'Test User',
        email: testEmail,
        password: testPassword,
      );
    }

    test('sends a verification email, then signs the user out', () async {
      final result = await register();

      expect(result.isRight(), isTrue);
      expect(repository.calls, [
        'register',
        'sendEmailVerification',
        'signOut',
      ]);
    });

    test('still succeeds when the verification email fails to send', () async {
      repository.sendVerificationResult = const Left(
        ServerFailure(AppStrings.tooManyRequests),
      );

      final result = await register();

      expect(result.isRight(), isTrue);
      expect(repository.calls.last, 'signOut');
    });

    test('returns the failure and skips the follow-up steps', () async {
      repository.registerResult = const Left(
        ServerFailure(AppStrings.emailAlreadyInUse),
      );

      final result = await register();

      expect(_failureOf(result)?.message, AppStrings.emailAlreadyInUse);
      expect(repository.calls, ['register']);
    });
  });

  group('SignInUsecase', () {
    Future<Either<Failure, Object>> signIn() {
      return SignInUsecase(repository)(
        email: testEmail,
        password: testPassword,
      );
    }

    test('returns the user when the email is verified', () async {
      final result = await signIn();

      expect(result, const Right(verifiedUser));
      expect(repository.calls, ['signIn']);
    });

    test('signs an unverified user out and denies access', () async {
      repository.signInResult = const Right(unverifiedUser);

      final result = await signIn();

      expect(_failureOf(result), isA<EmailNotVerifiedFailure>());
      expect(repository.calls, ['signIn', 'signOut']);
    });

    test('passes sign-in failures through untouched', () async {
      repository.signInResult = const Left(
        ServerFailure(AppStrings.invalidCredentials),
      );

      final result = await signIn();

      expect(_failureOf(result)?.message, AppStrings.invalidCredentials);
      expect(repository.calls, ['signIn']);
    });
  });

  group('ResendVerificationEmailUsecase', () {
    test('signs in, sends the link, then signs out', () async {
      repository.signInResult = const Right(unverifiedUser);

      final result = await ResendVerificationEmailUsecase(repository)(
        email: testEmail,
        password: testPassword,
      );

      expect(result.isRight(), isTrue);
      expect(repository.calls, ['signIn', 'sendEmailVerification', 'signOut']);
    });

    test('sends nothing when the credentials are wrong', () async {
      repository.signInResult = const Left(
        ServerFailure(AppStrings.invalidCredentials),
      );

      final result = await ResendVerificationEmailUsecase(repository)(
        email: testEmail,
        password: 'wrong',
      );

      expect(_failureOf(result)?.message, AppStrings.invalidCredentials);
      expect(repository.calls, ['signIn']);
    });
  });

  group('GetSignedInUserUsecase', () {
    test('returns the user of a verified session', () async {
      repository.currentUser = verifiedUser;

      expect(await GetSignedInUserUsecase(repository)(), verifiedUser);
    });

    test('treats an unverified session as signed out', () async {
      repository.currentUser = unverifiedUser;

      expect(await GetSignedInUserUsecase(repository)(), isNull);
    });

    test('returns null without a session', () async {
      expect(await GetSignedInUserUsecase(repository)(), isNull);
    });
  });
}

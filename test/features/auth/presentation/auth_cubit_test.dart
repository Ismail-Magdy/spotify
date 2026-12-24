import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotify/core/errors/failure.dart';
import 'package:spotify/core/helpers/app_strings.dart';
import 'package:spotify/features/auth/presentation/bloc/auth_cubit.dart';

import '../../../helpers/fake_auth_repository.dart';

void main() {
  late FakeAuthRepository repository;
  late AuthCubit cubit;

  setUp(() {
    repository = FakeAuthRepository();
    cubit = buildAuthCubit(repository);
  });

  tearDown(() => cubit.close());

  final isEmailLoading = isA<AuthLoading>().having(
    (state) => state.method,
    'method',
    AuthMethod.email,
  );

  test('register emits loading, then registered with the email', () async {
    final states = expectLater(
      cubit.stream,
      emitsInOrder([
        isEmailLoading,
        isA<AuthRegistered>().having((s) => s.email, 'email', testEmail),
      ]),
    );

    await cubit.register(
      fullName: 'Test User',
      email: testEmail,
      password: testPassword,
    );
    await states;
  });

  test('signIn with a verified email emits signed in', () async {
    final states = expectLater(
      cubit.stream,
      emitsInOrder([isEmailLoading, isA<AuthSignedIn>()]),
    );

    await cubit.signIn(email: testEmail, password: testPassword);
    await states;
  });

  test('signIn with an unverified email emits email not verified', () async {
    repository.signInResult = const Right(unverifiedUser);
    final states = expectLater(
      cubit.stream,
      emitsInOrder([
        isEmailLoading,
        isA<AuthEmailNotVerified>().having((s) => s.email, 'email', testEmail),
      ]),
    );

    await cubit.signIn(email: testEmail, password: testPassword);
    await states;
  });

  test('a failure emits an error carrying its message', () async {
    repository.signInResult = const Left(
      ServerFailure(AppStrings.invalidCredentials),
    );
    final states = expectLater(
      cubit.stream,
      emitsInOrder([
        isEmailLoading,
        isA<AuthError>().having(
          (s) => s.message,
          'message',
          AppStrings.invalidCredentials,
        ),
      ]),
    );

    await cubit.signIn(email: testEmail, password: testPassword);
    await states;
  });

  test('closing the Google picker goes back to idle, not an error', () async {
    repository.googleResult = const Left(
      CancelledFailure(AppStrings.signInCancelled),
    );
    final states = expectLater(
      cubit.stream,
      emitsInOrder([
        isA<AuthLoading>().having((s) => s.method, 'method', AuthMethod.google),
        isA<AuthInitial>(),
      ]),
    );

    await cubit.signInWithGoogle();
    await states;
  });

  test('resending the verification email emits a confirmation', () async {
    repository.signInResult = const Right(unverifiedUser);
    final states = expectLater(
      cubit.stream,
      emitsInOrder([isEmailLoading, isA<AuthVerificationEmailSent>()]),
    );

    await cubit.resendVerificationEmail(
      email: testEmail,
      password: testPassword,
    );
    await states;
  });

  test('ignores a second request while one is running', () async {
    await Future.wait([
      cubit.signIn(email: testEmail, password: testPassword),
      cubit.signIn(email: testEmail, password: testPassword),
    ]);

    expect(repository.calls, ['signIn']);
  });

  test('does not throw when a result arrives after close', () async {
    final pending = cubit.signIn(email: testEmail, password: testPassword);
    await cubit.close();

    await expectLater(pending, completes);
  });
}

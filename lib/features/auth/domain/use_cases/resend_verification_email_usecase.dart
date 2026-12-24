import 'package:dartz/dartz.dart';
import 'package:spotify/core/errors/failure.dart';
import 'package:spotify/features/auth/domain/repository/auth_repository.dart';

/// Firebase only sends verification links to a signed-in user, so this signs
/// in with the given credentials, sends the link and signs out again.
class ResendVerificationEmailUsecase {
  final AuthRepository authRepository;
  ResendVerificationEmailUsecase(this.authRepository);

  Future<Either<Failure, void>> call({
    required String email,
    required String password,
  }) async {
    final signInResult = await authRepository.signIn(
      email: email,
      password: password,
    );

    return signInResult.fold<Future<Either<Failure, void>>>(
      (failure) async => Left(failure),
      (_) async {
        final sendResult = await authRepository.sendEmailVerification();
        await authRepository.signOut();
        return sendResult;
      },
    );
  }
}

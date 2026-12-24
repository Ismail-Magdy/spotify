import 'package:dartz/dartz.dart';
import 'package:spotify/core/errors/failure.dart';
import 'package:spotify/features/auth/domain/entities/user_entity.dart';
import 'package:spotify/features/auth/domain/repository/auth_repository.dart';

/// Creates the account, sends a verification email, then signs the user out:
/// access is only granted once the email is verified.
class RegisterUsecase {
  final AuthRepository authRepository;
  RegisterUsecase(this.authRepository);

  Future<Either<Failure, UserEntity>> call({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final result = await authRepository.register(
      fullName: fullName,
      email: email,
      password: password,
    );

    if (result.isRight()) {
      // Best effort: if sending fails, the user can request a new link from
      // the Sign In screen, so the registration itself still succeeds.
      await authRepository.sendEmailVerification();
      await authRepository.signOut();
    }
    return result;
  }
}

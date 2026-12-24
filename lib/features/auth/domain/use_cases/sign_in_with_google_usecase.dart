import 'package:dartz/dartz.dart';
import 'package:spotify/core/errors/failure.dart';
import 'package:spotify/features/auth/domain/entities/user_entity.dart';
import 'package:spotify/features/auth/domain/repository/auth_repository.dart';

/// Google accounts are already verified, so no email check is needed.
class SignInWithGoogleUsecase {
  final AuthRepository authRepository;
  SignInWithGoogleUsecase(this.authRepository);

  Future<Either<Failure, UserEntity>> call() {
    return authRepository.signInWithGoogle();
  }
}

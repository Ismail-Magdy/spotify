import 'package:dartz/dartz.dart';
import 'package:spotify/core/errors/failure.dart';
import 'package:spotify/features/auth/domain/repository/auth_repository.dart';

class SignOutUsecase {
  final AuthRepository authRepository;
  SignOutUsecase(this.authRepository);

  Future<Either<Failure, void>> call() {
    return authRepository.signOut();
  }
}

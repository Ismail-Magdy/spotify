import 'package:dartz/dartz.dart';
import 'package:spotify/core/errors/failure.dart';
import 'package:spotify/core/helpers/app_strings.dart';
import 'package:spotify/features/auth/domain/entities/user_entity.dart';
import 'package:spotify/features/auth/domain/repository/auth_repository.dart';

/// Signs in with email and password. Users whose email isn't verified are
/// signed straight back out and get an [EmailNotVerifiedFailure].
class SignInUsecase {
  final AuthRepository authRepository;
  SignInUsecase(this.authRepository);

  Future<Either<Failure, UserEntity>> call({
    required String email,
    required String password,
  }) async {
    final result = await authRepository.signIn(
      email: email,
      password: password,
    );

    final user = result.fold<UserEntity?>((_) => null, (user) => user);
    if (user == null || user.isEmailVerified) return result;

    await authRepository.signOut();
    return const Left(EmailNotVerifiedFailure(AppStrings.emailNotVerified));
  }
}

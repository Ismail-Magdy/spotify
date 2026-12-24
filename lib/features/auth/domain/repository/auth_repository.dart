import 'package:dartz/dartz.dart';
import 'package:spotify/core/errors/failure.dart';
import 'package:spotify/features/auth/domain/entities/user_entity.dart';

abstract class AuthRepository {
  /// Creates the account and its profile. The new user is signed in after.
  Future<Either<Failure, UserEntity>> register({
    required String fullName,
    required String email,
    required String password,
  });

  Future<Either<Failure, UserEntity>> signIn({
    required String email,
    required String password,
  });

  /// Fails with [CancelledFailure] when the user closes the account picker.
  Future<Either<Failure, UserEntity>> signInWithGoogle();

  /// Sends a verification link to the currently signed-in user.
  Future<Either<Failure, void>> sendEmailVerification();

  Future<Either<Failure, void>> signOut();

  /// The user of the persisted session, if any.
  Future<UserEntity?> getCurrentUser();
}

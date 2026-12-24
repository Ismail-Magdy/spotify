import 'dart:developer';

import 'package:dartz/dartz.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:spotify/core/errors/failure.dart';
import 'package:spotify/core/errors/firebase_failure_mapper.dart';
import 'package:spotify/core/helpers/app_strings.dart';
import 'package:spotify/features/auth/data/data_source/auth_remote_data_source.dart';
import 'package:spotify/features/auth/domain/entities/user_entity.dart';
import 'package:spotify/features/auth/domain/repository/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  AuthRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, UserEntity>> register({
    required String fullName,
    required String email,
    required String password,
  }) {
    return _guard(
      () => remoteDataSource.register(
        fullName: fullName,
        email: email,
        password: password,
      ),
    );
  }

  @override
  Future<Either<Failure, UserEntity>> signIn({
    required String email,
    required String password,
  }) {
    return _guard(
      () => remoteDataSource.signIn(email: email, password: password),
    );
  }

  @override
  Future<Either<Failure, UserEntity>> signInWithGoogle() {
    return _guard(remoteDataSource.signInWithGoogle);
  }

  @override
  Future<Either<Failure, void>> sendEmailVerification() {
    return _guard(remoteDataSource.sendEmailVerification);
  }

  @override
  Future<Either<Failure, void>> signOut() {
    return _guard(remoteDataSource.signOut);
  }

  @override
  Future<UserEntity?> getCurrentUser() {
    return remoteDataSource.getCurrentUser();
  }

  /// Runs [action] and turns anything it throws into a [Failure], so the
  /// layers above only ever deal with `Either`.
  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return const Left(CancelledFailure(AppStrings.signInCancelled));
      }
      // Setup problems (e.g. a missing SHA-1 fingerprint) only surface here.
      log(
        'Google sign-in failed: ${e.code.name} ${e.description ?? ''}',
        name: 'AuthRepository',
      );
      return const Left(ServerFailure(AppStrings.googleSignInFailed));
    } catch (e) {
      log('Auth request failed', error: e, name: 'AuthRepository');
      return Left(FirebaseFailureMapper.map(e));
    }
  }
}

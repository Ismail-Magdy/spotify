import 'package:dartz/dartz.dart';
import 'package:spotify/core/errors/failure.dart';
import 'package:spotify/features/auth/domain/entities/user_entity.dart';
import 'package:spotify/features/auth/domain/repository/auth_repository.dart';
import 'package:spotify/features/auth/domain/use_cases/register_usecase.dart';
import 'package:spotify/features/auth/domain/use_cases/resend_verification_email_usecase.dart';
import 'package:spotify/features/auth/domain/use_cases/sign_in_usecase.dart';
import 'package:spotify/features/auth/domain/use_cases/sign_in_with_google_usecase.dart';
import 'package:spotify/features/auth/domain/use_cases/sign_out_usecase.dart';
import 'package:spotify/features/auth/presentation/bloc/auth_cubit.dart';

const testEmail = 'test@example.com';
const testPassword = 'secret1';

const verifiedUser = UserEntity(
  uid: 'uid-1',
  fullName: 'Test User',
  email: testEmail,
  isEmailVerified: true,
);

const unverifiedUser = UserEntity(
  uid: 'uid-1',
  fullName: 'Test User',
  email: testEmail,
);

/// In-memory [AuthRepository] that records every call made to it.
class FakeAuthRepository implements AuthRepository {
  Either<Failure, UserEntity> registerResult = const Right(unverifiedUser);
  Either<Failure, UserEntity> signInResult = const Right(verifiedUser);
  Either<Failure, UserEntity> googleResult = const Right(verifiedUser);
  Either<Failure, void> sendVerificationResult = const Right(null);
  Either<Failure, void> signOutResult = const Right(null);
  UserEntity? currentUser;

  final List<String> calls = [];

  @override
  Future<Either<Failure, UserEntity>> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    calls.add('register');
    return registerResult;
  }

  @override
  Future<Either<Failure, UserEntity>> signIn({
    required String email,
    required String password,
  }) async {
    calls.add('signIn');
    return signInResult;
  }

  @override
  Future<Either<Failure, UserEntity>> signInWithGoogle() async {
    calls.add('signInWithGoogle');
    return googleResult;
  }

  @override
  Future<Either<Failure, void>> sendEmailVerification() async {
    calls.add('sendEmailVerification');
    return sendVerificationResult;
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    calls.add('signOut');
    return signOutResult;
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    calls.add('getCurrentUser');
    return currentUser;
  }
}

AuthCubit buildAuthCubit(AuthRepository repository) {
  return AuthCubit(
    registerUsecase: RegisterUsecase(repository),
    signInUsecase: SignInUsecase(repository),
    signInWithGoogleUsecase: SignInWithGoogleUsecase(repository),
    resendVerificationEmailUsecase: ResendVerificationEmailUsecase(repository),
    signOutUsecase: SignOutUsecase(repository),
  );
}

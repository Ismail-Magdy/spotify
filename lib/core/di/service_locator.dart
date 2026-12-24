import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:spotify/features/auth/data/data_source/auth_remote_data_source.dart';
import 'package:spotify/features/auth/data/repository/auth_repository_impl.dart';
import 'package:spotify/features/auth/domain/repository/auth_repository.dart';
import 'package:spotify/features/auth/domain/use_cases/get_signed_in_user_usecase.dart';
import 'package:spotify/features/auth/domain/use_cases/register_usecase.dart';
import 'package:spotify/features/auth/domain/use_cases/resend_verification_email_usecase.dart';
import 'package:spotify/features/auth/domain/use_cases/sign_in_usecase.dart';
import 'package:spotify/features/auth/domain/use_cases/sign_in_with_google_usecase.dart';
import 'package:spotify/features/auth/domain/use_cases/sign_out_usecase.dart';
import 'package:spotify/features/auth/presentation/bloc/auth_cubit.dart';

final serviceLocator = GetIt.instance;

Future<void> setupServiceLocator() async {
  // External
  serviceLocator.registerLazySingleton<FirebaseAuth>(
    () => FirebaseAuth.instance,
  );

  serviceLocator.registerLazySingleton<FirebaseFirestore>(
    () => FirebaseFirestore.instance,
  );

  serviceLocator.registerLazySingleton<GoogleSignIn>(
    () => GoogleSignIn.instance,
  );

  // Features
  _setupAuth();
}

void _setupAuth() {
  // Data Source
  serviceLocator.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(
      firebaseAuth: serviceLocator(),
      firebaseFirestore: serviceLocator(),
      googleSignIn: serviceLocator(),
    ),
  );

  // Repository
  serviceLocator.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(serviceLocator()),
  );

  // UseCases
  serviceLocator.registerLazySingleton<RegisterUsecase>(
    () => RegisterUsecase(serviceLocator()),
  );
  serviceLocator.registerLazySingleton<SignInUsecase>(
    () => SignInUsecase(serviceLocator()),
  );
  serviceLocator.registerLazySingleton<SignInWithGoogleUsecase>(
    () => SignInWithGoogleUsecase(serviceLocator()),
  );
  serviceLocator.registerLazySingleton<ResendVerificationEmailUsecase>(
    () => ResendVerificationEmailUsecase(serviceLocator()),
  );
  serviceLocator.registerLazySingleton<SignOutUsecase>(
    () => SignOutUsecase(serviceLocator()),
  );
  serviceLocator.registerLazySingleton<GetSignedInUserUsecase>(
    () => GetSignedInUserUsecase(serviceLocator()),
  );

  // Cubit: a fresh instance for every screen (see AppRouter).
  serviceLocator.registerFactory<AuthCubit>(
    () => AuthCubit(
      registerUsecase: serviceLocator(),
      signInUsecase: serviceLocator(),
      signInWithGoogleUsecase: serviceLocator(),
      resendVerificationEmailUsecase: serviceLocator(),
      signOutUsecase: serviceLocator(),
    ),
  );
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';

import 'package:spotify/features/auth/register/data/data_source/register_remote_data_source.dart';
import 'package:spotify/features/auth/register/data/repository/register_repository_impl.dart';
import 'package:spotify/features/auth/register/domain/repository/register_repository.dart';
import '../../features/auth/register/domain/use_cases/register_usecase.dart';

final serviceLocator = GetIt.instance;

Future<void> setupServiceLocator() async {
  //

  serviceLocator.registerLazySingleton<FirebaseAuth>(
    () => FirebaseAuth.instance,
  );

  serviceLocator.registerLazySingleton<FirebaseFirestore>(
    () => FirebaseFirestore.instance,
  );

  //

  // Data Source
  serviceLocator.registerLazySingleton<RegisterRemoteDataSource>(
    () => RegisterRemoteDataSourceImpl(
      firebaseAuth: serviceLocator(),
      firebaseFirestore: serviceLocator(),
    ),
  );

  // Repository
  serviceLocator.registerLazySingleton<RegisterRepository>(
    () => RegisterRepositoryImpl(serviceLocator()),
  );

  // UseCases
  serviceLocator.registerLazySingleton<RegisterUsecase>(
    () => RegisterUsecase(serviceLocator()),
  );
}

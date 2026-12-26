import 'package:dartz/dartz.dart';
import 'package:spotify/core/errors/failure.dart';
import 'package:spotify/core/errors/firebase_failure_mapper.dart';
import 'package:spotify/features/profile/data/data_source/profile_remote_data_source.dart';
import 'package:spotify/features/profile/domain/entities/user_profile_entity.dart';
import 'package:spotify/features/profile/domain/repository/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSource remoteDataSource;

  ProfileRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, UserProfileEntity>> getProfile() async {
    try {
      return Right(await remoteDataSource.getProfile());
    } catch (error) {
      return Left(FirebaseFailureMapper.map(error));
    }
  }
}

import 'package:dartz/dartz.dart';
import 'package:spotify/core/errors/failure.dart';
import 'package:spotify/features/profile/domain/entities/user_profile_entity.dart';
import 'package:spotify/features/profile/domain/repository/profile_repository.dart';

class GetProfileUsecase {
  final ProfileRepository profileRepository;
  GetProfileUsecase(this.profileRepository);

  Future<Either<Failure, UserProfileEntity>> call() {
    return profileRepository.getProfile();
  }
}

import 'package:dartz/dartz.dart';
import 'package:spotify/core/errors/failure.dart';
import 'package:spotify/features/songs/domain/entities/artist_details_entity.dart';
import 'package:spotify/features/songs/domain/repository/songs_repository.dart';

class GetArtistDetailsUsecase {
  final SongsRepository songsRepository;
  GetArtistDetailsUsecase(this.songsRepository);

  Future<Either<Failure, ArtistDetailsEntity>> call(int artistId) {
    return songsRepository.getArtistDetails(artistId);
  }
}

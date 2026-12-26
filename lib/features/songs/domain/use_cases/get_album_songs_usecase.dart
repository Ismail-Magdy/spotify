import 'package:dartz/dartz.dart';
import 'package:spotify/core/errors/failure.dart';
import 'package:spotify/features/songs/domain/entities/song_entity.dart';
import 'package:spotify/features/songs/domain/repository/songs_repository.dart';

class GetAlbumSongsUsecase {
  final SongsRepository songsRepository;
  GetAlbumSongsUsecase(this.songsRepository);

  Future<Either<Failure, List<SongEntity>>> call(int albumId) {
    return songsRepository.getAlbumSongs(albumId);
  }
}

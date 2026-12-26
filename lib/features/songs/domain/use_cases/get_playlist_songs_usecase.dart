import 'package:dartz/dartz.dart';
import 'package:spotify/core/errors/failure.dart';
import 'package:spotify/features/songs/domain/curated_songs.dart';
import 'package:spotify/features/songs/domain/entities/song_entity.dart';
import 'package:spotify/features/songs/domain/repository/songs_repository.dart';

class GetPlaylistSongsUsecase {
  final SongsRepository songsRepository;
  GetPlaylistSongsUsecase(this.songsRepository);

  Future<Either<Failure, List<SongEntity>>> call() {
    return songsRepository.getSongsByIds(CuratedSongs.playlist);
  }
}

import 'package:dartz/dartz.dart';
import 'package:spotify/core/errors/failure.dart';
import 'package:spotify/core/helpers/app_strings.dart';
import 'package:spotify/features/songs/domain/curated_songs.dart';
import 'package:spotify/features/songs/domain/entities/song_entity.dart';
import 'package:spotify/features/songs/domain/repository/songs_repository.dart';

class GetFeaturedSongUsecase {
  final SongsRepository songsRepository;
  GetFeaturedSongUsecase(this.songsRepository);

  Future<Either<Failure, SongEntity>> call() async {
    final result = await songsRepository.getSongsByIds([CuratedSongs.featured]);
    return result.fold<Either<Failure, SongEntity>>(
      (failure) => Left(failure),
      (songs) => songs.isEmpty
          ? const Left(ServerFailure(AppStrings.couldNotLoadSongs))
          : Right(songs.first),
    );
  }
}

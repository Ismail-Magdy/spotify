import 'package:dartz/dartz.dart';
import 'package:spotify/core/errors/failure.dart';
import 'package:spotify/core/helpers/app_strings.dart';
import 'package:spotify/features/lyrics/data/data_source/lyrics_local_data_source.dart';
import 'package:spotify/features/lyrics/domain/entities/lyrics_entity.dart';
import 'package:spotify/features/lyrics/domain/repository/lyrics_repository.dart';
import 'package:spotify/features/songs/domain/entities/song_entity.dart';

class LyricsRepositoryImpl implements LyricsRepository {
  final LyricsLocalDataSource localDataSource;

  LyricsRepositoryImpl(this.localDataSource);

  @override
  Future<Either<Failure, LyricsEntity>> getLyrics(SongEntity song) async {
    try {
      return Right(await localDataSource.getLyrics(song));
    } catch (_) {
      return const Left(CacheFailure(AppStrings.couldNotLoadLyrics));
    }
  }
}

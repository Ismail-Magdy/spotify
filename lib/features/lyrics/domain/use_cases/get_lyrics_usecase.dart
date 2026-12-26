import 'package:dartz/dartz.dart';
import 'package:spotify/core/errors/failure.dart';
import 'package:spotify/features/lyrics/domain/entities/lyrics_entity.dart';
import 'package:spotify/features/lyrics/domain/repository/lyrics_repository.dart';
import 'package:spotify/features/songs/domain/entities/song_entity.dart';

class GetLyricsUsecase {
  final LyricsRepository lyricsRepository;
  GetLyricsUsecase(this.lyricsRepository);

  Future<Either<Failure, LyricsEntity>> call(SongEntity song) {
    return lyricsRepository.getLyrics(song);
  }
}

import 'package:dartz/dartz.dart';
import 'package:spotify/core/errors/failure.dart';
import 'package:spotify/features/lyrics/domain/entities/lyrics_entity.dart';
import 'package:spotify/features/songs/domain/entities/song_entity.dart';

abstract class LyricsRepository {
  Future<Either<Failure, LyricsEntity>> getLyrics(SongEntity song);
}

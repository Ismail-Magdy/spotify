import 'package:dartz/dartz.dart';
import 'package:spotify/core/errors/failure.dart';
import 'package:spotify/features/songs/domain/entities/song_entity.dart';

abstract class FavoritesRepository {
  Either<Failure, List<SongEntity>> getFavorites();

  Future<Either<Failure, void>> saveFavorites(List<SongEntity> songs);
}

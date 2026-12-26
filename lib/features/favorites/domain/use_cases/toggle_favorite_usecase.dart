import 'package:dartz/dartz.dart';
import 'package:spotify/core/errors/failure.dart';
import 'package:spotify/features/favorites/domain/repository/favorites_repository.dart';
import 'package:spotify/features/songs/domain/entities/song_entity.dart';

/// Likes or unlikes [song] and returns the updated list. Newly liked songs
/// go to the top, like a "recently liked" list.
class ToggleFavoriteUsecase {
  final FavoritesRepository favoritesRepository;
  ToggleFavoriteUsecase(this.favoritesRepository);

  Future<Either<Failure, List<SongEntity>>> call(
    List<SongEntity> favorites,
    SongEntity song,
  ) async {
    final isLiked = favorites.any((liked) => liked.id == song.id);
    final updated = isLiked
        ? favorites.where((liked) => liked.id != song.id).toList()
        : [song, ...favorites];

    final result = await favoritesRepository.saveFavorites(updated);
    return result.map((_) => updated);
  }
}

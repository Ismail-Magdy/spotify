import 'package:dartz/dartz.dart';
import 'package:spotify/core/errors/failure.dart';
import 'package:spotify/features/favorites/domain/repository/favorites_repository.dart';
import 'package:spotify/features/songs/domain/entities/song_entity.dart';

class GetFavoritesUsecase {
  final FavoritesRepository favoritesRepository;
  GetFavoritesUsecase(this.favoritesRepository);

  Either<Failure, List<SongEntity>> call() {
    return favoritesRepository.getFavorites();
  }
}

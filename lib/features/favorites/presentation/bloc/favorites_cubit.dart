import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spotify/features/favorites/domain/use_cases/get_favorites_usecase.dart';
import 'package:spotify/features/favorites/domain/use_cases/toggle_favorite_usecase.dart';
import 'package:spotify/features/songs/domain/entities/song_entity.dart';

part 'favorites_state.dart';

/// App-wide liked songs, so every heart icon stays in sync.
class FavoritesCubit extends Cubit<FavoritesState> {
  FavoritesCubit({
    required GetFavoritesUsecase getFavoritesUsecase,
    required ToggleFavoriteUsecase toggleFavoriteUsecase,
  }) : _getFavoritesUsecase = getFavoritesUsecase,
       _toggleFavoriteUsecase = toggleFavoriteUsecase,
       super(const FavoritesState());

  final GetFavoritesUsecase _getFavoritesUsecase;
  final ToggleFavoriteUsecase _toggleFavoriteUsecase;

  void load() {
    _getFavoritesUsecase().fold(
      (failure) => emit(FavoritesState(errorMessage: failure.message)),
      (songs) => emit(FavoritesState(songs: songs)),
    );
  }

  Future<void> toggle(SongEntity song) async {
    final result = await _toggleFavoriteUsecase(state.songs, song);
    result.fold(
      (failure) => emit(
        FavoritesState(songs: state.songs, errorMessage: failure.message),
      ),
      (songs) => emit(FavoritesState(songs: songs)),
    );
  }
}

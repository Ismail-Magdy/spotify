part of 'favorites_cubit.dart';

class FavoritesState {
  const FavoritesState({this.songs = const [], this.errorMessage});

  final List<SongEntity> songs;
  final String? errorMessage;

  bool isFavorite(String songId) => songs.any((song) => song.id == songId);
}

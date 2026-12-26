part of 'home_cubit.dart';

sealed class HomeState {
  const HomeState();
}

final class HomeLoading extends HomeState {
  const HomeLoading();
}

final class HomeLoaded extends HomeState {
  const HomeLoaded({
    required this.newSongs,
    required this.playlistSongs,
    this.featuredSong,
  });

  final List<SongEntity> newSongs;
  final List<SongEntity> playlistSongs;

  /// Played from the banner. Null if it couldn't be loaded.
  final SongEntity? featuredSong;
}

final class HomeError extends HomeState {
  const HomeError(this.message);

  final String message;
}

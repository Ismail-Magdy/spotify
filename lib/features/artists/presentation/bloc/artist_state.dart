part of 'artist_cubit.dart';

sealed class ArtistState {
  const ArtistState();
}

final class ArtistLoading extends ArtistState {
  const ArtistLoading();
}

final class ArtistLoaded extends ArtistState {
  const ArtistLoaded({
    required this.artist,
    this.selectedAlbumId,
    this.albumSongs = const [],
    this.isLoadingAlbum = false,
    this.errorMessage,
  });

  final ArtistDetailsEntity artist;
  final int? selectedAlbumId;
  final List<SongEntity> albumSongs;
  final bool isLoadingAlbum;

  /// One-off error (e.g. an album failed to load).
  final String? errorMessage;

  /// The songs to list: the selected album's, or the artist's top songs.
  List<SongEntity> get visibleSongs =>
      selectedAlbumId == null ? artist.songs : albumSongs;
}

final class ArtistError extends ArtistState {
  const ArtistError(this.message);

  final String message;
}

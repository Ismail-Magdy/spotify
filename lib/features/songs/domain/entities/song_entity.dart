class SongEntity {
  const SongEntity({
    required this.id,
    required this.title,
    required this.artist,
    required this.artistId,
    required this.album,
    required this.albumId,
    required this.artworkUrl,
    required this.audioUrl,
    required this.duration,
  });

  final String id;
  final String title;
  final String artist;
  final int artistId;
  final String album;
  final int albumId;
  final String artworkUrl;

  /// Streamable audio. With the iTunes catalog this is a 30-second preview.
  final String audioUrl;

  /// Length of the full track, as shown in song lists.
  final Duration duration;
}

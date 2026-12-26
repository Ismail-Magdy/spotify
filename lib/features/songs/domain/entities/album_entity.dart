class AlbumEntity {
  const AlbumEntity({
    required this.id,
    required this.title,
    required this.artworkUrl,
    required this.trackCount,
  });

  final int id;
  final String title;
  final String artworkUrl;
  final int trackCount;
}

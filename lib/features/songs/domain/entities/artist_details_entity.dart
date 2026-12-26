import 'package:spotify/features/songs/domain/entities/album_entity.dart';
import 'package:spotify/features/songs/domain/entities/song_entity.dart';

class ArtistDetailsEntity {
  const ArtistDetailsEntity({
    required this.id,
    required this.name,
    required this.genre,
    required this.imageUrl,
    required this.albums,
    required this.songs,
  });

  final int id;
  final String name;
  final String genre;
  final String imageUrl;
  final List<AlbumEntity> albums;
  final List<SongEntity> songs;

  int get trackCount =>
      albums.fold(0, (total, album) => total + album.trackCount);
}

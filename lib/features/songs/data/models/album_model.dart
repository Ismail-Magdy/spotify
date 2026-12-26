import 'package:spotify/features/songs/data/models/song_model.dart';
import 'package:spotify/features/songs/domain/entities/album_entity.dart';

class AlbumModel extends AlbumEntity {
  const AlbumModel({
    required super.id,
    required super.title,
    required super.artworkUrl,
    required super.trackCount,
  });

  /// Parses an iTunes Lookup result; null for anything that isn't an album.
  static AlbumModel? tryParseItunes(MapType json) {
    if (json["wrapperType"] != "collection") return null;

    return AlbumModel(
      id: (json["collectionId"] as num?)?.toInt() ?? 0,
      title: json["collectionName"] as String? ?? "",
      artworkUrl: SongModel.largeArtwork(json["artworkUrl100"] as String?),
      trackCount: (json["trackCount"] as num?)?.toInt() ?? 0,
    );
  }
}

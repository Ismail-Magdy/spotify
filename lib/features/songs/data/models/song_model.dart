import 'package:spotify/features/songs/domain/entities/song_entity.dart';

typedef MapType = Map<String, dynamic>;

class SongModel extends SongEntity {
  const SongModel({
    required super.id,
    required super.title,
    required super.artist,
    required super.artistId,
    required super.album,
    required super.albumId,
    required super.artworkUrl,
    required super.audioUrl,
    required super.duration,
  });

  factory SongModel.fromEntity(SongEntity song) {
    return SongModel(
      id: song.id,
      title: song.title,
      artist: song.artist,
      artistId: song.artistId,
      album: song.album,
      albumId: song.albumId,
      artworkUrl: song.artworkUrl,
      audioUrl: song.audioUrl,
      duration: song.duration,
    );
  }

  /// Parses an iTunes Search/Lookup result. Returns null for anything that
  /// isn't a playable song (artists, albums, videos, missing previews).
  static SongModel? tryParseItunes(MapType json) {
    final previewUrl = json["previewUrl"] as String?;
    if (json["kind"] != "song" || previewUrl == null) return null;

    return SongModel(
      id: "${json["trackId"]}",
      title: json["trackName"] as String? ?? "",
      artist: json["artistName"] as String? ?? "",
      artistId: (json["artistId"] as num?)?.toInt() ?? 0,
      album: json["collectionName"] as String? ?? "",
      albumId: (json["collectionId"] as num?)?.toInt() ?? 0,
      artworkUrl: largeArtwork(json["artworkUrl100"] as String?),
      audioUrl: previewUrl,
      duration: Duration(
        milliseconds: (json["trackTimeMillis"] as num?)?.toInt() ?? 0,
      ),
    );
  }

  /// iTunes serves any artwork size: swap the 100px thumbnail for 600px.
  static String largeArtwork(String? url) {
    return url?.replaceAll("100x100bb", "600x600bb") ?? "";
  }

  /// Local storage format (liked songs).
  factory SongModel.fromMap(MapType map) {
    return SongModel(
      id: map["id"] as String,
      title: map["title"] as String,
      artist: map["artist"] as String,
      artistId: (map["artist_id"] as num).toInt(),
      album: map["album"] as String,
      albumId: (map["album_id"] as num).toInt(),
      artworkUrl: map["artwork_url"] as String,
      audioUrl: map["audio_url"] as String,
      duration: Duration(milliseconds: (map["duration_ms"] as num).toInt()),
    );
  }

  MapType toMap() {
    return {
      "id": id,
      "title": title,
      "artist": artist,
      "artist_id": artistId,
      "album": album,
      "album_id": albumId,
      "artwork_url": artworkUrl,
      "audio_url": audioUrl,
      "duration_ms": duration.inMilliseconds,
    };
  }
}

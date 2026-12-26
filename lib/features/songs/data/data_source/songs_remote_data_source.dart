import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:spotify/core/errors/exceptions.dart';
import 'package:spotify/features/songs/data/models/album_model.dart';
import 'package:spotify/features/songs/data/models/song_model.dart';
import 'package:spotify/features/songs/domain/entities/artist_details_entity.dart';

abstract class SongsRemoteDataSource {
  Future<List<SongModel>> getSongsByIds(List<String> ids);

  Future<List<SongModel>> searchSongs(String term);

  Future<ArtistDetailsEntity> getArtistDetails(int artistId);

  Future<List<SongModel>> getAlbumSongs(int albumId);
}

/// Public iTunes Search API: no key needed, songs come with 30-second
/// previews and artwork. Docs: https://performance-partners.apple.com/search-api
class SongsRemoteDataSourceImpl implements SongsRemoteDataSource {
  final http.Client client;

  SongsRemoteDataSourceImpl({required this.client});

  static const String _host = "itunes.apple.com";
  static const Duration _timeout = Duration(seconds: 15);
  static const int _searchLimit = 30;

  @override
  Future<List<SongModel>> getSongsByIds(List<String> ids) async {
    final results = await _get("/lookup", {"id": ids.join(",")});
    final byId = {for (final song in _parseSongs(results)) song.id: song};
    // Lookup doesn't keep the requested order: restore it.
    return [for (final id in ids) ?byId[id]];
  }

  @override
  Future<List<SongModel>> searchSongs(String term) async {
    final results = await _get("/search", {
      "term": term,
      "media": "music",
      "entity": "song",
      "limit": "$_searchLimit",
    });
    return _parseSongs(results);
  }

  @override
  Future<ArtistDetailsEntity> getArtistDetails(int artistId) async {
    final [albumResults, songResults] = await Future.wait([
      _get("/lookup", {"id": "$artistId", "entity": "album", "limit": "15"}),
      _get("/lookup", {"id": "$artistId", "entity": "song", "limit": "25"}),
    ]);

    final artist = albumResults.firstWhere(
      (item) => item["wrapperType"] == "artist",
      orElse: () => throw const ServerException("Artist not found"),
    );

    final albums = _uniqueBy(
      albumResults.map(AlbumModel.tryParseItunes).nonNulls,
      (album) => album.title.toLowerCase(),
    );
    final songs = _uniqueBy(
      _parseSongs(songResults),
      (song) => song.title.toLowerCase(),
    );

    return ArtistDetailsEntity(
      id: artistId,
      name: artist["artistName"] as String? ?? "",
      genre: artist["primaryGenreName"] as String? ?? "",
      // iTunes has no artist photos: use their latest artwork instead.
      imageUrl: songs.firstOrNull?.artworkUrl ??
          albums.firstOrNull?.artworkUrl ??
          "",
      albums: albums,
      songs: songs,
    );
  }

  @override
  Future<List<SongModel>> getAlbumSongs(int albumId) async {
    final results = await _get("/lookup", {"id": "$albumId", "entity": "song"});
    return _parseSongs(results);
  }

  Future<List<MapType>> _get(String path, Map<String, String> query) async {
    final response = await client
        .get(Uri.https(_host, path, query))
        .timeout(_timeout);
    if (response.statusCode != 200) {
      throw ServerException("HTTP ${response.statusCode}");
    }

    final body = jsonDecode(utf8.decode(response.bodyBytes));
    if (body is! Map || body["results"] is! List) {
      throw const ServerException("Unexpected response");
    }
    return (body["results"] as List).whereType<MapType>().toList();
  }

  List<SongModel> _parseSongs(List<MapType> results) {
    return results.map(SongModel.tryParseItunes).nonNulls.toList();
  }

  /// iTunes often lists the clean and explicit versions side by side.
  List<T> _uniqueBy<T>(Iterable<T> items, String Function(T) key) {
    final seen = <String>{};
    return items.where((item) => seen.add(key(item))).toList();
  }
}

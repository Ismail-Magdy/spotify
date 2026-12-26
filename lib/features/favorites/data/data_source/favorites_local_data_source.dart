import 'dart:convert';

import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:spotify/features/songs/data/models/song_model.dart';

abstract class FavoritesLocalDataSource {
  List<SongModel> getFavorites();

  Future<void> saveFavorites(List<SongModel> songs);
}

/// Stores liked songs in the app's existing Hydrated (Hive) storage.
class FavoritesLocalDataSourceImpl implements FavoritesLocalDataSource {
  FavoritesLocalDataSourceImpl({required this.storage});

  final Storage storage;

  static const String _key = "favorite_songs";

  @override
  List<SongModel> getFavorites() {
    final raw = storage.read(_key);
    if (raw is! String) return [];
    final list = jsonDecode(raw) as List;
    return list
        .map((item) => SongModel.fromMap(Map<String, dynamic>.from(item)))
        .toList();
  }

  @override
  Future<void> saveFavorites(List<SongModel> songs) {
    return storage.write(
      _key,
      jsonEncode(songs.map((song) => song.toMap()).toList()),
    );
  }
}

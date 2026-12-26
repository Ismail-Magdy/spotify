import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spotify/core/routing/routes.dart';
import 'package:spotify/features/music_player/presentation/bloc/music_player_cubit.dart';
import 'package:spotify/features/songs/domain/entities/song_entity.dart';

extension PlaySongs on BuildContext {
  /// Plays [songs] starting at [index] and opens Now Playing.
  void playSongs(List<SongEntity> songs, int index, {bool openPlayer = true}) {
    read<MusicPlayerCubit>().playQueue(songs, index);
    if (openPlayer) Navigator.pushNamed(this, Routes.musicPlayerScreen);
  }
}

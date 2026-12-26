import 'dart:async';

import 'package:just_audio/just_audio.dart';
import 'package:spotify/features/songs/domain/entities/song_entity.dart';

/// Thin wrapper around just_audio, so only this file knows the plugin.
class AudioPlayerDataSource {
  AudioPlayerDataSource({required this.player});

  final AudioPlayer player;

  Stream<Duration> get positionStream => player.positionStream;
  Stream<Duration?> get durationStream => player.durationStream;
  Stream<bool> get playingStream => player.playingStream;
  Stream<int?> get currentIndexStream => player.currentIndexStream;
  Stream<PlayerException> get errorStream => player.errorStream;

  Stream<bool> get bufferingStream => player.playerStateStream
      .map(
        (state) =>
            state.processingState == ProcessingState.loading ||
            state.processingState == ProcessingState.buffering,
      )
      .distinct();

  Stream<void> get completedStream => player.playerStateStream
      .map((state) => state.processingState == ProcessingState.completed)
      .distinct()
      .where((completed) => completed);

  bool get hasPrevious => player.hasPrevious;

  Future<void> setQueue(List<SongEntity> songs, int index) {
    return player.setAudioSources([
      for (final song in songs)
        AudioSource.uri(Uri.parse(song.audioUrl), tag: song.id),
    ], initialIndex: index);
  }

  /// just_audio's play() only completes when playback stops: don't await it.
  void play() => unawaited(player.play());

  Future<void> pause() => player.pause();

  Future<void> stop() => player.stop();

  Future<void> seek(Duration position, {int? index}) {
    return player.seek(position, index: index);
  }

  Future<void> next() => player.seekToNext();

  Future<void> previous() => player.seekToPrevious();

  Future<void> setShuffle(bool enabled) async {
    if (enabled) await player.shuffle();
    await player.setShuffleModeEnabled(enabled);
  }

  Future<void> setLoopMode(LoopMode mode) => player.setLoopMode(mode);
}

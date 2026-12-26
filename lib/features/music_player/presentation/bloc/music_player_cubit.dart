import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spotify/features/music_player/domain/repository/audio_player_repository.dart';
import 'package:spotify/features/songs/domain/entities/song_entity.dart';

part 'music_player_state.dart';

/// App-wide playback state, shared by Now Playing, Lyrics and the mini
/// player. The transport controls have no business rules of their own, so
/// this talks to the [AudioPlayerRepository] directly instead of through
/// one-line use cases.
class MusicPlayerCubit extends Cubit<MusicPlayerState> {
  MusicPlayerCubit(this._player) : super(const MusicPlayerState()) {
    _subscriptions = [
      _player.positionStream.listen(
        (position) => emit(state.copyWith(position: position)),
      ),
      _player.durationStream.listen(
        (duration) => emit(state.copyWith(duration: duration ?? Duration.zero)),
      ),
      _player.playingStream.listen(
        (isPlaying) => emit(state.copyWith(isPlaying: isPlaying)),
      ),
      _player.bufferingStream.listen(
        (isBuffering) => emit(state.copyWith(isBuffering: isBuffering)),
      ),
      _player.currentIndexStream.listen((index) {
        if (index != null) emit(state.copyWith(currentIndex: index));
      }),
      _player.completedStream.listen((_) => _onQueueCompleted()),
      _player.errorStream.listen(
        (failure) => emit(state.copyWith(errorMessage: failure.message)),
      ),
    ];
  }

  final AudioPlayerRepository _player;
  late final List<StreamSubscription<Object?>> _subscriptions;

  /// Plays [songs] from [index]. Tapping the song that is already loaded
  /// just resumes it instead of restarting.
  Future<void> playQueue(List<SongEntity> songs, int index) async {
    if (songs.isEmpty) return;
    if (_isCurrentQueue(songs) && state.currentIndex == index) {
      if (!state.isPlaying) _player.play();
      return;
    }

    emit(
      state.copyWith(
        queue: List.unmodifiable(songs),
        currentIndex: index,
        position: Duration.zero,
        duration: Duration.zero,
      ),
    );
    final result = await _player.setQueue(songs, index);
    result.fold(
      (failure) => emit(state.copyWith(errorMessage: failure.message)),
      (_) => _player.play(),
    );
  }

  void togglePlayPause() {
    if (!state.hasSong) return;
    state.isPlaying ? _player.pause() : _player.play();
  }

  Future<void> seek(Duration position) => _player.seek(position);

  Future<void> next() => _player.next();

  /// Like most players: restart the song, unless it only just started.
  Future<void> previous() {
    final restart =
        state.position > const Duration(seconds: 3) || !_player.hasPrevious;
    return restart ? _player.seek(Duration.zero) : _player.previous();
  }

  Future<void> toggleShuffle() async {
    final isShuffle = !state.isShuffle;
    emit(state.copyWith(isShuffle: isShuffle));
    await _player.setShuffle(isShuffle);
  }

  /// off → all → one → off
  Future<void> cycleRepeatMode() async {
    final repeatMode =
        PlayerRepeatMode.values[(state.repeatMode.index + 1) %
            PlayerRepeatMode.values.length];
    emit(state.copyWith(repeatMode: repeatMode));
    await _player.setRepeatMode(repeatMode);
  }

  /// Stops playback and forgets the queue (e.g. on sign out).
  Future<void> stop() async {
    await _player.stop();
    emit(
      MusicPlayerState(
        isShuffle: state.isShuffle,
        repeatMode: state.repeatMode,
      ),
    );
  }

  bool _isCurrentQueue(List<SongEntity> songs) {
    if (songs.length != state.queue.length) return false;
    for (var i = 0; i < songs.length; i++) {
      if (songs[i].id != state.queue[i].id) return false;
    }
    return true;
  }

  Future<void> _onQueueCompleted() async {
    // The last song ended (repeat off): rewind and wait for the user.
    await _player.pause();
    await _player.seek(Duration.zero, index: 0);
  }

  @override
  void emit(MusicPlayerState state) {
    if (!isClosed) super.emit(state);
  }

  @override
  Future<void> close() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    return super.close();
  }
}

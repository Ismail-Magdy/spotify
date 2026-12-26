part of 'music_player_cubit.dart';

class MusicPlayerState {
  const MusicPlayerState({
    this.queue = const [],
    this.currentIndex,
    this.isPlaying = false,
    this.isBuffering = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.isShuffle = false,
    this.repeatMode = PlayerRepeatMode.off,
    this.errorMessage,
  });

  final List<SongEntity> queue;
  final int? currentIndex;
  final bool isPlaying;
  final bool isBuffering;
  final Duration position;
  final Duration duration;
  final bool isShuffle;
  final PlayerRepeatMode repeatMode;

  /// One-off error for the UI to show; cleared on the next change.
  final String? errorMessage;

  SongEntity? get currentSong {
    final index = currentIndex;
    if (index == null || index < 0 || index >= queue.length) return null;
    return queue[index];
  }

  bool get hasSong => currentSong != null;

  MusicPlayerState copyWith({
    List<SongEntity>? queue,
    int? currentIndex,
    bool? isPlaying,
    bool? isBuffering,
    Duration? position,
    Duration? duration,
    bool? isShuffle,
    PlayerRepeatMode? repeatMode,
    String? errorMessage,
  }) {
    return MusicPlayerState(
      queue: queue ?? this.queue,
      currentIndex: currentIndex ?? this.currentIndex,
      isPlaying: isPlaying ?? this.isPlaying,
      isBuffering: isBuffering ?? this.isBuffering,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      isShuffle: isShuffle ?? this.isShuffle,
      repeatMode: repeatMode ?? this.repeatMode,
      errorMessage: errorMessage,
    );
  }
}

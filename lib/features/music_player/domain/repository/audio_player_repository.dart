import 'package:dartz/dartz.dart';
import 'package:spotify/core/errors/failure.dart';
import 'package:spotify/features/songs/domain/entities/song_entity.dart';

enum PlayerRepeatMode { off, all, one }

/// Playback engine, independent of the audio plugin behind it.
abstract class AudioPlayerRepository {
  Stream<Duration> get positionStream;
  Stream<Duration?> get durationStream;
  Stream<bool> get playingStream;
  Stream<bool> get bufferingStream;
  Stream<int?> get currentIndexStream;

  /// Fires when the last song of the queue finished playing.
  Stream<void> get completedStream;

  /// Errors raised while streaming, after the queue was loaded.
  Stream<Failure> get errorStream;

  bool get hasPrevious;

  Future<Either<Failure, void>> setQueue(List<SongEntity> songs, int index);

  /// Starts playback without waiting for it to finish.
  void play();
  Future<void> pause();
  Future<void> stop();
  Future<void> seek(Duration position, {int? index});
  Future<void> next();
  Future<void> previous();
  Future<void> setShuffle(bool enabled);
  Future<void> setRepeatMode(PlayerRepeatMode mode);
}

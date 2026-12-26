import 'dart:developer';

import 'package:dartz/dartz.dart';
import 'package:just_audio/just_audio.dart';
import 'package:spotify/core/errors/failure.dart';
import 'package:spotify/core/helpers/app_strings.dart';
import 'package:spotify/features/music_player/data/data_source/audio_player_data_source.dart';
import 'package:spotify/features/music_player/domain/repository/audio_player_repository.dart';
import 'package:spotify/features/songs/domain/entities/song_entity.dart';

class AudioPlayerRepositoryImpl implements AudioPlayerRepository {
  final AudioPlayerDataSource dataSource;

  AudioPlayerRepositoryImpl(this.dataSource);

  @override
  Stream<Duration> get positionStream => dataSource.positionStream;

  @override
  Stream<Duration?> get durationStream => dataSource.durationStream;

  @override
  Stream<bool> get playingStream => dataSource.playingStream;

  @override
  Stream<bool> get bufferingStream => dataSource.bufferingStream;

  @override
  Stream<int?> get currentIndexStream => dataSource.currentIndexStream;

  @override
  Stream<void> get completedStream => dataSource.completedStream;

  @override
  Stream<Failure> get errorStream => dataSource.errorStream.map((error) {
    log('Playback error', error: error, name: 'AudioPlayerRepository');
    return const ServerFailure(AppStrings.couldNotPlaySong);
  });

  @override
  bool get hasPrevious => dataSource.hasPrevious;

  @override
  Future<Either<Failure, void>> setQueue(
    List<SongEntity> songs,
    int index,
  ) async {
    try {
      await dataSource.setQueue(songs, index);
      return const Right(null);
    } on PlayerInterruptedException {
      // A newer queue replaced this one before it finished loading.
      return const Right(null);
    } catch (e) {
      log('Could not load queue', error: e, name: 'AudioPlayerRepository');
      return const Left(ServerFailure(AppStrings.couldNotPlaySong));
    }
  }

  @override
  void play() => dataSource.play();

  @override
  Future<void> pause() => dataSource.pause();

  @override
  Future<void> stop() => dataSource.stop();

  @override
  Future<void> seek(Duration position, {int? index}) {
    return dataSource.seek(position, index: index);
  }

  @override
  Future<void> next() => dataSource.next();

  @override
  Future<void> previous() => dataSource.previous();

  @override
  Future<void> setShuffle(bool enabled) => dataSource.setShuffle(enabled);

  @override
  Future<void> setRepeatMode(PlayerRepeatMode mode) {
    return dataSource.setLoopMode(switch (mode) {
      PlayerRepeatMode.off => LoopMode.off,
      PlayerRepeatMode.all => LoopMode.all,
      PlayerRepeatMode.one => LoopMode.one,
    });
  }
}

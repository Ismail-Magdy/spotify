import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotify/core/errors/failure.dart';
import 'package:spotify/features/music_player/domain/repository/audio_player_repository.dart';
import 'package:spotify/features/music_player/presentation/bloc/music_player_cubit.dart';

import '../../helpers/fake_music_repositories.dart';

void main() {
  late FakeAudioPlayerRepository player;
  late MusicPlayerCubit cubit;

  setUp(() {
    player = FakeAudioPlayerRepository();
    cubit = MusicPlayerCubit(player);
  });

  tearDown(() async {
    await cubit.close();
    await player.dispose();
  });

  test('playQueue loads the queue and starts playing', () async {
    await cubit.playQueue(testSongs, 2);

    expect(player.calls, ['setQueue:2', 'play']);
    expect(cubit.state.currentSong?.id, 'song-3');
  });

  test('tapping the loaded song again resumes instead of restarting',
      () async {
    await cubit.playQueue(testSongs, 2);
    player.calls.clear();

    await cubit.playQueue(List.of(testSongs), 2);

    expect(player.calls, ['play']);
  });

  test('a song that fails to load reports an error', () async {
    player.setQueueResult = const Left(ServerFailure('nope'));

    await cubit.playQueue(testSongs, 0);

    expect(cubit.state.errorMessage, 'nope');
    expect(player.calls, isNot(contains('play')));
  });

  test('player streams update the state', () async {
    await cubit.playQueue(testSongs, 0);

    player.playing.add(true);
    player.duration.add(const Duration(seconds: 30));
    player.position.add(const Duration(seconds: 12));
    player.currentIndex.add(4);
    await pumpEventQueue();

    expect(cubit.state.isPlaying, isTrue);
    expect(cubit.state.duration, const Duration(seconds: 30));
    expect(cubit.state.position, const Duration(seconds: 12));
    expect(cubit.state.currentSong?.id, 'song-5');
  });

  test('previous restarts the song after 3 seconds, else goes back', () async {
    await cubit.playQueue(testSongs, 1);
    player.calls.clear();

    player.position.add(const Duration(seconds: 10));
    await pumpEventQueue();
    await cubit.previous();
    expect(player.calls, ['seek:0']);

    player.position.add(const Duration(seconds: 1));
    await pumpEventQueue();
    await cubit.previous();
    expect(player.calls.last, 'previous');
  });

  test('repeat cycles off → all → one → off', () async {
    await cubit.cycleRepeatMode();
    expect(cubit.state.repeatMode, PlayerRepeatMode.all);
    await cubit.cycleRepeatMode();
    expect(cubit.state.repeatMode, PlayerRepeatMode.one);
    await cubit.cycleRepeatMode();
    expect(cubit.state.repeatMode, PlayerRepeatMode.off);
    expect(player.calls, ['repeat:all', 'repeat:one', 'repeat:off']);
  });

  test('shuffle toggles', () async {
    await cubit.toggleShuffle();
    expect(cubit.state.isShuffle, isTrue);
    await cubit.toggleShuffle();
    expect(cubit.state.isShuffle, isFalse);
  });

  test('the end of the queue rewinds to the first song', () async {
    await cubit.playQueue(testSongs, 5);
    player.calls.clear();

    player.completed.add(null);
    await pumpEventQueue();

    expect(player.calls, ['pause', 'seek:0@0']);
  });

  test('stop forgets the queue but keeps the shuffle setting', () async {
    await cubit.toggleShuffle();
    await cubit.playQueue(testSongs, 0);

    await cubit.stop();

    expect(cubit.state.hasSong, isFalse);
    expect(cubit.state.isShuffle, isTrue);
  });
}

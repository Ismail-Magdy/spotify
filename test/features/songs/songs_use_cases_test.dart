import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotify/core/errors/failure.dart';
import 'package:spotify/core/helpers/app_strings.dart';
import 'package:spotify/features/favorites/domain/use_cases/toggle_favorite_usecase.dart';
import 'package:spotify/features/lyrics/data/data_source/lyrics_local_data_source.dart';
import 'package:spotify/features/lyrics/data/repository/lyrics_repository_impl.dart';
import 'package:spotify/features/lyrics/domain/use_cases/get_lyrics_usecase.dart';
import 'package:spotify/features/songs/data/models/song_model.dart';
import 'package:spotify/features/songs/domain/use_cases/get_featured_song_usecase.dart';
import 'package:spotify/features/songs/domain/use_cases/search_songs_usecase.dart';

import '../../helpers/fake_music_repositories.dart';

void main() {
  group('SearchSongsUsecase', () {
    test('a blank term returns nothing without calling the server', () async {
      final repository = FakeSongsRepository();

      final result = await SearchSongsUsecase(repository)('   ');

      expect(result.getOrElse(() => [testSong(99)]), isEmpty);
      expect(repository.searchedTerms, isEmpty);
    });

    test('the term is trimmed', () async {
      final repository = FakeSongsRepository();

      await SearchSongsUsecase(repository)('  billie ');

      expect(repository.searchedTerms, ['billie']);
    });
  });

  group('GetFeaturedSongUsecase', () {
    test('returns the first song', () async {
      final result = await GetFeaturedSongUsecase(FakeSongsRepository())();

      expect(result.getOrElse(() => testSong(99)).id, testSongs.first.id);
    });

    test('an empty answer is a failure', () async {
      final repository = FakeSongsRepository()..songsResult = const Right([]);

      final result = await GetFeaturedSongUsecase(repository)();

      expect(result, const Left<Failure, Object>(
        ServerFailure(AppStrings.couldNotLoadSongs),
      ));
    });
  });

  group('ToggleFavoriteUsecase', () {
    test('likes a song (newest first) and unlikes it again', () async {
      final repository = InMemoryFavoritesRepository([testSong(1)]);
      final toggle = ToggleFavoriteUsecase(repository);

      final liked = (await toggle([testSong(1)], testSong(2))).getOrElse(
        () => [],
      );
      expect(liked.map((s) => s.id), ['song-2', 'song-1']);
      expect(repository.songs.map((s) => s.id), ['song-2', 'song-1']);

      final unliked = (await toggle(liked, testSong(2))).getOrElse(() => []);
      expect(unliked.map((s) => s.id), ['song-1']);
    });

    test('a failed save is reported and nothing changes', () async {
      final repository = InMemoryFavoritesRepository()
        ..saveResult = const Left(CacheFailure('disk full'));

      final result = await ToggleFavoriteUsecase(repository)([], testSong(1));

      expect(result.isLeft(), isTrue);
      expect(repository.songs, isEmpty);
    });
  });

  group('SongModel', () {
    test('parses an iTunes track and keeps the 600px artwork', () {
      final song = SongModel.tryParseItunes({
        'kind': 'song',
        'trackId': 42,
        'trackName': 'Title',
        'artistName': 'Artist',
        'artistId': 7,
        'collectionName': 'Album',
        'collectionId': 8,
        'artworkUrl100': 'https://x/100x100bb.jpg',
        'previewUrl': 'https://x/preview.m4a',
        'trackTimeMillis': 200000,
      });

      expect(song, isNotNull);
      expect(song!.id, '42');
      expect(song.artworkUrl, contains('600x600bb'));
      expect(song.duration, const Duration(milliseconds: 200000));
    });

    test('skips items that cannot be played', () {
      expect(
        SongModel.tryParseItunes({'kind': 'song', 'trackId': 1}),
        isNull,
      );
      expect(
        SongModel.tryParseItunes({
          'kind': 'music-video',
          'trackId': 1,
          'previewUrl': 'https://x/p.m4v',
        }),
        isNull,
      );
    });

    test('survives a save and load round trip', () {
      final song = testSong(3);
      final copy = SongModel.fromMap(SongModel.fromEntity(song).toMap());

      expect(copy.id, song.id);
      expect(copy.title, song.title);
      expect(copy.artistId, song.artistId);
      expect(copy.duration, song.duration);
    });
  });

  group('Mock lyrics', () {
    test('lines are spread over the 30-second preview, in order', () async {
      final result = await GetLyricsUsecase(
        LyricsRepositoryImpl(MockLyricsLocalDataSource()),
      )(testSong(1));
      final lyrics = result.getOrElse(() => throw StateError('no lyrics'));
      final lines = lyrics.lines;

      expect(lyrics.sections.length, 3);
      expect(lines.first.startTime, Duration.zero);
      expect(lines.last.startTime, lessThan(const Duration(seconds: 30)));
      for (var i = 1; i < lines.length; i++) {
        expect(lines[i].startTime, greaterThan(lines[i - 1].startTime));
      }
      expect(lines.any((line) => line.text.contains('Song 1')), isTrue);
    });

    test('finds the line being sung', () async {
      final lyrics = await MockLyricsLocalDataSource().getLyrics(testSong(1));
      final second = lyrics.lines[1].startTime;

      expect(lyrics.activeLineIndex(Duration.zero), 0);
      expect(lyrics.activeLineIndex(second), 1);
      expect(lyrics.activeLineIndex(const Duration(minutes: 5)),
          lyrics.lines.length - 1);
    });
  });
}

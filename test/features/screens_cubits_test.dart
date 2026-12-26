import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotify/core/errors/failure.dart';
import 'package:spotify/features/artists/presentation/bloc/artist_cubit.dart';
import 'package:spotify/features/discover/presentation/bloc/search_cubit.dart';
import 'package:spotify/features/favorites/domain/use_cases/get_favorites_usecase.dart';
import 'package:spotify/features/favorites/domain/use_cases/toggle_favorite_usecase.dart';
import 'package:spotify/features/favorites/presentation/bloc/favorites_cubit.dart';
import 'package:spotify/features/home/presentation/bloc/home_cubit.dart';
import 'package:spotify/features/profile/data/models/user_profile_model.dart';
import 'package:spotify/features/profile/presentation/bloc/profile_cubit.dart';
import 'package:spotify/features/songs/domain/use_cases/get_album_songs_usecase.dart';
import 'package:spotify/features/songs/domain/use_cases/get_artist_details_usecase.dart';
import 'package:spotify/features/songs/domain/use_cases/get_featured_song_usecase.dart';
import 'package:spotify/features/songs/domain/use_cases/get_new_songs_usecase.dart';
import 'package:spotify/features/songs/domain/use_cases/get_playlist_songs_usecase.dart';
import 'package:spotify/features/songs/domain/use_cases/search_songs_usecase.dart';
import 'package:spotify/features/profile/domain/use_cases/get_profile_usecase.dart';

import '../helpers/fake_music_repositories.dart';

void main() {
  late FakeSongsRepository songs;

  setUp(() => songs = FakeSongsRepository());

  group('HomeCubit', () {
    HomeCubit build() => HomeCubit(
      getNewSongsUsecase: GetNewSongsUsecase(songs),
      getPlaylistSongsUsecase: GetPlaylistSongsUsecase(songs),
      getFeaturedSongUsecase: GetFeaturedSongUsecase(songs),
    );

    test('loads every section', () async {
      final cubit = build();
      await cubit.load();

      final state = cubit.state as HomeLoaded;
      expect(state.newSongs, hasLength(6));
      expect(state.playlistSongs, hasLength(6));
      expect(state.featuredSong?.id, 'song-1');
    });

    test('shows an error when nothing could be loaded', () async {
      songs.songsResult = const Left(OfflineFailure('offline'));
      final cubit = build();
      await cubit.load();

      expect(cubit.state, isA<HomeError>());
      expect((cubit.state as HomeError).message, 'offline');
    });
  });

  group('SearchCubit', () {
    SearchCubit build() => SearchCubit(
      SearchSongsUsecase(songs),
      debounce: const Duration(milliseconds: 20),
    );

    test('waits for typing to pause, then searches once', () async {
      final cubit = build();

      cubit
        ..onQueryChanged('b')
        ..onQueryChanged('bi')
        ..onQueryChanged('bil');
      expect(songs.searchedTerms, isEmpty);

      await Future<void>.delayed(const Duration(milliseconds: 60));

      expect(songs.searchedTerms, ['bil']);
      expect(cubit.state, isA<SearchLoaded>());
      await cubit.close();
    });

    test('clearing the field goes back to idle', () async {
      final cubit = build();
      await cubit.search('billie');

      cubit.onQueryChanged('');

      expect(cubit.state, isA<SearchIdle>());
      await cubit.close();
    });

    test('a failure keeps the term for Retry', () async {
      songs.searchResult = const Left(OfflineFailure('offline'));
      final cubit = build();

      await cubit.search('billie');

      final state = cubit.state as SearchError;
      expect(state.term, 'billie');
      expect(state.message, 'offline');
      await cubit.close();
    });
  });

  group('ArtistCubit', () {
    ArtistCubit build() => ArtistCubit(
      getArtistDetailsUsecase: GetArtistDetailsUsecase(songs),
      getAlbumSongsUsecase: GetAlbumSongsUsecase(songs),
    );

    test('selecting an album lists its songs; again goes back', () async {
      final cubit = build();
      await cubit.load(1);
      expect((cubit.state as ArtistLoaded).visibleSongs, hasLength(6));

      await cubit.selectAlbum(10);
      var state = cubit.state as ArtistLoaded;
      expect(state.selectedAlbumId, 10);
      expect(state.visibleSongs, hasLength(2));

      await cubit.selectAlbum(10);
      state = cubit.state as ArtistLoaded;
      expect(state.selectedAlbumId, isNull);
      expect(state.visibleSongs, hasLength(6));
    });

    test('an album that fails to load keeps the artist page', () async {
      songs.albumResult = const Left(ServerFailure('album failed'));
      final cubit = build();
      await cubit.load(1);

      await cubit.selectAlbum(10);

      final state = cubit.state as ArtistLoaded;
      expect(state.errorMessage, 'album failed');
      expect(state.selectedAlbumId, isNull);
    });
  });

  group('ProfileCubit', () {
    test('loads the profile and the playlist', () async {
      final cubit = ProfileCubit(
        getProfileUsecase: GetProfileUsecase(FakeProfileRepository()),
        getPlaylistSongsUsecase: GetPlaylistSongsUsecase(songs),
      );
      await cubit.load();

      final state = cubit.state as ProfileLoaded;
      expect(state.profile.fullName, 'Test User');
      expect(state.playlistSongs, hasLength(6));
    });

    test('the profile still shows when the playlist fails', () async {
      songs.songsResult = const Left(OfflineFailure('offline'));
      final cubit = ProfileCubit(
        getProfileUsecase: GetProfileUsecase(FakeProfileRepository()),
        getPlaylistSongsUsecase: GetPlaylistSongsUsecase(songs),
      );
      await cubit.load();

      expect((cubit.state as ProfileLoaded).playlistSongs, isEmpty);
    });
  });

  group('UserProfileModel', () {
    test('the Firestore document wins over Firebase Auth', () {
      final model = UserProfileModel.fromSources(
        uid: 'u',
        authName: 'Auth Name',
        authEmail: 'auth@example.com',
        authPhotoUrl: null,
        document: {'full_name': 'Doc Name', 'followers': 5},
      );

      expect(model.fullName, 'Doc Name');
      expect(model.email, 'auth@example.com');
      expect(model.followers, 5);
      expect(model.following, 0);
    });

    test('falls back to the email when there is no name at all', () {
      final model = UserProfileModel.fromSources(
        uid: 'u',
        authName: null,
        authEmail: 'jane@example.com',
        authPhotoUrl: null,
      );

      expect(model.fullName, 'jane');
    });
  });

  group('FavoritesCubit', () {
    test('toggling keeps every heart in sync', () async {
      final repository = InMemoryFavoritesRepository();
      final cubit = FavoritesCubit(
        getFavoritesUsecase: GetFavoritesUsecase(repository),
        toggleFavoriteUsecase: ToggleFavoriteUsecase(repository),
      )..load();

      await cubit.toggle(testSong(1));
      expect(cubit.state.isFavorite('song-1'), isTrue);

      await cubit.toggle(testSong(1));
      expect(cubit.state.isFavorite('song-1'), isFalse);
    });
  });
}

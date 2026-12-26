import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:spotify/core/di/service_locator.dart';
import 'package:spotify/core/errors/failure.dart';
import 'package:spotify/features/artists/presentation/bloc/artist_cubit.dart';
import 'package:spotify/features/discover/presentation/bloc/search_cubit.dart';
import 'package:spotify/features/favorites/domain/repository/favorites_repository.dart';
import 'package:spotify/features/favorites/domain/use_cases/get_favorites_usecase.dart';
import 'package:spotify/features/favorites/domain/use_cases/toggle_favorite_usecase.dart';
import 'package:spotify/features/favorites/presentation/bloc/favorites_cubit.dart';
import 'package:spotify/features/home/presentation/bloc/home_cubit.dart';
import 'package:spotify/features/music_player/domain/repository/audio_player_repository.dart';
import 'package:spotify/features/music_player/presentation/bloc/music_player_cubit.dart';
import 'package:spotify/features/profile/domain/entities/user_profile_entity.dart';
import 'package:spotify/features/profile/domain/repository/profile_repository.dart';
import 'package:spotify/features/profile/domain/use_cases/get_profile_usecase.dart';
import 'package:spotify/features/profile/presentation/bloc/profile_cubit.dart';
import 'package:spotify/features/songs/domain/entities/album_entity.dart';
import 'package:spotify/features/songs/domain/entities/artist_details_entity.dart';
import 'package:spotify/features/songs/domain/entities/song_entity.dart';
import 'package:spotify/features/songs/domain/repository/songs_repository.dart';
import 'package:spotify/features/songs/domain/use_cases/get_album_songs_usecase.dart';
import 'package:spotify/features/songs/domain/use_cases/get_artist_details_usecase.dart';
import 'package:spotify/features/songs/domain/use_cases/get_featured_song_usecase.dart';
import 'package:spotify/features/songs/domain/use_cases/get_new_songs_usecase.dart';
import 'package:spotify/features/songs/domain/use_cases/get_playlist_songs_usecase.dart';
import 'package:spotify/features/songs/domain/use_cases/search_songs_usecase.dart';

/// A test song. Artwork is empty so no network image is requested.
SongEntity testSong(int n, {int artistId = 1}) => SongEntity(
  id: 'song-$n',
  title: 'Song $n',
  artist: 'Artist $artistId',
  artistId: artistId,
  album: 'Album 1',
  albumId: 10,
  artworkUrl: '',
  audioUrl: 'https://example.com/$n.m4a',
  duration: Duration(minutes: 3, seconds: n),
);

final testSongs = [for (var i = 1; i <= 6; i++) testSong(i)];

const testProfile = UserProfileEntity(
  uid: 'uid-1',
  fullName: 'Test User',
  email: 'test@example.com',
  followers: 12,
  following: 34,
);

class FakeSongsRepository implements SongsRepository {
  Either<Failure, List<SongEntity>> songsResult = Right(testSongs);
  Either<Failure, List<SongEntity>> searchResult = Right(testSongs);
  Either<Failure, List<SongEntity>> albumResult = Right(testSongs.take(2).toList());
  Either<Failure, ArtistDetailsEntity> artistResult = Right(
    ArtistDetailsEntity(
      id: 1,
      name: 'Artist 1',
      genre: 'Pop',
      imageUrl: '',
      albums: const [
        AlbumEntity(id: 10, title: 'Album 1', artworkUrl: '', trackCount: 9),
      ],
      songs: testSongs,
    ),
  );

  final List<String> searchedTerms = [];

  @override
  Future<Either<Failure, List<SongEntity>>> getSongsByIds(
    List<String> ids,
  ) async => songsResult;

  @override
  Future<Either<Failure, List<SongEntity>>> searchSongs(String term) async {
    searchedTerms.add(term);
    return searchResult;
  }

  @override
  Future<Either<Failure, ArtistDetailsEntity>> getArtistDetails(
    int artistId,
  ) async => artistResult;

  @override
  Future<Either<Failure, List<SongEntity>>> getAlbumSongs(int albumId) async =>
      albumResult;
}

/// Player that plays nothing: tests push events through the controllers.
class FakeAudioPlayerRepository implements AudioPlayerRepository {
  final position = StreamController<Duration>.broadcast();
  final duration = StreamController<Duration?>.broadcast();
  final playing = StreamController<bool>.broadcast();
  final buffering = StreamController<bool>.broadcast();
  final currentIndex = StreamController<int?>.broadcast();
  final completed = StreamController<void>.broadcast();
  final errors = StreamController<Failure>.broadcast();

  Either<Failure, void> setQueueResult = const Right(null);
  bool previousAvailable = true;
  final List<String> calls = [];

  @override
  Stream<Duration> get positionStream => position.stream;
  @override
  Stream<Duration?> get durationStream => duration.stream;
  @override
  Stream<bool> get playingStream => playing.stream;
  @override
  Stream<bool> get bufferingStream => buffering.stream;
  @override
  Stream<int?> get currentIndexStream => currentIndex.stream;
  @override
  Stream<void> get completedStream => completed.stream;
  @override
  Stream<Failure> get errorStream => errors.stream;
  @override
  bool get hasPrevious => previousAvailable;

  @override
  Future<Either<Failure, void>> setQueue(
    List<SongEntity> songs,
    int index,
  ) async {
    calls.add('setQueue:$index');
    return setQueueResult;
  }

  @override
  void play() => calls.add('play');
  @override
  Future<void> pause() async => calls.add('pause');
  @override
  Future<void> stop() async => calls.add('stop');
  @override
  Future<void> seek(Duration position, {int? index}) async =>
      calls.add('seek:${position.inSeconds}${index == null ? '' : '@$index'}');
  @override
  Future<void> next() async => calls.add('next');
  @override
  Future<void> previous() async => calls.add('previous');
  @override
  Future<void> setShuffle(bool enabled) async => calls.add('shuffle:$enabled');
  @override
  Future<void> setRepeatMode(PlayerRepeatMode mode) async =>
      calls.add('repeat:${mode.name}');

  Future<void> dispose() async {
    for (final controller in [
      position,
      duration,
      playing,
      buffering,
      currentIndex,
      completed,
      errors,
    ]) {
      await controller.close();
    }
  }
}

class FakeProfileRepository implements ProfileRepository {
  Either<Failure, UserProfileEntity> result = const Right(testProfile);

  @override
  Future<Either<Failure, UserProfileEntity>> getProfile() async => result;
}

class InMemoryFavoritesRepository implements FavoritesRepository {
  InMemoryFavoritesRepository([List<SongEntity> initial = const []])
    : songs = List.of(initial);

  List<SongEntity> songs;
  Either<Failure, void> saveResult = const Right(null);

  @override
  Either<Failure, List<SongEntity>> getFavorites() => Right(songs);

  @override
  Future<Either<Failure, void>> saveFavorites(List<SongEntity> songs) async {
    if (saveResult.isRight()) this.songs = List.of(songs);
    return saveResult;
  }
}

/// Fakes behind every music feature, registered like the real app does.
class MusicFakes {
  final songs = FakeSongsRepository();
  final player = FakeAudioPlayerRepository();
  final profile = FakeProfileRepository();
  final favorites = InMemoryFavoritesRepository();

  void register() {
    serviceLocator
      ..registerLazySingleton<MusicPlayerCubit>(
        () => MusicPlayerCubit(player),
        dispose: (cubit) => cubit.close(),
      )
      ..registerFactory<FavoritesCubit>(
        () => FavoritesCubit(
          getFavoritesUsecase: GetFavoritesUsecase(favorites),
          toggleFavoriteUsecase: ToggleFavoriteUsecase(favorites),
        ),
      )
      ..registerFactory<HomeCubit>(
        () => HomeCubit(
          getNewSongsUsecase: GetNewSongsUsecase(songs),
          getPlaylistSongsUsecase: GetPlaylistSongsUsecase(songs),
          getFeaturedSongUsecase: GetFeaturedSongUsecase(songs),
        ),
      )
      ..registerFactory<SearchCubit>(
        () => SearchCubit(SearchSongsUsecase(songs)),
      )
      ..registerFactory<ProfileCubit>(
        () => ProfileCubit(
          getProfileUsecase: GetProfileUsecase(profile),
          getPlaylistSongsUsecase: GetPlaylistSongsUsecase(songs),
        ),
      )
      ..registerFactory<ArtistCubit>(
        () => ArtistCubit(
          getArtistDetailsUsecase: GetArtistDetailsUsecase(songs),
          getAlbumSongsUsecase: GetAlbumSongsUsecase(songs),
        ),
      );
  }
}

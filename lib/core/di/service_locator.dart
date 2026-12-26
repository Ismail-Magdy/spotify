import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:spotify/features/auth/data/data_source/auth_remote_data_source.dart';
import 'package:spotify/features/auth/data/repository/auth_repository_impl.dart';
import 'package:spotify/features/auth/domain/repository/auth_repository.dart';
import 'package:spotify/features/auth/domain/use_cases/get_signed_in_user_usecase.dart';
import 'package:spotify/features/auth/domain/use_cases/register_usecase.dart';
import 'package:spotify/features/auth/domain/use_cases/resend_verification_email_usecase.dart';
import 'package:spotify/features/auth/domain/use_cases/sign_in_usecase.dart';
import 'package:spotify/features/auth/domain/use_cases/sign_in_with_google_usecase.dart';
import 'package:spotify/features/auth/domain/use_cases/sign_out_usecase.dart';
import 'package:spotify/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:spotify/features/artists/presentation/bloc/artist_cubit.dart';
import 'package:spotify/features/discover/presentation/bloc/search_cubit.dart';
import 'package:spotify/features/favorites/data/data_source/favorites_local_data_source.dart';
import 'package:spotify/features/favorites/data/repository/favorites_repository_impl.dart';
import 'package:spotify/features/favorites/domain/repository/favorites_repository.dart';
import 'package:spotify/features/favorites/domain/use_cases/get_favorites_usecase.dart';
import 'package:spotify/features/favorites/domain/use_cases/toggle_favorite_usecase.dart';
import 'package:spotify/features/favorites/presentation/bloc/favorites_cubit.dart';
import 'package:spotify/features/home/presentation/bloc/home_cubit.dart';
import 'package:spotify/features/lyrics/data/data_source/lyrics_local_data_source.dart';
import 'package:spotify/features/lyrics/data/repository/lyrics_repository_impl.dart';
import 'package:spotify/features/lyrics/domain/repository/lyrics_repository.dart';
import 'package:spotify/features/lyrics/domain/use_cases/get_lyrics_usecase.dart';
import 'package:spotify/features/lyrics/presentation/bloc/lyrics_cubit.dart';
import 'package:spotify/features/music_player/data/data_source/audio_player_data_source.dart';
import 'package:spotify/features/music_player/data/repository/audio_player_repository_impl.dart';
import 'package:spotify/features/music_player/domain/repository/audio_player_repository.dart';
import 'package:spotify/features/music_player/presentation/bloc/music_player_cubit.dart';
import 'package:spotify/features/profile/data/data_source/profile_remote_data_source.dart';
import 'package:spotify/features/profile/data/repository/profile_repository_impl.dart';
import 'package:spotify/features/profile/domain/repository/profile_repository.dart';
import 'package:spotify/features/profile/domain/use_cases/get_profile_usecase.dart';
import 'package:spotify/features/profile/presentation/bloc/profile_cubit.dart';
import 'package:spotify/features/songs/data/data_source/songs_remote_data_source.dart';
import 'package:spotify/features/songs/data/repository/songs_repository_impl.dart';
import 'package:spotify/features/songs/domain/repository/songs_repository.dart';
import 'package:spotify/features/songs/domain/use_cases/get_album_songs_usecase.dart';
import 'package:spotify/features/songs/domain/use_cases/get_artist_details_usecase.dart';
import 'package:spotify/features/songs/domain/use_cases/get_featured_song_usecase.dart';
import 'package:spotify/features/songs/domain/use_cases/get_new_songs_usecase.dart';
import 'package:spotify/features/songs/domain/use_cases/get_playlist_songs_usecase.dart';
import 'package:spotify/features/songs/domain/use_cases/search_songs_usecase.dart';

final serviceLocator = GetIt.instance;

/// Call after `HydratedBloc.storage` is set: favorites are saved there.
Future<void> setupServiceLocator() async {
  // External
  serviceLocator.registerLazySingleton<FirebaseAuth>(
    () => FirebaseAuth.instance,
  );

  serviceLocator.registerLazySingleton<FirebaseFirestore>(
    () => FirebaseFirestore.instance,
  );

  serviceLocator.registerLazySingleton<GoogleSignIn>(
    () => GoogleSignIn.instance,
  );

  serviceLocator.registerLazySingleton<http.Client>(http.Client.new);

  serviceLocator.registerLazySingleton<AudioPlayer>(
    AudioPlayer.new,
    dispose: (player) => player.dispose(),
  );

  serviceLocator.registerLazySingleton<Storage>(() => HydratedBloc.storage);

  // Features
  _setupAuth();
  _setupSongs();
  _setupMusicPlayer();
  _setupFavorites();
  _setupLyrics();
  _setupProfile();
  _setupScreens();
}

void _setupSongs() {
  serviceLocator.registerLazySingleton<SongsRemoteDataSource>(
    () => SongsRemoteDataSourceImpl(client: serviceLocator()),
  );
  serviceLocator.registerLazySingleton<SongsRepository>(
    () => SongsRepositoryImpl(serviceLocator()),
  );

  serviceLocator.registerLazySingleton<GetNewSongsUsecase>(
    () => GetNewSongsUsecase(serviceLocator()),
  );
  serviceLocator.registerLazySingleton<GetPlaylistSongsUsecase>(
    () => GetPlaylistSongsUsecase(serviceLocator()),
  );
  serviceLocator.registerLazySingleton<GetFeaturedSongUsecase>(
    () => GetFeaturedSongUsecase(serviceLocator()),
  );
  serviceLocator.registerLazySingleton<SearchSongsUsecase>(
    () => SearchSongsUsecase(serviceLocator()),
  );
  serviceLocator.registerLazySingleton<GetArtistDetailsUsecase>(
    () => GetArtistDetailsUsecase(serviceLocator()),
  );
  serviceLocator.registerLazySingleton<GetAlbumSongsUsecase>(
    () => GetAlbumSongsUsecase(serviceLocator()),
  );
}

void _setupMusicPlayer() {
  serviceLocator.registerLazySingleton<AudioPlayerDataSource>(
    () => AudioPlayerDataSource(player: serviceLocator()),
  );
  serviceLocator.registerLazySingleton<AudioPlayerRepository>(
    () => AudioPlayerRepositoryImpl(serviceLocator()),
  );

  // One player for the whole app (provided above MaterialApp).
  serviceLocator.registerLazySingleton<MusicPlayerCubit>(
    () => MusicPlayerCubit(serviceLocator()),
  );
}

void _setupFavorites() {
  serviceLocator.registerLazySingleton<FavoritesLocalDataSource>(
    () => FavoritesLocalDataSourceImpl(storage: serviceLocator()),
  );
  serviceLocator.registerLazySingleton<FavoritesRepository>(
    () => FavoritesRepositoryImpl(serviceLocator()),
  );

  serviceLocator.registerLazySingleton<GetFavoritesUsecase>(
    () => GetFavoritesUsecase(serviceLocator()),
  );
  serviceLocator.registerLazySingleton<ToggleFavoriteUsecase>(
    () => ToggleFavoriteUsecase(serviceLocator()),
  );

  serviceLocator.registerFactory<FavoritesCubit>(
    () => FavoritesCubit(
      getFavoritesUsecase: serviceLocator(),
      toggleFavoriteUsecase: serviceLocator(),
    ),
  );
}

void _setupLyrics() {
  serviceLocator.registerLazySingleton<LyricsLocalDataSource>(
    MockLyricsLocalDataSource.new,
  );
  serviceLocator.registerLazySingleton<LyricsRepository>(
    () => LyricsRepositoryImpl(serviceLocator()),
  );
  serviceLocator.registerLazySingleton<GetLyricsUsecase>(
    () => GetLyricsUsecase(serviceLocator()),
  );
  serviceLocator.registerFactory<LyricsCubit>(
    () => LyricsCubit(serviceLocator()),
  );
}

void _setupProfile() {
  serviceLocator.registerLazySingleton<ProfileRemoteDataSource>(
    () => ProfileRemoteDataSourceImpl(
      firebaseAuth: serviceLocator(),
      firebaseFirestore: serviceLocator(),
    ),
  );
  serviceLocator.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(serviceLocator()),
  );
  serviceLocator.registerLazySingleton<GetProfileUsecase>(
    () => GetProfileUsecase(serviceLocator()),
  );
  serviceLocator.registerFactory<ProfileCubit>(
    () => ProfileCubit(
      getProfileUsecase: serviceLocator(),
      getPlaylistSongsUsecase: serviceLocator(),
    ),
  );
}

/// Cubits of single screens: a fresh instance each time.
void _setupScreens() {
  serviceLocator.registerFactory<HomeCubit>(
    () => HomeCubit(
      getNewSongsUsecase: serviceLocator(),
      getPlaylistSongsUsecase: serviceLocator(),
      getFeaturedSongUsecase: serviceLocator(),
    ),
  );
  serviceLocator.registerFactory<SearchCubit>(
    () => SearchCubit(serviceLocator()),
  );
  serviceLocator.registerFactory<ArtistCubit>(
    () => ArtistCubit(
      getArtistDetailsUsecase: serviceLocator(),
      getAlbumSongsUsecase: serviceLocator(),
    ),
  );
}

void _setupAuth() {
  // Data Source
  serviceLocator.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(
      firebaseAuth: serviceLocator(),
      firebaseFirestore: serviceLocator(),
      googleSignIn: serviceLocator(),
    ),
  );

  // Repository
  serviceLocator.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(serviceLocator()),
  );

  // UseCases
  serviceLocator.registerLazySingleton<RegisterUsecase>(
    () => RegisterUsecase(serviceLocator()),
  );
  serviceLocator.registerLazySingleton<SignInUsecase>(
    () => SignInUsecase(serviceLocator()),
  );
  serviceLocator.registerLazySingleton<SignInWithGoogleUsecase>(
    () => SignInWithGoogleUsecase(serviceLocator()),
  );
  serviceLocator.registerLazySingleton<ResendVerificationEmailUsecase>(
    () => ResendVerificationEmailUsecase(serviceLocator()),
  );
  serviceLocator.registerLazySingleton<SignOutUsecase>(
    () => SignOutUsecase(serviceLocator()),
  );
  serviceLocator.registerLazySingleton<GetSignedInUserUsecase>(
    () => GetSignedInUserUsecase(serviceLocator()),
  );

  // Cubit: a fresh instance for every screen (see AppRouter).
  serviceLocator.registerFactory<AuthCubit>(
    () => AuthCubit(
      registerUsecase: serviceLocator(),
      signInUsecase: serviceLocator(),
      signInWithGoogleUsecase: serviceLocator(),
      resendVerificationEmailUsecase: serviceLocator(),
      signOutUsecase: serviceLocator(),
    ),
  );
}

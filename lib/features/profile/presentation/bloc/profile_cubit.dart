import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spotify/features/profile/domain/entities/user_profile_entity.dart';
import 'package:spotify/features/profile/domain/use_cases/get_profile_usecase.dart';
import 'package:spotify/features/songs/domain/entities/song_entity.dart';
import 'package:spotify/features/songs/domain/use_cases/get_playlist_songs_usecase.dart';

part 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit({
    required GetProfileUsecase getProfileUsecase,
    required GetPlaylistSongsUsecase getPlaylistSongsUsecase,
  }) : _getProfileUsecase = getProfileUsecase,
       _getPlaylistSongsUsecase = getPlaylistSongsUsecase,
       super(const ProfileLoading());

  final GetProfileUsecase _getProfileUsecase;
  final GetPlaylistSongsUsecase _getPlaylistSongsUsecase;

  Future<void> load() async {
    emit(const ProfileLoading());
    final (profile, playlist) = await (
      _getProfileUsecase(),
      _getPlaylistSongsUsecase(),
    ).wait;

    profile.fold(
      (failure) => emit(ProfileError(failure.message)),
      (profile) => emit(
        ProfileLoaded(
          profile: profile,
          // The playlist is a bonus: show the profile even without it.
          playlistSongs: playlist.getOrElse(() => const []),
        ),
      ),
    );
  }

  @override
  void emit(ProfileState state) {
    if (!isClosed) super.emit(state);
  }
}

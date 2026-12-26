part of 'profile_cubit.dart';

sealed class ProfileState {
  const ProfileState();
}

final class ProfileLoading extends ProfileState {
  const ProfileLoading();
}

final class ProfileLoaded extends ProfileState {
  const ProfileLoaded({required this.profile, required this.playlistSongs});

  final UserProfileEntity profile;
  final List<SongEntity> playlistSongs;
}

final class ProfileError extends ProfileState {
  const ProfileError(this.message);

  final String message;
}

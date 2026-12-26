import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:spotify/core/constants/spacing.dart';
import 'package:spotify/core/helpers/app_strings.dart';
import 'package:spotify/core/routing/routes.dart';
import 'package:spotify/core/themes/app_colors.dart';
import 'package:spotify/core/themes/font_weight_helpers.dart';
import 'package:spotify/core/widgets/app_network_image.dart';
import 'package:spotify/core/widgets/custom_snack_bar.dart';
import 'package:spotify/core/widgets/custom_text.dart';
import 'package:spotify/core/widgets/error_view.dart';
import 'package:spotify/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:spotify/features/music_player/presentation/bloc/music_player_cubit.dart';
import 'package:spotify/features/music_player/presentation/helpers/play_songs.dart';
import 'package:spotify/features/profile/domain/entities/user_profile_entity.dart';
import 'package:spotify/features/profile/presentation/bloc/profile_cubit.dart';
import 'package:spotify/features/songs/presentation/widgets/song_tile.dart';

/// The Profile tab: account header and public playlist. Its menu signs out.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _onAuthStateChanged(BuildContext context, AuthState state) {
    switch (state) {
      case AuthSignedOut():
        context.read<MusicPlayerCubit>().stop();
        Navigator.pushNamedAndRemoveUntil(
          context,
          Routes.loginOrSignupScreen,
          (_) => false,
        );
      case AuthError(:final message):
        showCustomSnackBar(context, message, isError: true);
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: _onAuthStateChanged,
      child: Scaffold(
        body: BlocBuilder<ProfileCubit, ProfileState>(
          builder: (context, state) => switch (state) {
            ProfileLoading() => const Column(
              children: [
                _ProfileHeader(profile: null),
                Expanded(
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryColor,
                    ),
                  ),
                ),
              ],
            ),
            ProfileError(:final message) => Column(
              children: [
                const _ProfileHeader(profile: null),
                Expanded(
                  child: ErrorView(
                    message: message,
                    onRetry: context.read<ProfileCubit>().load,
                  ),
                ),
              ],
            ),
            ProfileLoaded(:final profile, :final playlistSongs) =>
              RefreshIndicator(
                color: AppColors.primaryColor,
                onRefresh: context.read<ProfileCubit>().load,
                child: ListView(
                  padding: .only(bottom: 24.h),
                  children: [
                    _ProfileHeader(profile: profile),
                    verticalSpace(24),
                    Padding(
                      padding: .symmetric(horizontal: 24.w),
                      child: Column(
                        crossAxisAlignment: .start,
                        children: [
                          CustomText(
                            text: AppStrings.publicPlaylists,
                            color: Theme.of(context).colorScheme.onSurface,
                            size: 15,
                            weight: FontWeightHelper.bold,
                          ),
                          verticalSpace(12),
                          for (var i = 0; i < playlistSongs.length; i++)
                            SongTile(
                              song: playlistSongs[i],
                              leading: SongTileLeading.artwork,
                              trailing: SongTileTrailing.options,
                              onTap: () => context.playSongs(playlistSongs, i),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          },
        ),
      ),
    );
  }
}

/// The rounded card at the top. With no [profile] it only shows the bar.
class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.profile});

  final UserProfileEntity? profile;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final profile = this.profile;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: .only(
          bottomLeft: .circular(60.r),
          bottomRight: .circular(60.r),
        ),
      ),
      padding: .only(bottom: profile == null ? 8.h : 24.h),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            SizedBox(
              height: kToolbarHeight,
              child: Row(
                children: [
                  SizedBox(width: 48.w),
                  Expanded(
                    child: CustomText(
                      text: AppStrings.profile,
                      color: colorScheme.onSurface,
                      size: 17,
                      weight: FontWeightHelper.bold,
                    ),
                  ),
                  const _ProfileMenu(),
                ],
              ),
            ),
            if (profile != null) ...[
              _Avatar(photoUrl: profile.photoUrl, name: profile.fullName),
              verticalSpace(14),
              CustomText(
                text: profile.email,
                color: colorScheme.onSurface.withValues(alpha: 0.7),
                size: 12,
                weight: FontWeightHelper.regular,
                overflow: .ellipsis,
              ),
              verticalSpace(8),
              CustomText(
                text: profile.fullName,
                color: colorScheme.onSurface,
                size: 20,
                weight: FontWeightHelper.bold,
                overflow: .ellipsis,
              ),
              verticalSpace(18),
              Row(
                mainAxisAlignment: .spaceEvenly,
                children: [
                  _Stat(count: profile.followers, label: AppStrings.followers),
                  _Stat(count: profile.following, label: AppStrings.following),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProfileMenu extends StatelessWidget {
  const _ProfileMenu();

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<void>(
      icon: Icon(
        Icons.more_vert_rounded,
        color: Theme.of(context).colorScheme.onSurface,
      ),
      itemBuilder: (_) => [
        PopupMenuItem(
          onTap: () => context.read<AuthCubit>().signOut(),
          child: const Row(
            children: [
              Icon(Icons.logout_rounded, color: AppColors.redColor),
              SizedBox(width: 12),
              Text(AppStrings.signOut),
            ],
          ),
        ),
      ],
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.photoUrl, required this.name});

  final String? photoUrl;
  final String name;

  @override
  Widget build(BuildContext context) {
    final size = 93.r;
    final url = photoUrl;
    if (url != null && url.isNotEmpty) {
      return AppNetworkImage(
        url: url,
        width: size,
        height: size,
        borderRadius: .circular(size / 2),
      );
    }
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: AppColors.primaryColor,
      child: CustomText(
        text: name.isEmpty ? '?' : name.characters.first.toUpperCase(),
        color: AppColors.whiteColor,
        size: 36,
        weight: FontWeightHelper.bold,
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.count, required this.label});

  final int count;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        CustomText(
          text: '$count',
          color: colorScheme.onSurface,
          size: 20,
          weight: FontWeightHelper.bold,
        ),
        verticalSpace(2),
        CustomText(
          text: label,
          color: colorScheme.onSurface.withValues(alpha: 0.6),
          size: 14,
          weight: FontWeightHelper.regular,
        ),
      ],
    );
  }
}

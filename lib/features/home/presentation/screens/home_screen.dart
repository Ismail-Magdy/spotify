import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:spotify/core/constants/spacing.dart';
import 'package:spotify/core/themes/app_colors.dart';
import 'package:spotify/core/widgets/error_view.dart';
import 'package:spotify/features/home/presentation/bloc/home_cubit.dart';
import 'package:spotify/features/home/presentation/widgets/featured_banner.dart';
import 'package:spotify/features/home/presentation/widgets/home_app_bar.dart';
import 'package:spotify/features/home/presentation/widgets/home_tabs_section.dart';
import 'package:spotify/features/home/presentation/widgets/playlist_section.dart';
import 'package:spotify/features/music_player/presentation/helpers/play_songs.dart';

/// The Home tab of the main shell.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onSearchTap});

  /// Switches the shell to the Discover tab.
  final VoidCallback onSearchTap;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: HomeAppBar(onSearchTap: onSearchTap),
      body: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) => switch (state) {
          HomeLoading() => const Center(
            child: CircularProgressIndicator(color: AppColors.primaryColor),
          ),
          HomeError(:final message) => ErrorView(
            message: message,
            onRetry: context.read<HomeCubit>().load,
          ),
          HomeLoaded(:final featuredSong, :final newSongs, :final playlistSongs) =>
              RefreshIndicator(
            color: AppColors.primaryColor,
            onRefresh: context.read<HomeCubit>().load,
            child: ListView(
              padding: .only(top: 8.h, bottom: 24.h),
              children: [
                Padding(
                  padding: .symmetric(horizontal: 28.w),
                  child: FeaturedBanner(
                    onTap: switch (featuredSong) {
                      final song? => () => context.playSongs([song], 0),
                      null => null,
                    },
                  ),
                ),
                verticalSpace(32),
                HomeTabsSection(songs: newSongs),
                verticalSpace(32),
                PlaylistSection(songs: playlistSongs),
              ],
            ),
          ),
        },
      ),
    );
  }
}

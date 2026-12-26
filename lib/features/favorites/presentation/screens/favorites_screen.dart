import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:spotify/core/constants/spacing.dart';
import 'package:spotify/core/helpers/app_strings.dart';
import 'package:spotify/core/themes/font_weight_helpers.dart';
import 'package:spotify/core/widgets/custom_text.dart';
import 'package:spotify/features/favorites/presentation/bloc/favorites_cubit.dart';
import 'package:spotify/features/music_player/presentation/helpers/play_songs.dart';
import 'package:spotify/features/songs/presentation/widgets/song_tile.dart';

/// The Favorites tab: every liked song, newest first.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: true,
        scrolledUnderElevation: 0,
        title: CustomText(
          text: AppStrings.likedSongs,
          color: colorScheme.onSurface,
          size: 18,
          weight: FontWeightHelper.bold,
        ),
      ),
      body: BlocBuilder<FavoritesCubit, FavoritesState>(
        builder: (context, state) {
          final songs = state.songs;
          if (songs.isEmpty) {
            final color = colorScheme.onSurface.withValues(alpha: 0.5);
            return Center(
              child: Column(
                mainAxisSize: .min,
                children: [
                  Icon(Icons.favorite_border_rounded, size: 56.r, color: color),
                  verticalSpace(12),
                  CustomText(
                    text: AppStrings.noLikedSongs,
                    color: color,
                    size: 15,
                    weight: FontWeightHelper.medium,
                    maxLines: 3,
                  ),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: .fromLTRB(24.w, 8.h, 16.w, 24.h),
            itemCount: songs.length,
            itemBuilder: (context, index) => SongTile(
              song: songs[index],
              leading: SongTileLeading.artwork,
              onTap: () => context.playSongs(songs, index),
            ),
          );
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:spotify/core/constants/spacing.dart';
import 'package:spotify/core/helpers/duration_extensions.dart';
import 'package:spotify/core/themes/app_colors.dart';
import 'package:spotify/core/themes/font_weight_helpers.dart';
import 'package:spotify/core/widgets/app_network_image.dart';
import 'package:spotify/core/widgets/custom_text.dart';
import 'package:spotify/features/music_player/presentation/bloc/music_player_cubit.dart';
import 'package:spotify/features/songs/domain/entities/song_entity.dart';
import 'package:spotify/features/songs/presentation/widgets/favorite_button.dart';
import 'package:spotify/features/songs/presentation/widgets/song_options_button.dart';

enum SongTileLeading { playButton, artwork }

enum SongTileTrailing { favorite, options }

/// A song row: play button or artwork, title, artist, duration and a heart
/// or "more" menu. The playing song is highlighted in green.
class SongTile extends StatelessWidget {
  const SongTile({
    super.key,
    required this.song,
    required this.onTap,
    this.leading = SongTileLeading.playButton,
    this.trailing = SongTileTrailing.favorite,
  });

  final SongEntity song;
  final VoidCallback onTap;
  final SongTileLeading leading;
  final SongTileTrailing trailing;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isCurrent = context.select<MusicPlayerCubit, bool>(
      (cubit) => cubit.state.currentSong?.id == song.id,
    );

    return InkWell(
      onTap: onTap,
      borderRadius: .circular(12.r),
      child: Padding(
        padding: .symmetric(vertical: 6.h),
        child: Row(
          children: [
            switch (leading) {
              SongTileLeading.playButton => CircleAvatar(
                radius: 18.r,
                backgroundColor: colorScheme.onSurface.withValues(alpha: 0.08),
                child: Icon(
                  Icons.play_arrow_rounded,
                  size: 22.r,
                  color: isCurrent
                      ? AppColors.primaryColor
                      : colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
              SongTileLeading.artwork => AppNetworkImage(
                url: song.artworkUrl,
                width: 46.r,
                height: 46.r,
                borderRadius: .circular(8.r),
              ),
            },
            horizontalSpace(18),
            Expanded(
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  CustomText(
                    text: song.title,
                    color: isCurrent
                        ? AppColors.primaryColor
                        : colorScheme.onSurface,
                    size: 15,
                    weight: FontWeightHelper.bold,
                    textAlign: .start,
                    overflow: .ellipsis,
                  ),
                  verticalSpace(3),
                  CustomText(
                    text: song.artist,
                    color: colorScheme.onSurface.withValues(alpha: 0.6),
                    size: 12,
                    weight: FontWeightHelper.regular,
                    textAlign: .start,
                    overflow: .ellipsis,
                  ),
                ],
              ),
            ),
            horizontalSpace(8),
            CustomText(
              text: song.duration.mmss,
              color: colorScheme.onSurface,
              size: 14,
              weight: FontWeightHelper.regular,
            ),
            horizontalSpace(8),
            switch (trailing) {
              SongTileTrailing.favorite => FavoriteButton(song: song),
              SongTileTrailing.options => SongOptionsButton(
                song: song,
                icon: Icons.more_horiz_rounded,
              ),
            },
          ],
        ),
      ),
    );
  }
}

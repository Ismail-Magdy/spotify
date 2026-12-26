import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:spotify/core/constants/spacing.dart';
import 'package:spotify/core/themes/app_colors.dart';
import 'package:spotify/core/themes/app_theme.dart';
import 'package:spotify/core/themes/font_weight_helpers.dart';
import 'package:spotify/core/widgets/app_network_image.dart';
import 'package:spotify/core/widgets/custom_text.dart';
import 'package:spotify/features/music_player/presentation/widgets/player_controls.dart';
import 'package:spotify/features/music_player/presentation/widgets/seek_bar.dart';
import 'package:spotify/features/songs/domain/entities/song_entity.dart';
import 'package:spotify/features/songs/presentation/widgets/favorite_button.dart';

/// Mini player pinned under the lyrics. It sits on the dark tint, so it
/// always uses the dark theme.
class LyricsPlayerPanel extends StatelessWidget {
  const LyricsPlayerPanel({super.key, required this.song});

  final SongEntity song;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.darkTheme,
      child: Container(
        margin: .fromLTRB(12.w, 0, 12.w, 12.h),
        padding: .fromLTRB(16.w, 12.h, 8.w, 4.h),
        decoration: BoxDecoration(
          color: AppColors.blackColor.withValues(alpha: 0.45),
          borderRadius: .circular(24.r),
        ),
        child: Column(
          mainAxisSize: .min,
          children: [
            Row(
              children: [
                AppNetworkImage(
                  url: song.artworkUrl,
                  width: 48.r,
                  height: 48.r,
                  borderRadius: .circular(10.r),
                ),
                horizontalSpace(12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      CustomText(
                        text: song.title,
                        color: AppColors.whiteColor,
                        size: 16,
                        weight: FontWeightHelper.bold,
                        textAlign: .start,
                        overflow: .ellipsis,
                      ),
                      CustomText(
                        text: song.artist,
                        color: AppColors.whiteColor.withValues(alpha: 0.7),
                        size: 13,
                        weight: FontWeightHelper.regular,
                        textAlign: .start,
                        overflow: .ellipsis,
                      ),
                    ],
                  ),
                ),
                FavoriteButton(song: song),
              ],
            ),
            Padding(
              padding: .only(right: 8.w),
              child: const SeekBar(),
            ),
            const PlayerControls(compact: true),
          ],
        ),
      ),
    );
  }
}

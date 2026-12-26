import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:spotify/core/constants/spacing.dart';
import 'package:spotify/core/themes/app_colors.dart';
import 'package:spotify/core/themes/font_weight_helpers.dart';
import 'package:spotify/core/widgets/app_network_image.dart';
import 'package:spotify/core/widgets/custom_text.dart';
import 'package:spotify/features/songs/domain/entities/song_entity.dart';

/// Tall artwork card with a round play badge, used in the News row.
class SongCard extends StatelessWidget {
  const SongCard({super.key, required this.song, required this.onTap});

  final SongEntity song;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 147.w,
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Stack(
              children: [
                AppNetworkImage(
                  url: song.artworkUrl,
                  width: 147.w,
                  height: 185.h,
                  borderRadius: .circular(30.r),
                ),
                Positioned(
                  right: 12.w,
                  bottom: 10.h,
                  child: CircleAvatar(
                    radius: 15.r,
                    backgroundColor: isDark
                        ? AppColors.darkBottomNavigationBarIconsColor
                        : AppColors.arrowBackCircleColor,
                    child: Icon(
                      Icons.play_arrow_rounded,
                      size: 20.r,
                      color: isDark
                          ? AppColors.lightGreyTextColor
                          : AppColors.blackTextColor,
                    ),
                  ),
                ),
              ],
            ),
            verticalSpace(12),
            CustomText(
              text: song.title,
              color: colorScheme.onSurface,
              size: 16,
              weight: FontWeightHelper.bold,
              textAlign: .start,
              overflow: .ellipsis,
            ),
            verticalSpace(2),
            CustomText(
              text: song.artist,
              color: colorScheme.onSurface.withValues(alpha: 0.6),
              size: 13,
              weight: FontWeightHelper.regular,
              textAlign: .start,
              overflow: .ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

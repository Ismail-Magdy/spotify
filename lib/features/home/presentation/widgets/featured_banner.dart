import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:spotify/core/constants/spacing.dart';
import 'package:spotify/core/helpers/app_images.dart';
import 'package:spotify/core/helpers/app_strings.dart';
import 'package:spotify/core/themes/app_colors.dart';
import 'package:spotify/core/themes/font_weight_helpers.dart';
import 'package:spotify/core/widgets/custom_text.dart';

/// The green "New Album" card, with the artist leaning out of the top.
class FeaturedBanner extends StatelessWidget {
  const FeaturedBanner({super.key, this.onTap});

  /// Plays the featured song; null while it isn't loaded.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        height: 150.h,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: .bottomCenter,
          children: [
            Container(
              height: 120.h,
              decoration: BoxDecoration(
                color: AppColors.primaryColor,
                borderRadius: .circular(30.r),
              ),
              padding: .only(left: 24.w),
              alignment: .centerLeft,
              child: Column(
                mainAxisSize: .min,
                crossAxisAlignment: .start,
                children: [
                  const CustomText(
                    text: AppStrings.newAlbum,
                    color: AppColors.whiteColor,
                    size: 10,
                    weight: FontWeightHelper.medium,
                  ),
                  verticalSpace(4),
                  const CustomText(
                    text: AppStrings.featuredAlbumTitle,
                    color: AppColors.whiteColor,
                    size: 19,
                    weight: FontWeightHelper.bold,
                    textAlign: .start,
                    maxLines: 2,
                  ),
                  verticalSpace(4),
                  const CustomText(
                    text: AppStrings.featuredArtist,
                    color: AppColors.whiteColor,
                    size: 13,
                    weight: FontWeightHelper.regular,
                  ),
                ],
              ),
            ),
            Positioned(
              right: 12.w,
              bottom: 0,
              child: ClipRRect(
                borderRadius: .only(bottomRight: .circular(30.r)),
                child: Image.asset(
                  AppImages.loginBillie,
                  height: 150.h,
                  width: 170.w,
                  fit: BoxFit.cover,
                  alignment: .topCenter,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

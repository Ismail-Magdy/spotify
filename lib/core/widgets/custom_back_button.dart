import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:spotify/core/helpers/app_icons.dart';
import 'package:spotify/core/themes/app_colors.dart';

/// The round back button of the design, adapted to light and dark themes.
class CustomBackButton extends StatelessWidget {
  const CustomBackButton({super.key, this.onTap, this.onImage = false});

  final VoidCallback? onTap;

  /// Use a translucent dark circle when drawn over a photo.
  final bool onImage;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = onImage
        ? AppColors.blackColor.withValues(alpha: 0.35)
        : isDark
        ? AppColors.whiteColor.withValues(alpha: 0.12)
        : AppColors.arrowBackCircleColor;
    final arrowColor = onImage || isDark
        ? AppColors.whiteColor
        : AppColors.blackTextColor;

    return GestureDetector(
      onTap: onTap ?? () => Navigator.maybePop(context),
      child: CircleAvatar(
        radius: 16.r,
        backgroundColor: background,
        child: SvgPicture.asset(
          AppIcons.arrowBack,
          colorFilter: ColorFilter.mode(arrowColor, BlendMode.srcIn),
        ),
      ),
    );
  }
}

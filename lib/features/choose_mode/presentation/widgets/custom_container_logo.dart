import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:spotify/core/constants/spacing.dart';
import 'package:spotify/core/themes/app_colors.dart';
import 'package:spotify/core/widgets/custom_text.dart';

class CustomContainerLogo extends StatelessWidget {
  const CustomContainerLogo({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });
  final String icon;
  final String title;
  final void Function()? onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: .all(20.h),
            height: 71.h,
            width: 71.w,
            decoration: BoxDecoration(
              color: AppColors.iconBackgroundColor,
              shape: .circle,
            ),
            child: SvgPicture.asset(icon),
          ),
        ),
        verticalSpace(17),
        CustomText(
          text: title,
          color: AppColors.mainWhiteTextColor,
          size: 17,
          weight: .w500,
        ),
      ],
    );
  }
}

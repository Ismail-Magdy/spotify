import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:spotify/core/helpers/app_strings.dart';
import 'package:spotify/core/themes/app_colors.dart';
import 'package:spotify/core/themes/font_weight_helpers.dart';
import 'package:spotify/core/widgets/custom_text.dart';

class CustomDivider extends StatelessWidget {
  const CustomDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: .spaceBetween,
      children: [
        Container(
          width: 150.w,
          height: 1.h,
          decoration: BoxDecoration(color: AppColors.greyColor),
        ),
        CustomText(
          text: AppStrings.or,
          color: Theme.of(context).colorScheme.onSurface,
          size: 14,
          weight: FontWeightHelper.regular,
        ),
        Container(
          width: 150.w,
          height: 1.h,
          decoration: BoxDecoration(color: AppColors.greyColor),
        ),
      ],
    );
  }
}

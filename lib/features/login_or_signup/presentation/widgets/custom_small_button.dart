import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:spotify/core/themes/app_colors.dart';
import 'package:spotify/core/themes/font_weight_helpers.dart';
import 'package:spotify/core/widgets/custom_text.dart';

class CustomSmallButton extends StatelessWidget {
  const CustomSmallButton({
    super.key,
    required this.text,
    required this.textColor,
    required this.buttonColor,
    required this.isBorder,
    required this.onTap,
  });
  final String text;
  final Color textColor;
  final Color buttonColor;
  final bool isBorder;
  final void Function()? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 73.h,
        width: 147.w,
        decoration: BoxDecoration(
          color: buttonColor,
          borderRadius: .circular(30.r),
          border: .all(
            width: 2,
            color: isBorder
                ? AppColors.primaryColor
                : AppColors.transparentColor,
          ),
        ),
        child: Center(
          child: CustomText(
            text: text,
            color: textColor,
            size: 19,
            weight: FontWeightHelper.medium,
          ),
        ),
      ),
    );
  }
}

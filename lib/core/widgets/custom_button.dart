import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:spotify/core/themes/app_colors.dart';
import 'package:spotify/core/themes/font_weight_helpers.dart';
import 'package:spotify/core/widgets/custom_text.dart';

class CustomButton extends StatelessWidget {
  const CustomButton({super.key, required this.text, this.onPressed});
  final String text;
  final void Function()? onPressed;

  @override
  Widget build(BuildContext context) {
    return MaterialButton(
      color: AppColors.primaryColor,
      minWidth: .infinity,
      height: 92.h,
      shape: RoundedRectangleBorder(borderRadius: .circular(30.r)),
      onPressed: onPressed,
      child: CustomText(
        text: text,
        color: AppColors.mainWhiteTextColor,
        size: 22.sp,
        weight: FontWeightHelper.bold,
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:spotify/core/themes/app_colors.dart';
import 'package:spotify/core/themes/font_weight_helpers.dart';
import 'package:spotify/core/widgets/custom_text.dart';

class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
  });
  final String text;
  final void Function()? onPressed;

  /// Shows a spinner and ignores taps, e.g. while a request is in flight.
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return MaterialButton(
      color: AppColors.primaryColor,
      // Keep the brand color while loading instead of the greyed-out look.
      disabledColor: isLoading ? AppColors.primaryColor : null,
      minWidth: .infinity,
      height: 92.h,
      shape: RoundedRectangleBorder(borderRadius: .circular(30.r)),
      onPressed: isLoading ? null : onPressed,
      child: isLoading
          ? SizedBox.square(
              dimension: 28.r,
              child: const CircularProgressIndicator(
                strokeWidth: 3,
                color: AppColors.mainWhiteTextColor,
              ),
            )
          : CustomText(
              text: text,
              color: AppColors.mainWhiteTextColor,
              size: 22,
              weight: FontWeightHelper.bold,
            ),
    );
  }
}

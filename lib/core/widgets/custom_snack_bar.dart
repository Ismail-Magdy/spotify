import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:spotify/core/themes/app_colors.dart';
import 'package:spotify/core/themes/font_weight_helpers.dart';
import 'package:spotify/core/widgets/custom_text.dart';

/// Replaces any visible snack bar, so repeated errors don't queue up.
void showCustomSnackBar(
  BuildContext context,
  String message, {
  bool isError = false,
}) {
  final colorScheme = Theme.of(context).colorScheme;

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? colorScheme.error : colorScheme.primary,
        shape: RoundedRectangleBorder(borderRadius: .circular(16.r)),
        content: CustomText(
          text: message,
          color: AppColors.mainWhiteTextColor,
          size: 14,
          weight: FontWeightHelper.medium,
          maxLines: 3,
          textAlign: .start,
        ),
      ),
    );
}

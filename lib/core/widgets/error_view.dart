import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:spotify/core/constants/spacing.dart';
import 'package:spotify/core/helpers/app_strings.dart';
import 'package:spotify/core/themes/app_colors.dart';
import 'package:spotify/core/themes/font_weight_helpers.dart';
import 'package:spotify/core/widgets/custom_text.dart';

/// Centered message with an optional Retry action.
class ErrorView extends StatelessWidget {
  const ErrorView({
    super.key,
    required this.message,
    this.onRetry,
    this.icon = Icons.wifi_off_rounded,
  });

  final String message;
  final VoidCallback? onRetry;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: .symmetric(horizontal: 32.w, vertical: 24.h),
        child: Column(
          mainAxisSize: .min,
          children: [
            Icon(
              icon,
              size: 48.r,
              color: colorScheme.onSurface.withValues(alpha: 0.4),
            ),
            verticalSpace(12),
            CustomText(
              text: message,
              color: colorScheme.onSurface.withValues(alpha: 0.7),
              size: 15,
              weight: FontWeightHelper.medium,
              maxLines: 4,
            ),
            if (onRetry != null) ...[
              verticalSpace(16),
              OutlinedButton(
                onPressed: onRetry,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primaryColor,
                  side: const BorderSide(color: AppColors.primaryColor),
                  shape: const StadiumBorder(),
                ),
                child: const Text(AppStrings.retry),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

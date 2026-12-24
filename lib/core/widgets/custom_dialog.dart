import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:spotify/core/constants/spacing.dart';
import 'package:spotify/core/themes/app_colors.dart';
import 'package:spotify/core/themes/font_weight_helpers.dart';
import 'package:spotify/core/widgets/custom_text.dart';

/// Shows a centered [CustomDialog]. The dialog closes itself before running
/// the tapped action, so actions can safely navigate or show other UI.
Future<void> showCustomDialog(
  BuildContext context, {
  required IconData icon,
  required String title,
  required String message,
  required String primaryActionText,
  VoidCallback? onPrimaryAction,
  String? secondaryActionText,
  VoidCallback? onSecondaryAction,
  bool barrierDismissible = true,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (_) => CustomDialog(
      icon: icon,
      title: title,
      message: message,
      primaryActionText: primaryActionText,
      onPrimaryAction: onPrimaryAction,
      secondaryActionText: secondaryActionText,
      onSecondaryAction: onSecondaryAction,
    ),
  );
}

class CustomDialog extends StatelessWidget {
  const CustomDialog({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.primaryActionText,
    this.onPrimaryAction,
    this.secondaryActionText,
    this.onSecondaryAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String primaryActionText;
  final VoidCallback? onPrimaryAction;
  final String? secondaryActionText;
  final VoidCallback? onSecondaryAction;

  void _closeThen(BuildContext context, VoidCallback? action) {
    Navigator.pop(context);
    action?.call();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Dialog(
      backgroundColor: colorScheme.surface,
      surfaceTintColor: AppColors.transparentColor,
      insetPadding: .symmetric(horizontal: 32.w),
      shape: RoundedRectangleBorder(borderRadius: .circular(28.r)),
      child: Padding(
        padding: .fromLTRB(24.w, 28.h, 24.w, 16.h),
        child: Column(
          mainAxisSize: .min,
          children: [
            CircleAvatar(
              radius: 32.r,
              backgroundColor: colorScheme.primary.withValues(alpha: 0.12),
              child: Icon(icon, color: colorScheme.primary, size: 32.r),
            ),
            verticalSpace(18),
            CustomText(
              text: title,
              color: colorScheme.onSurface,
              size: 20,
              weight: FontWeightHelper.bold,
              maxLines: 2,
            ),
            verticalSpace(10),
            CustomText(
              text: message,
              color: colorScheme.onSurface.withValues(alpha: 0.75),
              size: 14,
              weight: FontWeightHelper.regular,
              maxLines: 6,
            ),
            verticalSpace(24),
            MaterialButton(
              color: colorScheme.primary,
              minWidth: .infinity,
              height: 52.h,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: .circular(30.r)),
              onPressed: () => _closeThen(context, onPrimaryAction),
              child: CustomText(
                text: primaryActionText,
                color: colorScheme.onPrimary,
                size: 16,
                weight: FontWeightHelper.bold,
              ),
            ),
            if (secondaryActionText != null) ...[
              verticalSpace(4),
              TextButton(
                onPressed: () => _closeThen(context, onSecondaryAction),
                child: CustomText(
                  text: secondaryActionText!,
                  color: colorScheme.onSurface,
                  size: 15,
                  weight: FontWeightHelper.medium,
                ),
              ),
            ] else
              verticalSpace(8),
          ],
        ),
      ),
    );
  }
}

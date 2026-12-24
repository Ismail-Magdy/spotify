import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:spotify/core/constants/spacing.dart';
import 'package:spotify/core/helpers/app_images.dart';
import 'package:spotify/core/helpers/app_strings.dart';
import 'package:spotify/core/routing/routes.dart';
import 'package:spotify/core/themes/app_colors.dart';
import 'package:spotify/core/themes/font_weight_helpers.dart';
import 'package:spotify/core/widgets/custom_button.dart';
import 'package:spotify/core/widgets/custom_snack_bar.dart';
import 'package:spotify/core/widgets/custom_text.dart';
import 'package:spotify/features/auth/presentation/bloc/auth_cubit.dart';

/// Placeholder destination after signing in, until the real Home is built.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _onAuthStateChanged(BuildContext context, AuthState state) {
    switch (state) {
      case AuthSignedOut():
        Navigator.pushNamedAndRemoveUntil(
          context,
          Routes.loginOrSignupScreen,
          (_) => false,
        );
      case AuthError(:final message):
        showCustomSnackBar(context, message, isError: true);
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: _onAuthStateChanged,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          centerTitle: true,
          title: Image.asset(AppImages.logoIcon, height: 33.h, width: 108.w),
        ),
        body: Center(
          child: Padding(
            padding: .symmetric(horizontal: 28.w),
            child: Column(
              mainAxisSize: .min,
              children: [
                CustomText(
                  text: AppStrings.youAreSignedIn,
                  color: Theme.of(context).colorScheme.onSurface,
                  size: 26,
                  weight: FontWeightHelper.bold,
                ),
                verticalSpace(12),
                CustomText(
                  text: AppStrings.homeComingSoon,
                  color: AppColors.greyTextColor,
                  size: 16,
                  weight: FontWeightHelper.regular,
                ),
                verticalSpace(40),
                CustomButton(
                  text: AppStrings.signOut,
                  onPressed: () => context.read<AuthCubit>().signOut(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

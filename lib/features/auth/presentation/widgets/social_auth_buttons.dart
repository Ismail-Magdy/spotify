import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:spotify/core/constants/spacing.dart';
import 'package:spotify/core/helpers/app_icons.dart';
import 'package:spotify/core/helpers/app_strings.dart';
import 'package:spotify/core/widgets/custom_dialog.dart';
import 'package:spotify/features/auth/presentation/bloc/auth_cubit.dart';

/// Google and Apple sign-in buttons, shared by the Sign In and Register
/// screens. Needs an [AuthCubit] above it.
class SocialAuthButtons extends StatelessWidget {
  const SocialAuthButtons({super.key});

  void _showAppleComingSoonDialog(BuildContext context) {
    showCustomDialog(
      context,
      icon: Icons.apple,
      title: AppStrings.comingSoon,
      message: AppStrings.appleSignInComingSoon,
      primaryActionText: AppStrings.ok,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        final isBusy = state is AuthLoading;
        final isGoogleLoading =
            state is AuthLoading && state.method == AuthMethod.google;

        return Row(
          mainAxisAlignment: .center,
          children: [
            _SocialButton(
              tooltip: AppStrings.continueWithGoogle,
              isLoading: isGoogleLoading,
              onTap: isBusy
                  ? null
                  : () => context.read<AuthCubit>().signInWithGoogle(),
              child: SvgPicture.asset(AppIcons.googleIcon),
            ),
            // The 48px tap targets add ~20px around the icons: 38 + 20 keeps
            // the original 58px gap between them.
            horizontalSpace(38),
            _SocialButton(
              tooltip: AppStrings.continueWithApple,
              onTap: isBusy ? null : () => _showAppleComingSoonDialog(context),
              child: SvgPicture.asset(
                AppIcons.appleIcon,
                // The asset is dark grey: tint it to stay visible in dark mode.
                colorFilter: ColorFilter.mode(
                  Theme.of(context).colorScheme.onSurface,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.tooltip,
    required this.onTap,
    required this.child,
    this.isLoading = false,
  });

  final String tooltip;
  final VoidCallback? onTap;
  final Widget child;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkResponse(
        onTap: onTap,
        radius: 30.r,
        child: SizedBox.square(
          dimension: 48.r,
          child: Center(
            child: isLoading
                ? SizedBox.square(
                    dimension: 26.r,
                    child: const CircularProgressIndicator(strokeWidth: 2.5),
                  )
                : child,
          ),
        ),
      ),
    );
  }
}

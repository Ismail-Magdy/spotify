import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:spotify/core/constants/spacing.dart';
import 'package:spotify/core/helpers/app_strings.dart';
import 'package:spotify/core/helpers/app_validators.dart';
import 'package:spotify/core/routing/routes.dart';
import 'package:spotify/core/themes/app_colors.dart';
import 'package:spotify/core/themes/font_weight_helpers.dart';
import 'package:spotify/core/widgets/custom_app_bar_for_auth.dart';
import 'package:spotify/core/widgets/custom_button.dart';
import 'package:spotify/core/widgets/custom_dialog.dart';
import 'package:spotify/core/widgets/custom_divider.dart';
import 'package:spotify/core/widgets/custom_snack_bar.dart';
import 'package:spotify/core/widgets/custom_text.dart';
import 'package:spotify/core/widgets/custom_text_field.dart';
import 'package:spotify/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:spotify/features/auth/presentation/widgets/social_auth_buttons.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key, this.initialEmail});

  /// Prefills the email field, e.g. right after registration.
  final String? initialEmail;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController = TextEditingController(
    text: widget.initialEmail,
  );
  final TextEditingController _passwordController = TextEditingController();
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _signIn() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      // From now on, re-validate while typing so errors clear once fixed.
      setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
      return;
    }
    context.read<AuthCubit>().signIn(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
  }

  void _onAuthStateChanged(BuildContext context, AuthState state) {
    switch (state) {
      case AuthSignedIn():
        Navigator.pushNamedAndRemoveUntil(
          context,
          Routes.homeScreen,
          (_) => false,
        );
      case AuthEmailNotVerified(:final email):
        _showEmailNotVerifiedDialog(email);
      case AuthVerificationEmailSent(:final email):
        showCustomSnackBar(context, AppStrings.verificationEmailResent(email));
      case AuthError(:final message):
        showCustomSnackBar(context, message, isError: true);
      default:
        break;
    }
  }

  void _showEmailNotVerifiedDialog(String email) {
    showCustomDialog(
      context,
      icon: Icons.mark_email_unread_outlined,
      title: AppStrings.emailNotVerifiedTitle,
      message: AppStrings.emailNotVerifiedMessage(email),
      primaryActionText: AppStrings.resendEmail,
      onPrimaryAction: () => context.read<AuthCubit>().resendVerificationEmail(
        email: email,
        password: _passwordController.text,
      ),
      secondaryActionText: AppStrings.ok,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;

    return Scaffold(
      appBar: const CustomAppBarForAuth(),
      body: BlocListener<AuthCubit, AuthState>(
        listener: _onAuthStateChanged,
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: .symmetric(horizontal: 28.w),
              child: Form(
                key: _formKey,
                autovalidateMode: _autovalidateMode,
                child: AutofillGroup(
                  child: Column(
                    children: [
                      //
                      verticalSpace(70),
                      //
                      CustomText(
                        text: AppStrings.signIn,
                        color: textColor,
                        size: 30,
                        weight: FontWeightHelper.bold,
                      ),
                      //
                      verticalSpace(20),
                      // Two Texts (Wrap: no overflow with large font sizes)
                      Wrap(
                        alignment: .center,
                        crossAxisAlignment: .center,
                        children: [
                          CustomText(
                            text: AppStrings.ifYouNeedAnySupport,
                            color: textColor,
                            size: 12,
                            weight: FontWeightHelper.regular,
                          ),
                          CustomText(
                            text: AppStrings.clickHere,
                            color: AppColors.primaryColor,
                            size: 14,
                            weight: FontWeightHelper.regular,
                          ),
                        ],
                      ),
                      //
                      verticalSpace(35),
                      //
                      CustomTextField(
                        controller: _emailController,
                        isPassword: false,
                        hintText: AppStrings.enterEmail,
                        keyboardType: .emailAddress,
                        validator: AppValidators.email,
                        autofillHints: const [AutofillHints.email],
                      ),
                      //
                      verticalSpace(16),
                      //
                      CustomTextField(
                        controller: _passwordController,
                        hintText: AppStrings.password,
                        isPassword: true,
                        keyboardType: .text,
                        validator: AppValidators.password,
                        textInputAction: .done,
                        onFieldSubmitted: (_) => _signIn(),
                        autofillHints: const [AutofillHints.password],
                      ),
                      //
                      verticalSpace(18),
                      //
                      Align(
                        alignment: .centerLeft,
                        child: CustomText(
                          text: AppStrings.recoveryPassword,
                          color: textColor,
                          size: 14,
                          weight: FontWeightHelper.medium,
                        ),
                      ),
                      //
                      verticalSpace(20),
                      //
                      BlocBuilder<AuthCubit, AuthState>(
                        builder: (context, state) => CustomButton(
                          text: AppStrings.signIn,
                          isLoading:
                              state is AuthLoading &&
                              state.method == AuthMethod.email,
                          onPressed: state is AuthLoading ? null : _signIn,
                        ),
                      ),
                      //
                      verticalSpace(31),
                      //
                      const CustomDivider(),
                      //
                      verticalSpace(35),
                      // Google & Apple
                      const SocialAuthButtons(),
                      //
                      verticalSpace(55),
                      //
                      // Two Texts (Wrap: no overflow with large font sizes)
                      Wrap(
                        alignment: .center,
                        crossAxisAlignment: .center,
                        children: [
                          CustomText(
                            text: AppStrings.notAMember,
                            color: textColor,
                            size: 12,
                            weight: FontWeightHelper.medium,
                          ),
                          GestureDetector(
                            // Replace, so Register <-> Sign In doesn't keep
                            // stacking screens.
                            onTap: () => Navigator.pushReplacementNamed(
                              context,
                              Routes.registerScreen,
                            ),
                            child: CustomText(
                              text: AppStrings.registerNow,
                              color: AppColors.blueColor,
                              size: 14,
                              weight: FontWeightHelper.medium,
                            ),
                          ),
                        ],
                      ),
                      //
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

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

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _register() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      // From now on, re-validate while typing so errors clear once fixed.
      setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
      return;
    }
    context.read<AuthCubit>().register(
      fullName: _fullNameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
  }

  void _onAuthStateChanged(BuildContext context, AuthState state) {
    switch (state) {
      case AuthRegistered(:final email):
        _showVerifyEmailDialog(email);
      case AuthSignedIn():
        Navigator.pushNamedAndRemoveUntil(
          context,
          Routes.homeScreen,
          (_) => false,
        );
      case AuthError(:final message):
        showCustomSnackBar(context, message, isError: true);
      default:
        break;
    }
  }

  Future<void> _showVerifyEmailDialog(String email) async {
    await showCustomDialog(
      context,
      icon: Icons.mark_email_read_outlined,
      title: AppStrings.verifyYourEmail,
      message: AppStrings.verificationEmailSent(email),
      primaryActionText: AppStrings.goToSignIn,
      barrierDismissible: false,
    );
    if (!mounted) return;
    // However the dialog was closed (button or back), continue to Sign In.
    Navigator.pushReplacementNamed(
      context,
      Routes.signInScreen,
      arguments: email,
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
                      verticalSpace(20),
                      //
                      CustomText(
                        text: AppStrings.register,
                        color: textColor,
                        size: 30,
                        weight: FontWeightHelper.bold,
                      ),
                      //
                      verticalSpace(15),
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
                      verticalSpace(25),
                      //
                      CustomTextField(
                        controller: _fullNameController,
                        isPassword: false,
                        hintText: AppStrings.fullName,
                        keyboardType: .name,
                        validator: AppValidators.fullName,
                        autofillHints: const [AutofillHints.name],
                      ),
                      //
                      verticalSpace(15),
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
                      verticalSpace(15),
                      //
                      CustomTextField(
                        controller: _passwordController,
                        hintText: AppStrings.password,
                        isPassword: true,
                        keyboardType: .text,
                        validator: AppValidators.newPassword,
                        textInputAction: .done,
                        onFieldSubmitted: (_) => _register(),
                        autofillHints: const [AutofillHints.newPassword],
                      ),
                      //
                      verticalSpace(30),
                      //
                      BlocBuilder<AuthCubit, AuthState>(
                        builder: (context, state) => CustomButton(
                          text: AppStrings.createAccount,
                          isLoading:
                              state is AuthLoading &&
                              state.method == AuthMethod.email,
                          onPressed: state is AuthLoading ? null : _register,
                        ),
                      ),
                      //
                      verticalSpace(30),
                      //
                      const CustomDivider(),
                      //
                      verticalSpace(32),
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
                            text: AppStrings.doYouHaveAnAccount,
                            color: textColor,
                            size: 12,
                            weight: FontWeightHelper.medium,
                          ),
                          GestureDetector(
                            // Replace, so Register <-> Sign In doesn't keep
                            // stacking screens.
                            onTap: () => Navigator.pushReplacementNamed(
                              context,
                              Routes.signInScreen,
                            ),
                            child: CustomText(
                              text: AppStrings.signIn,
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

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:spotify/core/helpers/app_strings.dart';
import 'package:spotify/core/themes/app_colors.dart';
import 'package:spotify/core/themes/font_weight_helpers.dart';

class CustomTextField extends StatefulWidget {
  const CustomTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.isPassword = false,
    this.keyboardType,
    this.suffixIcon,
    this.validator,
    this.textInputAction = TextInputAction.next,
    this.onFieldSubmitted,
    this.autofillHints,
    this.onChanged,
    this.focusNode,
    this.prefixIcon,
  });

  final TextEditingController controller;
  final String hintText;
  final bool isPassword;
  final TextInputType? keyboardType;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;
  final TextInputAction textInputAction;
  final void Function(String)? onFieldSubmitted;
  final Iterable<String>? autofillHints;
  final void Function(String)? onChanged;
  final FocusNode? focusNode;
  final Widget? prefixIcon;

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  late bool isObscure;

  @override
  void initState() {
    super.initState();
    isObscure = widget.isPassword;
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      autocorrect: false,
      enableSuggestions: !widget.isPassword,
      controller: widget.controller,
      focusNode: widget.focusNode,
      cursorColor: AppColors.primaryColor,
      cursorErrorColor: AppColors.redColor,
      cursorWidth: 2.w,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      onFieldSubmitted: widget.onFieldSubmitted,
      onChanged: widget.onChanged,
      autofillHints: widget.autofillHints,
      maxLines: 1,
      obscureText: isObscure,
      textAlignVertical: .center,
      validator: widget.validator,
      enabled: true,
      //
      style: TextStyle(
        overflow: .ellipsis,
        color: Theme.of(context).colorScheme.onSurface,
        fontWeight: FontWeightHelper.bold,
        fontSize: 16.sp,
        fontFamily: AppStrings.fontFamily,
      ),
      //
      decoration: InputDecoration(
        contentPadding: .symmetric(vertical: 30.h, horizontal: 20.w),
        prefixIcon: widget.prefixIcon,
        //
        suffixIcon: widget.isPassword
            ? IconButton(
                icon: Icon(
                  isObscure ? Icons.visibility_off : Icons.visibility,
                  color: AppColors.greyTextColor,
                ),
                onPressed: () {
                  setState(() {
                    isObscure = !isObscure;
                  });
                },
              )
            : widget.suffixIcon,
        //
        enabledBorder: OutlineInputBorder(
          borderRadius: .circular(30.r),
          borderSide: const BorderSide(color: AppColors.greyColor),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: .circular(30.r),
          borderSide: const BorderSide(color: AppColors.greyTextColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: .circular(30.r),
          borderSide: const BorderSide(color: AppColors.primaryColor),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30.r),
          borderSide: const BorderSide(color: AppColors.redColor),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30.r),
          borderSide: const BorderSide(color: AppColors.redColor),
        ),
        errorMaxLines: 2,
        hintText: widget.hintText,
        hintStyle: const TextStyle(color: AppColors.greyTextColor),
      ),
    );
  }
}

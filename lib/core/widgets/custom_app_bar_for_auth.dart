import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:spotify/core/helpers/app_icons.dart';
import 'package:spotify/core/helpers/app_images.dart';
import 'package:spotify/core/themes/app_colors.dart';

class CustomAppBarForAuth extends StatelessWidget
    implements PreferredSizeWidget {
  const CustomAppBarForAuth({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
  @override
  Widget build(BuildContext context) {
    return AppBar(
      leading: Padding(
        padding: .only(left: 20.w),
        child: GestureDetector(
          // maybePop: never pops the root route (that would show a black screen).
          onTap: () => Navigator.maybePop(context),
          child: CircleAvatar(
            radius: 24.r,
            backgroundColor: AppColors.arrowBackCircleColor,
            child: SvgPicture.asset(AppIcons.arrowBack),
          ),
        ),
      ),
      title: Image.asset(AppImages.logoIcon, height: 33.h, width: 108.w),
      centerTitle: true,
    );
  }
}

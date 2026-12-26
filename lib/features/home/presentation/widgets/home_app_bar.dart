import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:spotify/core/helpers/app_images.dart';
import 'package:spotify/core/helpers/app_strings.dart';
import 'package:spotify/features/choose_mode/presentation/bloc/theme_cubit.dart';

/// Search, the Spotify logo, and a menu that switches the theme.
class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const HomeAppBar({super.key, required this.onSearchTap});

  final VoidCallback onSearchTap;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppBar(
      automaticallyImplyLeading: false,
      centerTitle: true,
      scrolledUnderElevation: 0,
      leading: IconButton(
        tooltip: AppStrings.discover,
        onPressed: onSearchTap,
        icon: const Icon(Icons.search_rounded),
      ),
      title: Image.asset(AppImages.logoIcon, height: 33.h, width: 108.w),
      actions: [
        PopupMenuButton<ThemeMode>(
          icon: const Icon(Icons.more_vert_rounded),
          onSelected: (mode) => context.read<ThemeCubit>().updateTheme(mode),
          itemBuilder: (_) => [
            PopupMenuItem(
              value: isDark ? ThemeMode.light : ThemeMode.dark,
              child: Row(
                children: [
                  Icon(
                    isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                  ),
                  SizedBox(width: 12.w),
                  Text(
                    isDark
                        ? AppStrings.switchToLightMode
                        : AppStrings.switchToDarkMode,
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

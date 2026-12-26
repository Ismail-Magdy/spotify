import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:spotify/core/helpers/app_strings.dart';
import 'package:spotify/core/themes/app_colors.dart';

/// Home / Discover / Favorites / Profile, with the green bar above the
/// active icon.
class MainBottomNavBar extends StatelessWidget {
  const MainBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const _items = [
    (Icons.home_rounded, 'Home'),
    (Icons.explore_rounded, AppStrings.discover),
    (Icons.favorite_rounded, AppStrings.likedSongs),
    (Icons.person_rounded, AppStrings.profile),
  ];

  @override
  Widget build(BuildContext context) {
    final navTheme = Theme.of(context).bottomNavigationBarTheme;

    return Material(
      color: navTheme.backgroundColor,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64.h,
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: _NavItem(
                    icon: _items[i].$1,
                    label: _items[i].$2,
                    isSelected: i == currentIndex,
                    selectedColor:
                        navTheme.selectedItemColor ?? AppColors.primaryColor,
                    unselectedColor:
                        navTheme.unselectedItemColor ?? AppColors.greyColor,
                    onTap: () => onTap(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.selectedColor,
    required this.unselectedColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final Color selectedColor;
  final Color unselectedColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      selected: isSelected,
      button: true,
      child: InkResponse(
        onTap: onTap,
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: isSelected ? 22.w : 0,
              height: 4.h,
              decoration: BoxDecoration(
                color: AppColors.primaryColor,
                borderRadius: .vertical(bottom: .circular(4.r)),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppColors.primaryColor.withValues(alpha: 0.6),
                          blurRadius: 10,
                        ),
                      ]
                    : null,
              ),
            ),
            const Spacer(),
            Icon(
              icon,
              size: 28.r,
              color: isSelected ? selectedColor : unselectedColor,
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}

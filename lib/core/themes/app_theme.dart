import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  // LIGHT THEME
  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: .light,
    primaryColor: AppColors.primaryColor,
    scaffoldBackgroundColor: AppColors.lightBackgroundColor,

    colorScheme: const ColorScheme.light(
      primary: AppColors.primaryColor,
      secondary: AppColors.blackColor,
      surface: AppColors.whiteColor,
      onPrimary: AppColors.whiteColor,
      onSecondary: AppColors.whiteColor,
      onSurface: AppColors.blackTextColor,
      error: Colors.redAccent,
    ),

    // AppBar Color
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.transparentColor,
      foregroundColor: AppColors.blackTextColor,
    ),

    // Navigation Bar Color
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.lightBackgroundColor,
      selectedItemColor: AppColors.primaryColor,
      unselectedItemColor: AppColors.bottomNavigationBarIconsColor,
    ),

    // Button Colors (MaterialButton)
    buttonTheme: const ButtonThemeData(
      buttonColor: AppColors.primaryColor,
      disabledColor: AppColors.greyColor,
      textTheme: .primary,
    ),

    // Text Selection
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: AppColors.primaryColor,
      selectionColor: AppColors.primaryColor,
      selectionHandleColor: AppColors.primaryColor,
    ),
  );

  //  DARK THEME
  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: .dark,
    primaryColor: AppColors.primaryColor,
    scaffoldBackgroundColor: AppColors.darkBackgroundColor,

    // Color Scheme
    colorScheme: const ColorScheme.dark(
      primary: AppColors.primaryColor,
      secondary: AppColors.whiteColor,
      surface: AppColors.darkBottomNavigationBarIconsColor,
      onPrimary: AppColors.blackColor,
      onSecondary: AppColors.blackColor,
      onSurface: AppColors.whiteColor,
      error: Colors.redAccent,
    ),

    // AppBar Color
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.transparentColor,
      foregroundColor: AppColors.mainWhiteTextColor,
    ),

    // Navigation Bar Color
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.darkBackgroundColor,
      selectedItemColor: AppColors.primaryColor,
      unselectedItemColor: AppColors.lightGreyTextColor,
    ),

    // Button Colors
    buttonTheme: const ButtonThemeData(
      buttonColor: AppColors.primaryColor,
      disabledColor: AppColors.darkBottomNavigationBarIconsColor,
      textTheme: ButtonTextTheme.primary,
    ),

    // Text Selection
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: AppColors.primaryColor,
      selectionColor: AppColors.primaryColor,
      selectionHandleColor: AppColors.primaryColor,
    ),
  );
}

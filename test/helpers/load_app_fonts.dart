import 'package:flutter/services.dart';
import 'package:spotify/core/helpers/app_strings.dart';

/// Widget tests draw text with a placeholder font whose glyphs are full
/// squares, so text measures much wider than in the app. Loading Satoshi
/// makes layouts behave like on a real device.
Future<void> loadAppFonts() async {
  final loader = FontLoader(AppStrings.fontFamily);
  for (final style in ['Black', 'Bold', 'Light', 'Medium', 'Regular']) {
    loader.addFont(rootBundle.load('assets/fonts/Satoshi-$style.ttf'));
  }
  await loader.load();
}

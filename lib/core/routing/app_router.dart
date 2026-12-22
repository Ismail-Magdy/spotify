import 'package:flutter/material.dart';
import 'package:spotify/core/routing/routes.dart';
import 'package:spotify/features/choose_mode/presentation/screens/choose_mode_screen.dart';
import 'package:spotify/features/get_started/presentation/screens/get_started_screen.dart';
import 'package:spotify/features/login_or_signup/presentation/screens/login_or_signup_screen.dart';

class AppRouter {
  Route? generateRoute(RouteSettings settings) {
    switch (settings.name) {
      ///GetStartedScreen
      case Routes.getStartedScreen:
        return MaterialPageRoute(builder: (_) => const GetStartedScreen());

      /// ChooseModeScreen
      case Routes.chooseModeScreen:
        return MaterialPageRoute(builder: (_) => const ChooseModeScreen());

      /// LoginOrSignupScreen
      case Routes.loginOrSignupScreen:
        return MaterialPageRoute(builder: (_) => const LoginOrSignupScreen());
      default:
        return null;
    }
  }
}

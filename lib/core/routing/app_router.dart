import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spotify/core/di/service_locator.dart';
import 'package:spotify/core/routing/routes.dart';
import 'package:spotify/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:spotify/features/auth/presentation/screens/register_screen.dart';
import 'package:spotify/features/auth/presentation/screens/sign_in_screen.dart';
import 'package:spotify/features/choose_mode/presentation/screens/choose_mode_screen.dart';
import 'package:spotify/features/get_started/presentation/screens/get_started_screen.dart';
import 'package:spotify/features/artists/presentation/bloc/artist_cubit.dart';
import 'package:spotify/features/artists/presentation/screens/artist_screen.dart';
import 'package:spotify/features/discover/presentation/bloc/search_cubit.dart';
import 'package:spotify/features/home/presentation/bloc/home_cubit.dart';
import 'package:spotify/features/login_or_signup/presentation/screens/login_or_signup_screen.dart';
import 'package:spotify/features/lyrics/presentation/bloc/lyrics_cubit.dart';
import 'package:spotify/features/lyrics/presentation/screens/lyrics_screen.dart';
import 'package:spotify/features/main/presentation/screens/main_screen.dart';
import 'package:spotify/features/music_player/presentation/screens/music_player_screen.dart';
import 'package:spotify/features/profile/presentation/bloc/profile_cubit.dart';

class AppRouter {
  Route? generateRoute(RouteSettings settings) {
    switch (settings.name) {
      ///GetStartedScreen
      case Routes.getStartedScreen:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const GetStartedScreen(),
        );

      /// ChooseModeScreen
      case Routes.chooseModeScreen:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const ChooseModeScreen(),
        );

      /// LoginOrSignupScreen
      case Routes.loginOrSignupScreen:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const LoginOrSignupScreen(),
        );

      /// RegisterScreen
      case Routes.registerScreen:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => _withAuthCubit(const RegisterScreen()),
        );

      /// SignInScreen (optional argument: the email to prefill)
      case Routes.signInScreen:
        final email = settings.arguments as String?;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => _withAuthCubit(SignInScreen(initialEmail: email)),
        );

      /// MainScreen: the Home, Discover, Favorites and Profile tabs
      case Routes.homeScreen:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => MultiBlocProvider(
            providers: [
              BlocProvider(create: (_) => serviceLocator<AuthCubit>()),
              BlocProvider(create: (_) => serviceLocator<HomeCubit>()..load()),
              BlocProvider(create: (_) => serviceLocator<SearchCubit>()),
              BlocProvider(
                create: (_) => serviceLocator<ProfileCubit>()..load(),
              ),
            ],
            child: const MainScreen(),
          ),
        );

      /// MusicPlayerScreen (Now Playing): uses the app-wide MusicPlayerCubit
      case Routes.musicPlayerScreen:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const MusicPlayerScreen(),
        );

      /// LyricsScreen: slides up from Now Playing
      case Routes.lyricsScreen:
        return MaterialPageRoute(
          settings: settings,
          fullscreenDialog: true,
          builder: (_) => BlocProvider(
            create: (_) => serviceLocator<LyricsCubit>(),
            child: const LyricsScreen(),
          ),
        );

      /// ArtistScreen (argument: the artist id)
      case Routes.artistScreen:
        final artistId = settings.arguments;
        if (artistId is! int) return null;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => BlocProvider(
            create: (_) => serviceLocator<ArtistCubit>()..load(artistId),
            child: ArtistScreen(artistId: artistId),
          ),
        );

      default:
        return null;
    }
  }

  /// Every screen gets its own cubit, so states never leak between screens.
  Widget _withAuthCubit(Widget screen) {
    return BlocProvider(
      create: (_) => serviceLocator<AuthCubit>(),
      child: screen,
    );
  }
}

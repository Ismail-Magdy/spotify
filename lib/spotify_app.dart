import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:spotify/core/di/service_locator.dart';
import 'package:spotify/core/routing/app_router.dart';
import 'package:spotify/core/routing/routes.dart';
import 'package:spotify/core/themes/app_theme.dart';
import 'package:spotify/features/choose_mode/presentation/bloc/theme_cubit.dart';
import 'package:spotify/features/favorites/presentation/bloc/favorites_cubit.dart';
import 'package:spotify/features/music_player/presentation/bloc/music_player_cubit.dart';

class SpotifyApp extends StatelessWidget {
  final AppRouter appRouter;
  final String initialRoute;
  const SpotifyApp({
    super.key,
    required this.appRouter,
    this.initialRoute = Routes.getStartedScreen,
  });

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, child) {
        return MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => ThemeCubit()),
            // App-wide, so playback and likes survive navigation.
            BlocProvider.value(value: serviceLocator<MusicPlayerCubit>()),
            BlocProvider(create: (_) => serviceLocator<FavoritesCubit>()..load()),
          ],
          child: BlocBuilder<ThemeCubit, ThemeMode>(
            builder: (context, state) => GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                themeMode: state,
                initialRoute: initialRoute,
                onGenerateRoute: appRouter.generateRoute,
              ),
            ),
          ),
        );
      },
    );
  }
}

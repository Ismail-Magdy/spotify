import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotify/core/di/service_locator.dart';
import 'package:spotify/core/helpers/app_strings.dart';
import 'package:spotify/core/routing/app_router.dart';
import 'package:spotify/core/routing/routes.dart';
import 'package:spotify/core/themes/app_colors.dart';
import 'package:spotify/core/themes/app_theme.dart';
import 'package:spotify/features/artists/presentation/screens/artist_screen.dart';
import 'package:spotify/features/favorites/presentation/bloc/favorites_cubit.dart';
import 'package:spotify/features/lyrics/presentation/bloc/lyrics_cubit.dart';
import 'package:spotify/features/lyrics/data/data_source/lyrics_local_data_source.dart';
import 'package:spotify/features/lyrics/data/repository/lyrics_repository_impl.dart';
import 'package:spotify/features/lyrics/domain/use_cases/get_lyrics_usecase.dart';
import 'package:spotify/features/lyrics/presentation/screens/lyrics_screen.dart';
import 'package:spotify/features/music_player/presentation/bloc/music_player_cubit.dart';

import '../helpers/fake_music_repositories.dart';
import '../helpers/load_app_fonts.dart';

void main() {
  late MusicFakes music;

  setUpAll(loadAppFonts);

  setUp(() {
    music = MusicFakes()..register();
    serviceLocator.registerFactory<LyricsCubit>(
      () => LyricsCubit(
        GetLyricsUsecase(LyricsRepositoryImpl(MockLyricsLocalDataSource())),
      ),
    );
  });

  tearDown(() async {
    await serviceLocator.reset();
    await music.player.dispose();
  });

  Future<void> pumpRoute(
    WidgetTester tester,
    String route, {
    Object? arguments,
    ThemeData? theme,
  }) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final router = AppRouter();
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (context, child) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: serviceLocator<MusicPlayerCubit>()),
            BlocProvider(create: (_) => serviceLocator<FavoritesCubit>()..load()),
          ],
          child: MaterialApp(
            theme: theme ?? AppTheme.lightTheme,
            onGenerateRoute: router.generateRoute,
            onGenerateInitialRoutes: (_) => [
              router.generateRoute(
                RouteSettings(name: route, arguments: arguments),
              )!,
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final (name, theme) in [
    ('light', AppTheme.lightTheme),
    ('dark', AppTheme.darkTheme),
  ]) {
    testWidgets('Now Playing shows the song and opens the lyrics ($name)', (
      tester,
    ) async {
      await serviceLocator<MusicPlayerCubit>().playQueue(testSongs, 0);
      await pumpRoute(tester, Routes.musicPlayerScreen, theme: theme);

      expect(find.text(AppStrings.nowPlaying), findsOneWidget);
      expect(find.text('Song 1'), findsOneWidget);
      expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);

      await tester.tap(find.text(AppStrings.lyrics));
      await tester.pumpAndSettle();

      expect(find.byType(LyricsScreen), findsOneWidget);
      expect(find.text('( Verse 1 )'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the artist page lists albums and songs ($name)', (
      tester,
    ) async {
      await pumpRoute(
        tester,
        Routes.artistScreen,
        arguments: 1,
        theme: theme,
      );

      expect(find.byType(ArtistScreen), findsOneWidget);
      expect(find.text(AppStrings.artistStats(1, 9)), findsOneWidget);
      expect(find.text(AppStrings.albums), findsOneWidget);
      expect(find.text('Song 1'), findsOneWidget);

      // Selecting the album swaps the list to its two songs.
      await tester.tap(find.text('Album 1'));
      await tester.pumpAndSettle();
      expect(find.text('Song 3'), findsNothing);
    });
  }

  testWidgets('the lyrics highlight follows the playback position', (
    tester,
  ) async {
    await serviceLocator<MusicPlayerCubit>().playQueue(testSongs, 0);
    await pumpRoute(tester, Routes.lyricsScreen);

    Color? colorOf(String text) =>
        tester.widget<DefaultTextStyle>(
          find.ancestor(
            of: find.text(text),
            matching: find.byType(DefaultTextStyle),
          ).first,
        ).style.color;

    const first = 'City lights are fading slow';
    const second = 'Headphones on, I let it go';
    expect(colorOf(first), AppColors.primaryColor);

    music.player.position.add(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(colorOf(second), AppColors.primaryColor);
    expect(colorOf(first), isNot(AppColors.primaryColor));
  });

  testWidgets('a liked song shows up in every heart', (tester) async {
    await serviceLocator<MusicPlayerCubit>().playQueue(testSongs, 0);
    await pumpRoute(tester, Routes.musicPlayerScreen);

    await tester.tap(find.byIcon(Icons.favorite_border_rounded));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
    expect(music.favorites.songs.map((s) => s.id), ['song-1']);
  });
}

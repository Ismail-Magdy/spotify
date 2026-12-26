import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotify/core/di/service_locator.dart';
import 'package:spotify/core/helpers/app_strings.dart';
import 'package:spotify/core/routing/app_router.dart';
import 'package:spotify/core/routing/routes.dart';
import 'package:spotify/core/themes/app_theme.dart';
import 'package:spotify/core/widgets/custom_button.dart';
import 'package:spotify/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:spotify/features/auth/presentation/screens/sign_in_screen.dart';
import 'package:spotify/features/favorites/presentation/bloc/favorites_cubit.dart';
import 'package:spotify/features/main/presentation/screens/main_screen.dart';
import 'package:spotify/features/music_player/presentation/bloc/music_player_cubit.dart';

import '../../../helpers/fake_auth_repository.dart';
import '../../../helpers/fake_music_repositories.dart';
import '../../../helpers/load_app_fonts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeAuthRepository repository;
  late MusicFakes music;

  setUpAll(loadAppFonts);

  setUp(() {
    repository = FakeAuthRepository();
    serviceLocator.registerFactory<AuthCubit>(() => buildAuthCubit(repository));
    music = MusicFakes()..register();
  });

  tearDown(() async {
    await serviceLocator.reset();
    await music.player.dispose();
  });

  /// Pumps the real router at [initialRoute] on a phone-sized screen.
  Future<void> pumpApp(WidgetTester tester, String initialRoute) async {
    tester.view.physicalSize = const Size(1170, 2532); // 390x844 @3x
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        minTextAdapt: true,
        splitScreenMode: true,
        // The same app-wide cubits SpotifyApp provides.
        builder: (context, child) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: serviceLocator<MusicPlayerCubit>()),
            BlocProvider(create: (_) => serviceLocator<FavoritesCubit>()..load()),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            initialRoute: initialRoute,
            onGenerateRoute: AppRouter().generateRoute,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> fillSignInForm(WidgetTester tester) async {
    await tester.enterText(find.byType(TextFormField).at(0), testEmail);
    await tester.enterText(find.byType(TextFormField).at(1), testPassword);
  }

  Future<void> tapButton(WidgetTester tester, String text) async {
    await tester.tap(find.widgetWithText(CustomButton, text));
    await tester.pumpAndSettle();
  }

  testWidgets('an empty sign-in form shows errors and calls nothing', (
    tester,
  ) async {
    await pumpApp(tester, Routes.signInScreen);

    await tapButton(tester, AppStrings.signIn);

    expect(find.text(AppStrings.emailRequired), findsOneWidget);
    expect(find.text(AppStrings.passwordRequired), findsOneWidget);
    expect(repository.calls, isEmpty);
  });

  testWidgets('the Apple button shows a coming-soon dialog', (tester) async {
    await pumpApp(tester, Routes.signInScreen);

    await tester.tap(find.byTooltip(AppStrings.continueWithApple));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.comingSoon), findsOneWidget);
    expect(find.text(AppStrings.appleSignInComingSoon), findsOneWidget);

    await tester.tap(find.text(AppStrings.ok));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.comingSoon), findsNothing);
  });

  testWidgets(
    'registering asks to verify the email, then opens Sign In prefilled',
    (tester) async {
      await pumpApp(tester, Routes.registerScreen);

      await tester.enterText(find.byType(TextFormField).at(0), 'Test User');
      await tester.enterText(find.byType(TextFormField).at(1), testEmail);
      await tester.enterText(find.byType(TextFormField).at(2), testPassword);
      await tapButton(tester, AppStrings.createAccount);

      expect(repository.calls, ['register', 'sendEmailVerification', 'signOut']);
      expect(find.text(AppStrings.verifyYourEmail), findsOneWidget);

      await tester.tap(find.text(AppStrings.goToSignIn));
      await tester.pumpAndSettle();

      expect(find.byType(SignInScreen), findsOneWidget);
      expect(find.widgetWithText(TextFormField, testEmail), findsOneWidget);
    },
  );

  testWidgets(
    'an unverified email is refused, with an option to resend the link',
    (tester) async {
      repository.signInResult = const Right(unverifiedUser);
      await pumpApp(tester, Routes.signInScreen);

      await fillSignInForm(tester);
      await tapButton(tester, AppStrings.signIn);

      expect(find.text(AppStrings.emailNotVerifiedTitle), findsOneWidget);
      expect(find.byType(MainScreen), findsNothing);
      expect(repository.calls, ['signIn', 'signOut']);

      await tester.tap(find.text(AppStrings.resendEmail));
      await tester.pumpAndSettle();

      expect(repository.calls.skip(2), [
        'signIn',
        'sendEmailVerification',
        'signOut',
      ]);
      expect(
        find.text(AppStrings.verificationEmailResent(testEmail)),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'a verified user lands on Home and can sign out from Profile',
    (tester) async {
      await pumpApp(tester, Routes.signInScreen);

      await fillSignInForm(tester);
      await tapButton(tester, AppStrings.signIn);

      expect(find.byType(MainScreen), findsOneWidget);
      expect(find.text(AppStrings.playlist), findsOneWidget);

      // Profile tab → ⋮ → Sign Out
      await tester.tap(find.byIcon(Icons.person_rounded));
      await tester.pumpAndSettle();
      expect(find.text(testProfile.fullName), findsOneWidget);

      await tester.tap(find.byIcon(Icons.more_vert_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.signOut));
      await tester.pumpAndSettle();

      expect(repository.calls.last, 'signOut');
      expect(music.player.calls, contains('stop'));
      expect(find.byType(MainScreen), findsNothing);
      expect(find.text(AppStrings.enjoyListeningToMusic), findsOneWidget);
    },
  );

  testWidgets('Google sign-in from Register goes straight to Home', (
    tester,
  ) async {
    await pumpApp(tester, Routes.registerScreen);

    await tester.tap(find.byTooltip(AppStrings.continueWithGoogle));
    await tester.pumpAndSettle();

    expect(repository.calls, ['signInWithGoogle']);
    expect(find.byType(MainScreen), findsOneWidget);
  });
}

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:spotify/core/di/service_locator.dart';
import 'package:spotify/core/routing/app_router.dart';
import 'package:spotify/core/routing/routes.dart';
import 'package:spotify/features/auth/domain/use_cases/get_signed_in_user_usecase.dart';
import 'package:spotify/firebase_options.dart';
import 'package:spotify/spotify_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Make Mobile Vertical Only
  await SystemChrome.setPreferredOrientations([.portraitUp]);
  // Initialize FireBase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Local storage: theme mode and liked songs
  HydratedBloc.storage = await HydratedStorage.build(
    storageDirectory: HydratedStorageDirectory(
      (await getApplicationDocumentsDirectory()).path,
    ),
  );
  // Dependency Injection (needs the storage above)
  await setupServiceLocator();
  // Signed-in users with a verified email skip onboarding
  final signedInUser = await serviceLocator<GetSignedInUserUsecase>()();
  runApp(
    SpotifyApp(
      appRouter: AppRouter(),
      initialRoute: signedInUser != null
          ? Routes.homeScreen
          : Routes.getStartedScreen,
    ),
  );
}

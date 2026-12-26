import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spotify/core/widgets/custom_snack_bar.dart';
import 'package:spotify/features/discover/presentation/screens/discover_screen.dart';
import 'package:spotify/features/favorites/presentation/bloc/favorites_cubit.dart';
import 'package:spotify/features/favorites/presentation/screens/favorites_screen.dart';
import 'package:spotify/features/home/presentation/screens/home_screen.dart';
import 'package:spotify/features/main/presentation/widgets/main_bottom_nav_bar.dart';
import 'package:spotify/features/music_player/presentation/bloc/music_player_cubit.dart';
import 'package:spotify/features/music_player/presentation/widgets/mini_player.dart';
import 'package:spotify/features/profile/presentation/screens/profile_screen.dart';

/// The signed-in shell: four tabs that keep their state, the mini player,
/// and the bottom navigation.
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  static const int homeTab = 0;
  static const int discoverTab = 1;

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = MainScreen.homeTab;
  final _searchFocusNode = FocusNode();

  @override
  void dispose() {
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    if (index != MainScreen.discoverTab) _searchFocusNode.unfocus();
    setState(() => _currentIndex = index);
  }

  void _openSearch() {
    _selectTab(MainScreen.discoverTab);
    _searchFocusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<MusicPlayerCubit, MusicPlayerState>(
          listenWhen: (_, current) => current.errorMessage != null,
          listener: (context, state) =>
              showCustomSnackBar(context, state.errorMessage!, isError: true),
        ),
        BlocListener<FavoritesCubit, FavoritesState>(
          listenWhen: (_, current) => current.errorMessage != null,
          listener: (context, state) =>
              showCustomSnackBar(context, state.errorMessage!, isError: true),
        ),
      ],
      child: PopScope(
        // Back from another tab returns Home before leaving the app.
        canPop: _currentIndex == MainScreen.homeTab,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _selectTab(MainScreen.homeTab);
        },
        child: Scaffold(
          body: IndexedStack(
            index: _currentIndex,
            children: [
              HomeScreen(onSearchTap: _openSearch),
              DiscoverScreen(searchFocusNode: _searchFocusNode),
              const FavoritesScreen(),
              const ProfileScreen(),
            ],
          ),
          bottomNavigationBar: Column(
            mainAxisSize: .min,
            children: [
              const MiniPlayer(),
              MainBottomNavBar(
                currentIndex: _currentIndex,
                onTap: _selectTab,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

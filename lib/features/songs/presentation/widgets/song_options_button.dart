import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spotify/core/helpers/app_strings.dart';
import 'package:spotify/core/routing/routes.dart';
import 'package:spotify/features/favorites/presentation/bloc/favorites_cubit.dart';
import 'package:spotify/features/songs/domain/entities/song_entity.dart';

enum _SongOption { toggleFavorite, goToArtist }

/// The "more" menu of a song: like/unlike and open its artist.
class SongOptionsButton extends StatelessWidget {
  const SongOptionsButton({
    super.key,
    required this.song,
    this.icon = Icons.more_vert_rounded,
    this.color,
  });

  final SongEntity song;
  final IconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final isFavorite = context.select<FavoritesCubit, bool>(
      (cubit) => cubit.state.isFavorite(song.id),
    );

    return PopupMenuButton<_SongOption>(
      icon: Icon(icon, color: color),
      onSelected: (option) => switch (option) {
        _SongOption.toggleFavorite => context.read<FavoritesCubit>().toggle(
          song,
        ),
        _SongOption.goToArtist => Navigator.pushNamed(
          context,
          Routes.artistScreen,
          arguments: song.artistId,
        ),
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          value: _SongOption.toggleFavorite,
          child: Text(
            isFavorite
                ? AppStrings.removeFromFavorites
                : AppStrings.addToFavorites,
          ),
        ),
        const PopupMenuItem(
          value: _SongOption.goToArtist,
          child: Text(AppStrings.goToArtist),
        ),
      ],
    );
  }
}

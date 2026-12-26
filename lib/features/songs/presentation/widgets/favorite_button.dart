import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:spotify/core/helpers/app_strings.dart';
import 'package:spotify/core/themes/app_colors.dart';
import 'package:spotify/features/favorites/presentation/bloc/favorites_cubit.dart';
import 'package:spotify/features/songs/domain/entities/song_entity.dart';

/// Heart toggle backed by the app-wide [FavoritesCubit].
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.song, this.size = 24});

  final SongEntity song;
  final double size;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<FavoritesCubit, FavoritesState, bool>(
      selector: (state) => state.isFavorite(song.id),
      builder: (context, isFavorite) => IconButton(
        tooltip: isFavorite
            ? AppStrings.removeFromFavorites
            : AppStrings.addToFavorites,
        visualDensity: VisualDensity.compact,
        onPressed: () => context.read<FavoritesCubit>().toggle(song),
        icon: Icon(
          isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          size: size.r,
          color: isFavorite ? AppColors.primaryColor : AppColors.greyTextColor,
        ),
      ),
    );
  }
}

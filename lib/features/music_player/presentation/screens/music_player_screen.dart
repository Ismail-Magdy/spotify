import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:spotify/core/constants/spacing.dart';
import 'package:spotify/core/helpers/app_strings.dart';
import 'package:spotify/core/routing/routes.dart';
import 'package:spotify/core/themes/font_weight_helpers.dart';
import 'package:spotify/core/widgets/app_network_image.dart';
import 'package:spotify/core/widgets/custom_back_button.dart';
import 'package:spotify/core/widgets/custom_text.dart';
import 'package:spotify/features/music_player/presentation/bloc/music_player_cubit.dart';
import 'package:spotify/features/music_player/presentation/widgets/player_controls.dart';
import 'package:spotify/features/music_player/presentation/widgets/seek_bar.dart';
import 'package:spotify/features/songs/presentation/widgets/favorite_button.dart';
import 'package:spotify/features/songs/presentation/widgets/song_options_button.dart';

/// "Now playing": artwork, song info, seek bar, controls and the Lyrics
/// handle (tap it or swipe up).
class MusicPlayerScreen extends StatelessWidget {
  const MusicPlayerScreen({super.key});

  void _openLyrics(BuildContext context) {
    Navigator.pushNamed(context, Routes.lyricsScreen);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BlocBuilder<MusicPlayerCubit, MusicPlayerState>(
      buildWhen: (previous, current) =>
          previous.currentSong?.id != current.currentSong?.id,
      builder: (context, state) {
        final song = state.currentSong;

        return Scaffold(
          appBar: AppBar(
            leadingWidth: 64.w,
            leading: const Center(child: CustomBackButton()),
            centerTitle: true,
            title: CustomText(
              text: AppStrings.nowPlaying,
              color: colorScheme.onSurface,
              size: 18,
              weight: FontWeightHelper.bold,
            ),
            actions: [if (song != null) SongOptionsButton(song: song)],
          ),
          body: song == null
              ? const SizedBox.shrink()
              : GestureDetector(
                  onVerticalDragEnd: (details) {
                    if ((details.primaryVelocity ?? 0) < -300) {
                      _openLyrics(context);
                    }
                  },
                  child: Padding(
                    padding: .symmetric(horizontal: 28.w),
                    child: Column(
                      children: [
                        verticalSpace(12),
                        // Artwork takes whatever height is left.
                        Flexible(
                          child: AspectRatio(
                            aspectRatio: 0.9,
                            child: Hero(
                              tag: 'artwork-${song.id}',
                              child: AppNetworkImage(
                                url: song.artworkUrl,
                                borderRadius: .circular(30.r),
                              ),
                            ),
                          ),
                        ),
                        verticalSpace(20),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: .start,
                                children: [
                                  CustomText(
                                    text: song.title,
                                    color: colorScheme.onSurface,
                                    size: 22,
                                    weight: FontWeightHelper.bold,
                                    textAlign: .start,
                                    overflow: .ellipsis,
                                  ),
                                  verticalSpace(4),
                                  GestureDetector(
                                    onTap: () => Navigator.pushNamed(
                                      context,
                                      Routes.artistScreen,
                                      arguments: song.artistId,
                                    ),
                                    child: CustomText(
                                      text: song.artist,
                                      color: colorScheme.onSurface.withValues(
                                        alpha: 0.6,
                                      ),
                                      size: 17,
                                      weight: FontWeightHelper.regular,
                                      textAlign: .start,
                                      overflow: .ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            FavoriteButton(song: song, size: 28),
                          ],
                        ),
                        verticalSpace(16),
                        const SeekBar(),
                        verticalSpace(16),
                        const PlayerControls(),
                        verticalSpace(16),
                        InkWell(
                          onTap: () => _openLyrics(context),
                          borderRadius: .circular(12.r),
                          child: Padding(
                            padding: .symmetric(
                              horizontal: 24.w,
                              vertical: 6.h,
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.keyboard_arrow_up_rounded,
                                  color: colorScheme.onSurface,
                                ),
                                CustomText(
                                  text: AppStrings.lyrics,
                                  color: colorScheme.onSurface,
                                  size: 14,
                                  weight: FontWeightHelper.medium,
                                ),
                              ],
                            ),
                          ),
                        ),
                        verticalSpace(16),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }
}

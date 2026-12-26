import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:spotify/core/constants/spacing.dart';
import 'package:spotify/core/routing/routes.dart';
import 'package:spotify/core/themes/app_colors.dart';
import 'package:spotify/core/themes/font_weight_helpers.dart';
import 'package:spotify/core/widgets/app_network_image.dart';
import 'package:spotify/core/widgets/custom_text.dart';
import 'package:spotify/features/music_player/presentation/bloc/music_player_cubit.dart';

/// Compact player above the bottom navigation; hidden until a song is
/// loaded. Tapping it opens Now Playing.
class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BlocBuilder<MusicPlayerCubit, MusicPlayerState>(
      buildWhen: (previous, current) =>
          previous.currentSong?.id != current.currentSong?.id ||
          previous.isPlaying != current.isPlaying ||
          (previous.duration > Duration.zero) !=
              (current.duration > Duration.zero) ||
          previous.position.inSeconds != current.position.inSeconds,
      builder: (context, state) {
        final song = state.currentSong;
        if (song == null) return const SizedBox.shrink();
        final progress = state.duration > Duration.zero
            ? state.position.inMilliseconds / state.duration.inMilliseconds
            : 0.0;

        return GestureDetector(
          onTap: () => Navigator.pushNamed(context, Routes.musicPlayerScreen),
          child: Container(
            margin: .fromLTRB(12.w, 0, 12.w, 6.h),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: .circular(14.r),
              boxShadow: [
                BoxShadow(
                  color: AppColors.blackColor.withValues(alpha: 0.08),
                  blurRadius: 12,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: .circular(14.r),
              child: Column(
                mainAxisSize: .min,
                children: [
                  Padding(
                    padding: .all(8.r),
                    child: Row(
                      children: [
                        AppNetworkImage(
                          url: song.artworkUrl,
                          width: 40.r,
                          height: 40.r,
                          borderRadius: .circular(8.r),
                        ),
                        horizontalSpace(12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: .start,
                            children: [
                              CustomText(
                                text: song.title,
                                color: colorScheme.onSurface,
                                size: 14,
                                weight: FontWeightHelper.bold,
                                textAlign: .start,
                                overflow: .ellipsis,
                              ),
                              CustomText(
                                text: song.artist,
                                color: colorScheme.onSurface.withValues(
                                  alpha: 0.6,
                                ),
                                size: 12,
                                weight: FontWeightHelper.regular,
                                textAlign: .start,
                                overflow: .ellipsis,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: context
                              .read<MusicPlayerCubit>()
                              .togglePlayPause,
                          icon: Icon(
                            state.isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            color: AppColors.primaryColor,
                            size: 30.r,
                          ),
                        ),
                      ],
                    ),
                  ),
                  LinearProgressIndicator(
                    value: progress.clamp(0.0, 1.0),
                    minHeight: 2,
                    color: AppColors.primaryColor,
                    backgroundColor: AppColors.transparentColor,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

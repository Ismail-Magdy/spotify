import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:spotify/core/themes/app_colors.dart';
import 'package:spotify/features/music_player/domain/repository/audio_player_repository.dart';
import 'package:spotify/features/music_player/presentation/bloc/music_player_cubit.dart';

/// Repeat, previous, play/pause, next and shuffle.
class PlayerControls extends StatelessWidget {
  const PlayerControls({super.key, this.compact = false});

  /// Smaller version for the lyrics panel.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final idle = colorScheme.onSurface.withValues(alpha: 0.65);
    final cubit = context.read<MusicPlayerCubit>();
    final iconSize = (compact ? 22 : 28).r;

    return BlocBuilder<MusicPlayerCubit, MusicPlayerState>(
      buildWhen: (previous, current) =>
          previous.isPlaying != current.isPlaying ||
          previous.isBuffering != current.isBuffering ||
          previous.isShuffle != current.isShuffle ||
          previous.repeatMode != current.repeatMode,
      builder: (context, state) {
        return Row(
          mainAxisAlignment: .spaceEvenly,
          children: [
            IconButton(
              tooltip: 'Repeat',
              onPressed: cubit.cycleRepeatMode,
              icon: Icon(
                state.repeatMode == PlayerRepeatMode.one
                    ? Icons.repeat_one_rounded
                    : Icons.repeat_rounded,
                size: iconSize * 0.85,
                color: state.repeatMode == PlayerRepeatMode.off
                    ? idle
                    : AppColors.primaryColor,
              ),
            ),
            IconButton(
              tooltip: 'Previous',
              onPressed: cubit.previous,
              icon: Icon(
                Icons.skip_previous_rounded,
                size: iconSize,
                color: colorScheme.onSurface,
              ),
            ),
            _PlayPauseButton(
              isPlaying: state.isPlaying,
              isBuffering: state.isBuffering,
              size: (compact ? 52 : 72).r,
              onPressed: cubit.togglePlayPause,
            ),
            IconButton(
              tooltip: 'Next',
              onPressed: cubit.next,
              icon: Icon(
                Icons.skip_next_rounded,
                size: iconSize,
                color: colorScheme.onSurface,
              ),
            ),
            IconButton(
              tooltip: 'Shuffle',
              onPressed: cubit.toggleShuffle,
              icon: Icon(
                Icons.shuffle_rounded,
                size: iconSize * 0.85,
                color: state.isShuffle ? AppColors.primaryColor : idle,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PlayPauseButton extends StatelessWidget {
  const _PlayPauseButton({
    required this.isPlaying,
    required this.isBuffering,
    required this.size,
    required this.onPressed,
  });

  final bool isPlaying;
  final bool isBuffering;
  final double size;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primaryColor,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox.square(
          dimension: size,
          child: Center(
            child: isBuffering
                ? SizedBox.square(
                    dimension: size * 0.4,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppColors.whiteColor,
                    ),
                  )
                : Icon(
                    isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    size: size * 0.5,
                    color: AppColors.whiteColor,
                  ),
          ),
        ),
      ),
    );
  }
}

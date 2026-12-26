import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:spotify/core/helpers/duration_extensions.dart';
import 'package:spotify/core/themes/font_weight_helpers.dart';
import 'package:spotify/core/widgets/custom_text.dart';
import 'package:spotify/features/music_player/presentation/bloc/music_player_cubit.dart';

/// Seek slider with position and duration. While dragging, the thumb
/// follows the finger and the player only seeks on release.
class SeekBar extends StatefulWidget {
  const SeekBar({super.key});

  @override
  State<SeekBar> createState() => _SeekBarState();
}

class _SeekBarState extends State<SeekBar> {
  double? _dragValue;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BlocBuilder<MusicPlayerCubit, MusicPlayerState>(
      buildWhen: (previous, current) =>
          previous.position != current.position ||
          previous.duration != current.duration,
      builder: (context, state) {
        final max = state.duration.inMilliseconds.toDouble();
        final position = state.position.inMilliseconds
            .clamp(0, max)
            .toDouble();
        final value = (_dragValue ?? position).clamp(0.0, max);

        return Column(
          children: [
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 3.h,
                activeTrackColor: colorScheme.onSurface.withValues(alpha: 0.8),
                inactiveTrackColor: colorScheme.onSurface.withValues(
                  alpha: 0.15,
                ),
                thumbColor: colorScheme.onSurface.withValues(alpha: 0.8),
                thumbShape: RoundSliderThumbShape(enabledThumbRadius: 6.r),
                overlayShape: RoundSliderOverlayShape(overlayRadius: 14.r),
                trackShape: const RectangularSliderTrackShape(),
              ),
              child: Slider(
                max: max > 0 ? max : 1,
                value: max > 0 ? value : 0,
                onChanged: max > 0
                    ? (value) => setState(() => _dragValue = value)
                    : null,
                onChangeEnd: (value) {
                  context.read<MusicPlayerCubit>().seek(
                    Duration(milliseconds: value.round()),
                  );
                  setState(() => _dragValue = null);
                },
              ),
            ),
            Padding(
              padding: .symmetric(horizontal: 4.w),
              child: Row(
                mainAxisAlignment: .spaceBetween,
                children: [
                  _Time(Duration(milliseconds: value.round())),
                  _Time(state.duration),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Time extends StatelessWidget {
  const _Time(this.duration);

  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return CustomText(
      text: duration.mmss,
      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
      size: 13,
      weight: FontWeightHelper.regular,
    );
  }
}

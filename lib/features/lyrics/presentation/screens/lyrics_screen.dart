import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:spotify/core/constants/spacing.dart';
import 'package:spotify/core/helpers/app_strings.dart';
import 'package:spotify/core/themes/app_colors.dart';
import 'package:spotify/core/themes/font_weight_helpers.dart';
import 'package:spotify/core/widgets/app_network_image.dart';
import 'package:spotify/core/widgets/custom_back_button.dart';
import 'package:spotify/core/widgets/custom_text.dart';
import 'package:spotify/features/lyrics/domain/entities/lyrics_entity.dart';
import 'package:spotify/features/lyrics/presentation/bloc/lyrics_cubit.dart';
import 'package:spotify/features/lyrics/presentation/widgets/lyrics_player_panel.dart';
import 'package:spotify/features/music_player/presentation/bloc/music_player_cubit.dart';
import 'package:spotify/features/songs/domain/entities/song_entity.dart';

/// Lyrics of the playing song over its blurred cover. The active line is
/// highlighted and kept in view; a mini player is pinned at the bottom.
/// The screen always shows white text on a dark tint, in both themes, like
/// the design.
class LyricsScreen extends StatefulWidget {
  const LyricsScreen({super.key});

  @override
  State<LyricsScreen> createState() => _LyricsScreenState();
}

class _LyricsScreenState extends State<LyricsScreen> {
  @override
  void initState() {
    super.initState();
    final song = context.read<MusicPlayerCubit>().state.currentSong;
    if (song != null) context.read<LyricsCubit>().load(song);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MusicPlayerCubit, MusicPlayerState>(
      listenWhen: (previous, current) =>
          previous.currentSong?.id != current.currentSong?.id,
      listener: (context, state) {
        final song = state.currentSong;
        if (song != null) context.read<LyricsCubit>().load(song);
      },
      buildWhen: (previous, current) =>
          previous.currentSong?.id != current.currentSong?.id,
      builder: (context, state) {
        final song = state.currentSong;
        return Scaffold(
          backgroundColor: AppColors.darkBackgroundColor,
          body: Stack(
            fit: StackFit.expand,
            children: [
              if (song != null) _BlurredCover(song: song),
              SafeArea(
                child: Column(
                  children: [
                    _TopBar(title: song?.title ?? AppStrings.lyrics),
                    const Expanded(child: _LyricsBody()),
                    if (song != null) LyricsPlayerPanel(song: song),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BlurredCover extends StatelessWidget {
  const _BlurredCover({required this.song});

  final SongEntity song;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
          child: AppNetworkImage(url: song.artworkUrl),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: .topCenter,
              end: .bottomCenter,
              colors: [
                AppColors.primaryColor.withValues(alpha: 0.35),
                AppColors.blackColor.withValues(alpha: 0.75),
                AppColors.blackColor.withValues(alpha: 0.9),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: .symmetric(horizontal: 16.w, vertical: 8.h),
      child: Row(
        children: [
          const CustomBackButton(onImage: true),
          horizontalSpace(12),
          Expanded(
            child: CustomText(
              text: title,
              color: AppColors.whiteColor,
              size: 18,
              weight: FontWeightHelper.bold,
              overflow: .ellipsis,
            ),
          ),
          horizontalSpace(44),
        ],
      ),
    );
  }
}

class _LyricsBody extends StatelessWidget {
  const _LyricsBody();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LyricsCubit, LyricsState>(
      builder: (context, state) => switch (state) {
        LyricsLoading() => const Center(
          child: CircularProgressIndicator(color: AppColors.primaryColor),
        ),
        LyricsError(:final message) => Center(
          child: CustomText(
            text: message,
            color: AppColors.whiteColor,
            size: 15,
            weight: FontWeightHelper.medium,
            maxLines: 3,
          ),
        ),
        LyricsLoaded(:final lyrics) => _LyricsList(
          key: ValueKey(lyrics.songId),
          lyrics: lyrics,
        ),
      },
    );
  }
}

class _LyricsList extends StatefulWidget {
  const _LyricsList({super.key, required this.lyrics});

  final LyricsEntity lyrics;

  @override
  State<_LyricsList> createState() => _LyricsListState();
}

class _LyricsListState extends State<_LyricsList> {
  late final List<GlobalKey> _lineKeys = List.generate(
    widget.lyrics.lines.length,
    (_) => GlobalKey(),
  );

  void _scrollTo(int index) {
    if (index < 0) return;
    final lineContext = _lineKeys[index].currentContext;
    if (lineContext == null) return;
    Scrollable.ensureVisible(
      lineContext,
      alignment: 0.35,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocSelector<MusicPlayerCubit, MusicPlayerState, int>(
      selector: (state) => widget.lyrics.activeLineIndex(state.position),
      builder: (context, activeIndex) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _scrollTo(activeIndex),
        );
        var lineIndex = 0;

        return SingleChildScrollView(
          padding: .symmetric(horizontal: 28.w, vertical: 16.h),
          child: Column(
            crossAxisAlignment: .start,
            children: [
              for (final section in widget.lyrics.sections) ...[
                Padding(
                  padding: .only(left: 24.w, bottom: 10.h),
                  child: CustomText(
                    text: section.title,
                    color: AppColors.whiteColor.withValues(alpha: 0.7),
                    size: 15,
                    weight: FontWeightHelper.medium,
                    textAlign: .start,
                  ),
                ),
                for (final line in section.lines)
                  _LyricLine(
                    key: _lineKeys[lineIndex],
                    text: line.text,
                    isActive: lineIndex++ == activeIndex,
                  ),
                verticalSpace(22),
              ],
              CustomText(
                text: AppStrings.previewNote,
                color: AppColors.whiteColor.withValues(alpha: 0.5),
                size: 12,
                weight: FontWeightHelper.regular,
                textAlign: .start,
                maxLines: 3,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LyricLine extends StatelessWidget {
  const _LyricLine({super.key, required this.text, required this.isActive});

  final String text;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: .symmetric(vertical: 5.h),
      child: Row(
        crossAxisAlignment: .start,
        children: [
          SizedBox(
            width: 24.w,
            child: isActive
                ? Icon(
                    Icons.play_arrow_rounded,
                    color: AppColors.primaryColor,
                    size: 20.r,
                  )
                : null,
          ),
          Expanded(
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 250),
              style: TextStyle(
                fontFamily: AppStrings.fontFamily,
                fontSize: (isActive ? 19 : 17).sp,
                fontWeight: isActive
                    ? FontWeightHelper.bold
                    : FontWeightHelper.medium,
                color: isActive
                    ? AppColors.primaryColor
                    : AppColors.whiteColor.withValues(alpha: 0.85),
                height: 1.35,
              ),
              child: Text(text),
            ),
          ),
        ],
      ),
    );
  }
}

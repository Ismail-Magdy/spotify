import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:spotify/core/constants/spacing.dart';
import 'package:spotify/core/helpers/app_strings.dart';
import 'package:spotify/core/routing/routes.dart';
import 'package:spotify/core/themes/app_colors.dart';
import 'package:spotify/core/themes/font_weight_helpers.dart';
import 'package:spotify/core/widgets/app_network_image.dart';
import 'package:spotify/core/widgets/custom_text.dart';
import 'package:spotify/features/home/presentation/widgets/song_card.dart';
import 'package:spotify/features/music_player/presentation/helpers/play_songs.dart';
import 'package:spotify/features/songs/domain/entities/song_entity.dart';

/// News / Video / Artists / Podcasts tabs and the horizontal row under them.
class HomeTabsSection extends StatefulWidget {
  const HomeTabsSection({super.key, required this.songs});

  final List<SongEntity> songs;

  @override
  State<HomeTabsSection> createState() => _HomeTabsSectionState();
}

class _HomeTabsSectionState extends State<HomeTabsSection>
    with SingleTickerProviderStateMixin {
  static const _tabs = [
    AppStrings.news,
    AppStrings.video,
    AppStrings.artists,
    AppStrings.podcasts,
  ];

  late final TabController _controller = TabController(
    length: _tabs.length,
    vsync: this,
  )..addListener(() => setState(() {}));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: .start,
      children: [
        TabBar(
          controller: _controller,
          isScrollable: true,
          tabAlignment: .start,
          dividerHeight: 0,
          padding: .symmetric(horizontal: 12.w),
          labelPadding: .symmetric(horizontal: 16.w),
          indicatorColor: AppColors.primaryColor,
          indicatorSize: .label,
          indicatorWeight: 3,
          labelColor: colorScheme.onSurface,
          unselectedLabelColor: colorScheme.onSurface.withValues(alpha: 0.5),
          labelStyle: TextStyle(
            fontFamily: AppStrings.fontFamily,
            fontSize: 18.sp,
            fontWeight: FontWeightHelper.bold,
          ),
          unselectedLabelStyle: TextStyle(
            fontFamily: AppStrings.fontFamily,
            fontSize: 16.sp,
            fontWeight: FontWeightHelper.medium,
          ),
          tabs: [for (final tab in _tabs) Tab(text: tab)],
        ),
        verticalSpace(24),
        SizedBox(
          height: 250.h,
          child: switch (_controller.index) {
            0 => _SongsRow(songs: widget.songs),
            2 => _ArtistsRow(songs: widget.songs),
            _ => Center(
              child: CustomText(
                text: AppStrings.tabComingSoon,
                color: colorScheme.onSurface.withValues(alpha: 0.6),
                size: 15,
                weight: FontWeightHelper.medium,
              ),
            ),
          },
        ),
      ],
    );
  }
}

class _SongsRow extends StatelessWidget {
  const _SongsRow({required this.songs});

  final List<SongEntity> songs;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: .symmetric(horizontal: 28.w),
      itemCount: songs.length,
      separatorBuilder: (_, _) => horizontalSpace(14),
      itemBuilder: (context, index) => SongCard(
        song: songs[index],
        onTap: () => context.playSongs(songs, index),
      ),
    );
  }
}

/// One circle per artist found in the songs.
class _ArtistsRow extends StatelessWidget {
  const _ArtistsRow({required this.songs});

  final List<SongEntity> songs;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final artists = <int, SongEntity>{
      for (final song in songs) song.artistId: song,
    }.values.toList();

    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: .symmetric(horizontal: 28.w),
      itemCount: artists.length,
      separatorBuilder: (_, _) => horizontalSpace(18),
      itemBuilder: (context, index) {
        final song = artists[index];
        return GestureDetector(
          onTap: () => Navigator.pushNamed(
            context,
            Routes.artistScreen,
            arguments: song.artistId,
          ),
          child: SizedBox(
            width: 120.r,
            child: Column(
              children: [
                AppNetworkImage(
                  url: song.artworkUrl,
                  width: 120.r,
                  height: 120.r,
                  borderRadius: .circular(60.r),
                ),
                verticalSpace(12),
                CustomText(
                  text: song.artist,
                  color: colorScheme.onSurface,
                  size: 15,
                  weight: FontWeightHelper.bold,
                  overflow: .ellipsis,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

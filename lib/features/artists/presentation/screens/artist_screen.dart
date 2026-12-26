import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:spotify/core/constants/spacing.dart';
import 'package:spotify/core/helpers/app_strings.dart';
import 'package:spotify/core/themes/app_colors.dart';
import 'package:spotify/core/themes/font_weight_helpers.dart';
import 'package:spotify/core/widgets/app_network_image.dart';
import 'package:spotify/core/widgets/custom_back_button.dart';
import 'package:spotify/core/widgets/custom_snack_bar.dart';
import 'package:spotify/core/widgets/custom_text.dart';
import 'package:spotify/core/widgets/error_view.dart';
import 'package:spotify/features/artists/presentation/bloc/artist_cubit.dart';
import 'package:spotify/features/artists/presentation/widgets/album_card.dart';
import 'package:spotify/features/music_player/presentation/bloc/music_player_cubit.dart';
import 'package:spotify/features/music_player/presentation/helpers/play_songs.dart';
import 'package:spotify/features/songs/domain/entities/artist_details_entity.dart';
import 'package:spotify/features/songs/presentation/widgets/song_tile.dart';

class ArtistScreen extends StatelessWidget {
  const ArtistScreen({super.key, required this.artistId});

  final int artistId;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ArtistCubit, ArtistState>(
      listenWhen: (_, current) =>
          current is ArtistLoaded && current.errorMessage != null,
      listener: (context, state) {
        if (state case ArtistLoaded(:final errorMessage?)) {
          showCustomSnackBar(context, errorMessage, isError: true);
        }
      },
      builder: (context, state) => Scaffold(
        body: switch (state) {
          ArtistLoading() => const _Placeholder(
            child: CircularProgressIndicator(color: AppColors.primaryColor),
          ),
          ArtistError(:final message) => _Placeholder(
            child: ErrorView(
              message: message,
              onRetry: () => context.read<ArtistCubit>().load(artistId),
            ),
          ),
          ArtistLoaded() => _ArtistContent(state: state),
        },
      ),
    );
  }
}

/// Loading / error body that keeps a back button.
class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Stack(
        children: [
          Center(child: child),
          Padding(padding: .all(16.r), child: const CustomBackButton()),
        ],
      ),
    );
  }
}

class _ArtistContent extends StatelessWidget {
  const _ArtistContent({required this.state});

  final ArtistLoaded state;

  @override
  Widget build(BuildContext context) {
    final artist = state.artist;
    final songs = state.visibleSongs;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _ArtistHeader(artist: artist)),
        SliverToBoxAdapter(child: verticalSpace(24)),
        if (artist.albums.isNotEmpty) ...[
          const SliverToBoxAdapter(child: _SectionTitle(AppStrings.albums)),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 190.h,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: .symmetric(horizontal: 24.w),
                itemCount: artist.albums.length,
                separatorBuilder: (_, _) => horizontalSpace(14),
                itemBuilder: (context, index) {
                  final album = artist.albums[index];
                  return AlbumCard(
                    album: album,
                    isSelected: album.id == state.selectedAlbumId,
                    onTap: () =>
                        context.read<ArtistCubit>().selectAlbum(album.id),
                  );
                },
              ),
            ),
          ),
          SliverToBoxAdapter(child: verticalSpace(20)),
        ],
        SliverToBoxAdapter(
          child: _SectionTitle(
            AppStrings.songs,
            trailing: songs.isEmpty
                ? null
                : IconButton(
                    tooltip: AppStrings.shufflePlay,
                    onPressed: () async {
                      final player = context.read<MusicPlayerCubit>();
                      if (!player.state.isShuffle) await player.toggleShuffle();
                      if (!context.mounted) return;
                      context.playSongs(songs, Random().nextInt(songs.length));
                    },
                    icon: const Icon(
                      Icons.shuffle_rounded,
                      color: AppColors.primaryColor,
                    ),
                  ),
          ),
        ),
        if (state.isLoadingAlbum)
          SliverToBoxAdapter(
            child: Padding(
              padding: .all(24.r),
              child: const Center(
                child: CircularProgressIndicator(color: AppColors.primaryColor),
              ),
            ),
          )
        else
          SliverPadding(
            padding: .fromLTRB(24.w, 0, 16.w, 32.h),
            sliver: SliverList.builder(
              itemCount: songs.length,
              itemBuilder: (context, index) => SongTile(
                song: songs[index],
                onTap: () => context.playSongs(songs, index),
              ),
            ),
          ),
      ],
    );
  }
}

class _ArtistHeader extends StatelessWidget {
  const _ArtistHeader({required this.artist});

  final ArtistDetailsEntity artist;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final topInset = MediaQuery.paddingOf(context).top;

    return Column(
      children: [
        Stack(
          children: [
            AppNetworkImage(
              url: artist.imageUrl,
              width: double.infinity,
              height: 290.h + topInset,
              borderRadius: .only(
                bottomLeft: .circular(60.r),
                bottomRight: .circular(60.r),
              ),
            ),
            Positioned(
              top: topInset + 12.h,
              left: 16.w,
              child: const CustomBackButton(onImage: true),
            ),
          ],
        ),
        verticalSpace(18),
        Padding(
          padding: .symmetric(horizontal: 32.w),
          child: Column(
            children: [
              CustomText(
                text: artist.name,
                color: colorScheme.onSurface,
                size: 22,
                weight: FontWeightHelper.bold,
                overflow: .ellipsis,
              ),
              verticalSpace(6),
              CustomText(
                text: AppStrings.artistStats(
                  artist.albums.length,
                  artist.trackCount,
                ),
                color: colorScheme.onSurface.withValues(alpha: 0.6),
                size: 12,
                weight: FontWeightHelper.regular,
              ),
              verticalSpace(12),
              CustomText(
                text: AppStrings.artistBio(artist.name, artist.genre),
                color: colorScheme.onSurface.withValues(alpha: 0.6),
                size: 13,
                weight: FontWeightHelper.regular,
                maxLines: 4,
                overflow: .ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text, {this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: .fromLTRB(24.w, 0, 12.w, 12.h),
      child: Row(
        children: [
          Expanded(
            child: CustomText(
              text: text,
              color: Theme.of(context).colorScheme.onSurface,
              size: 20,
              weight: FontWeightHelper.bold,
              textAlign: .start,
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

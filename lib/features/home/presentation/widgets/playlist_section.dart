import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:spotify/core/constants/spacing.dart';
import 'package:spotify/core/helpers/app_strings.dart';
import 'package:spotify/core/themes/font_weight_helpers.dart';
import 'package:spotify/core/widgets/custom_text.dart';
import 'package:spotify/features/music_player/presentation/helpers/play_songs.dart';
import 'package:spotify/features/songs/domain/entities/song_entity.dart';
import 'package:spotify/features/songs/presentation/widgets/song_tile.dart';

/// "Playlist" header with See More / See Less and the song rows.
class PlaylistSection extends StatefulWidget {
  const PlaylistSection({super.key, required this.songs});

  final List<SongEntity> songs;

  @override
  State<PlaylistSection> createState() => _PlaylistSectionState();
}

class _PlaylistSectionState extends State<PlaylistSection> {
  static const _collapsedCount = 4;
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final songs = widget.songs;
    final canExpand = songs.length > _collapsedCount;
    final visibleCount = _expanded || !canExpand ? songs.length : _collapsedCount;

    return Padding(
      padding: .symmetric(horizontal: 28.w),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              CustomText(
                text: AppStrings.playlist,
                color: colorScheme.onSurface,
                size: 20,
                weight: FontWeightHelper.bold,
              ),
              if (canExpand)
                GestureDetector(
                  onTap: () => setState(() => _expanded = !_expanded),
                  child: CustomText(
                    text: _expanded ? AppStrings.seeLess : AppStrings.seeMore,
                    color: colorScheme.onSurface.withValues(alpha: 0.8),
                    size: 12,
                    weight: FontWeightHelper.regular,
                  ),
                ),
            ],
          ),
          verticalSpace(14),
          for (var i = 0; i < visibleCount; i++)
            SongTile(
              song: songs[i],
              onTap: () => context.playSongs(songs, i),
            ),
        ],
      ),
    );
  }
}

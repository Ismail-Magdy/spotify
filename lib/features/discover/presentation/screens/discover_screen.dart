import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:spotify/core/constants/spacing.dart';
import 'package:spotify/core/helpers/app_strings.dart';
import 'package:spotify/core/themes/app_colors.dart';
import 'package:spotify/core/themes/font_weight_helpers.dart';
import 'package:spotify/core/widgets/custom_text.dart';
import 'package:spotify/core/widgets/custom_text_field.dart';
import 'package:spotify/core/widgets/error_view.dart';
import 'package:spotify/features/discover/presentation/bloc/search_cubit.dart';
import 'package:spotify/features/music_player/presentation/helpers/play_songs.dart';
import 'package:spotify/features/songs/presentation/widgets/song_tile.dart';

/// The Discover tab: search the catalog.
class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key, this.searchFocusNode});

  /// Lets the shell focus the field when Home's search icon is tapped.
  final FocusNode? searchFocusNode;

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final cubit = context.read<SearchCubit>();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: true,
        scrolledUnderElevation: 0,
        title: CustomText(
          text: AppStrings.discover,
          color: colorScheme.onSurface,
          size: 18,
          weight: FontWeightHelper.bold,
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: .symmetric(horizontal: 24.w, vertical: 8.h),
            child: CustomTextField(
              hintText: AppStrings.searchHint,
              controller: _controller,
              focusNode: widget.searchFocusNode,
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: AppColors.greyTextColor,
              ),
              textInputAction: TextInputAction.search,
              onChanged: cubit.onQueryChanged,
              onFieldSubmitted: cubit.search,
            ),
          ),
          Expanded(
            child: BlocBuilder<SearchCubit, SearchState>(
              builder: (context, state) => switch (state) {
                SearchIdle() => const _Hint(
                  icon: Icons.search_rounded,
                  text: AppStrings.searchPrompt,
                ),
                SearchLoading() => const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primaryColor,
                  ),
                ),
                SearchError(:final term, :final message) => ErrorView(
                  message: message,
                  onRetry: () => cubit.search(term),
                ),
                SearchLoaded(:final songs) when songs.isEmpty => const _Hint(
                  icon: Icons.music_off_rounded,
                  text: AppStrings.noResults,
                ),
                SearchLoaded(:final songs) => ListView.builder(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: .fromLTRB(24.w, 8.h, 16.w, 24.h),
                  itemCount: songs.length,
                  itemBuilder: (context, index) => SongTile(
                    song: songs[index],
                    leading: SongTileLeading.artwork,
                    trailing: SongTileTrailing.options,
                    onTap: () {
                      FocusScope.of(context).unfocus();
                      context.playSongs(songs, index);
                    },
                  ),
                ),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface.withValues(
      alpha: 0.5,
    );
    return Center(
      child: Column(
        mainAxisSize: .min,
        children: [
          Icon(icon, size: 56.r, color: color),
          verticalSpace(12),
          CustomText(
            text: text,
            color: color,
            size: 15,
            weight: FontWeightHelper.medium,
            maxLines: 2,
          ),
        ],
      ),
    );
  }
}

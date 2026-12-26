import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:spotify/core/constants/spacing.dart';
import 'package:spotify/core/themes/app_colors.dart';
import 'package:spotify/core/themes/font_weight_helpers.dart';
import 'package:spotify/core/widgets/app_network_image.dart';
import 'package:spotify/core/widgets/custom_text.dart';
import 'package:spotify/features/songs/domain/entities/album_entity.dart';

class AlbumCard extends StatelessWidget {
  const AlbumCard({
    super.key,
    required this.album,
    required this.onTap,
    this.isSelected = false,
  });

  final AlbumEntity album;
  final VoidCallback onTap;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 140.w,
        child: Column(
          crossAxisAlignment: .start,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: .all(isSelected ? 3.r : 0),
              decoration: BoxDecoration(
                color: AppColors.primaryColor,
                borderRadius: .circular(30.r),
              ),
              child: AppNetworkImage(
                url: album.artworkUrl,
                width: 140.w,
                height: 140.w,
                borderRadius: .circular(isSelected ? 27.r : 30.r),
              ),
            ),
            verticalSpace(10),
            CustomText(
              text: album.title,
              color: isSelected
                  ? AppColors.primaryColor
                  : Theme.of(context).colorScheme.onSurface,
              size: 14,
              weight: FontWeightHelper.bold,
              textAlign: .start,
              overflow: .ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

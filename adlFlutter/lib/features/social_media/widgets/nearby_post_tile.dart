import 'dart:ui';

import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class NearbyPostTile extends StatelessWidget {
  const NearbyPostTile({
    super.key,
    required this.username,
    required this.profilePic,
    required this.isFollowed,
    required this.postTime,
    required this.text,
    required this.images,
    required this.likes,
    required this.comments,
    this.onTap,
    this.onImageTap,
    this.userId,
  });

  final String username;
  final String profilePic;
  final bool isFollowed;
  final String postTime;
  final String text;
  final List<String> images;
  final int likes;
  final int comments;
  final void Function()? onTap;
  final void Function(int index)? onImageTap;
  final int? userId;

  @override
  Widget build(BuildContext context) {
    final trimmedText = text.trim();
    final avtarSize = ScreenSize.width / 6;
    final content = Stack(
      alignment: AlignmentGeometry.centerLeft,
      children: [
        Row(
          children: [
            SizedBox(width: ScreenSize.width / 12),
            Expanded(
              child: Container(
                padding: EdgeInsets.only(
                  left: ScreenSize.width / 8.5,
                  right: AppSpacing.md,
                  top: AppSpacing.md,
                  bottom: AppSpacing.md,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(17),
                  color: Colors.grey.shade100.withValues(alpha:.15),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(context),
                    if (trimmedText.isNotEmpty) ...[
                      SizedBox(height: AppSpacing.md),
                      AppText(
                        trimmedText,
                        style: TextStyles.body1(context).copyWith(
                          color: AppColor.white.withValues(alpha:.7),
                          height: 1.3,
                        ),
                      ),
                    ],
                    if (images.isNotEmpty) ...[
                      SizedBox(height: AppSpacing.md),
                      _buildMediaPreview(context),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
        GestureDetector(
          onTap: userId != null && userId! > 0
              ? () {
                  context.push(
                    RoutePath.userProfileVisit,
                    extra: {'userId': userId!},
                  );
                }
              : null,
          child: Container(
            width: avtarSize,
            height: avtarSize,
            decoration: BoxDecoration(
              border: Border.all(
                color: Colors.grey.shade100.withValues(alpha:.15),
                width: 3,
              ),
              shape: BoxShape.circle,
              image: DecorationImage(image: NetworkImage(profilePic)),
            ),
          ),
        ),
      ],
    );

    if (onTap != null) {
      return GestureDetector(onTap: onTap, child: content);
    }
    return content;
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: GestureDetector(
            onTap: userId != null && userId! > 0
                ? () {
                    context.push(
                      RoutePath.userProfileVisit,
                      extra: {'userId': userId!},
                    );
                  }
                : null,
            child: AppText(
              username,
              style: TextStyles.body1(
                context,
              ).copyWith(
                color: AppColor.white,
                fontWeight: FontWeight.w600,
                decoration: userId != null && userId! > 0
                    ? TextDecoration.underline
                    : null,
                decorationColor: AppColor.white.withValues(alpha:0.5),
              ),
            ),
          ),
        ),
        // _buildStatusChip(
        //   context,
        //   label: isFollowed ? 'Following' : 'Follow',
        //   backgroundColor: isFollowed
        //       ? AppColor.white.withValues(alpha:.1)
        //       : AppColor.primary,
        //   foregroundColor: isFollowed
        //       ? AppColor.white.withValues(alpha:.85)
        //       : AppColor.white,
        // ),
        // Icon(Icons.more_vert, color: AppColor.white),
      ],
    );
  }

  Widget _buildStatusChip(
    BuildContext context, {
    required String label,
    required Color backgroundColor,
    required Color foregroundColor,
  }) {
    return Container(
      margin: EdgeInsets.only(right: AppSpacing.sm),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: AppText(
        label,
        style: TextStyles.viewAllBtn(context).copyWith(color: foregroundColor),
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Row(
      children: [
        AppText(
          postTime,
          style: TextStyles.viewAllBtn(
            context,
          ).copyWith(color: AppColor.white.withValues(alpha:.4)),
        ),
        const Spacer(),
        _buildActionStat(
          context,
          icon: Icons.thumb_up_alt_outlined,
          value: likes,
        ),
        SizedBox(width: AppSpacing.md),
        _buildActionStat(context, icon: Icons.comment, value: comments),
      ],
    );
  }

  Widget _buildActionStat(
    BuildContext context, {
    required IconData icon,
    required int value,
  }) {
    return Row(
      children: [
        IconButton(
          onPressed: () {},
          icon: Icon(icon),
          color: AppColor.white.withValues(alpha:.5),
        ),
        AppText(
          '$value',
          style: TextStyles.body1(context).copyWith(
            color: AppColor.white.withValues(alpha:.6),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildMediaPreview(BuildContext context) {
    // if (images.length == 0) {
    //   return _buildSingleImage(images.first);
    // }
    return _buildImageGrid(context);
  }

  Widget _buildSingleImage(String imageUrl) {
    return GestureDetector(
      onTap: () => onImageTap?.call(0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: AspectRatio(
          aspectRatio: 4 / 2,
          child: Image.network(imageUrl, fit: BoxFit.cover),
        ),
      ),
    );
  }

  Widget _buildImageGrid(BuildContext context) {
    final displayImages = images.length > 6 ? images.sublist(0, 6) : images;
    final overflowCount = images.length - displayImages.length;
    final crossAxisCount = 4;

    return GridView.builder(
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 6,
        mainAxisSpacing: 6,
      ),
      itemCount: displayImages.length,
      itemBuilder: (context, index) {
        final showOverlay =
            overflowCount > 0 && index == displayImages.length - 1;
        final isLocked = index >= 2;

        return GestureDetector(
          onTap: () => onImageTap?.call(index),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (isLocked)
                  ImageFiltered(
                    imageFilter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                    child: CachedImage(
                      imageUrl: displayImages[index],
                      fit: BoxFit.cover,
                      color: Colors.black.withValues(alpha:.25),
                      colorBlendMode: BlendMode.darken,
                    ),
                  )
                else
                  Image.network(displayImages[index], fit: BoxFit.cover),
                if (isLocked || showOverlay)
                  Container(
                    color: Colors.black.withValues(alpha:isLocked ? .35 : .45),
                    alignment: Alignment.center,
                    child: showOverlay
                        ? Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.lock, color: AppColor.white, size: 24),
                              SizedBox(height: AppSpacing.xs),
                              AppText(
                                '+$overflowCount',
                                style: TextStyles.heading3(
                                  context,
                                ).copyWith(color: AppColor.white),
                              ),
                            ],
                          )
                        : Icon(Icons.lock, color: AppColor.white, size: 24),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

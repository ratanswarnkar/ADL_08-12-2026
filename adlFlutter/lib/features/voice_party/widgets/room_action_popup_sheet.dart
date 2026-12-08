import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/assets_const.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/generated/assets.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';

/// Reusable popup sheet for room actions with image and customizable content
class RoomActionPopupSheet extends StatelessWidget {
  final String imagePath;
  final String? title;
  final List<Widget>? additionalContent;
  final VoidCallback? onClose;

  const RoomActionPopupSheet({
    super.key,
    required this.imagePath,
    this.title,
    this.additionalContent,
    this.onClose,
  });

  /// Show the popup dialog
  static void show({
    required BuildContext context,
    required String imagePath,
    String? title,
    List<Widget>? additionalContent,
    VoidCallback? onClose,
  }) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      builder: (context) => RoomActionPopupSheet(
        imagePath: imagePath,
        title: title,
        additionalContent: additionalContent,
        onClose: onClose,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      // insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 500,
            width: 400,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage(
                  Assets.assets.images.room.popUpBackground.path,
                ),
                fit: BoxFit.contain,
              ),
              // color: Colors.red,
              borderRadius: BorderRadius.circular(25),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Grid with 8 boxes (3 columns) - centered
                  Center(
                    child: SizedBox(
                      width: 240, // Fixed width to make boxes smaller
                      child: GridView.builder(
                        clipBehavior: Clip.none,
                        padding: EdgeInsets.zero,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              crossAxisSpacing: AppSpacing.sm,
                              mainAxisSpacing: AppSpacing.sm,
                              childAspectRatio: 1.0,
                            ),
                        itemCount: 6,
                        itemBuilder: (context, index) {
                          return _buildGiftBox(context, index);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Center(
            child: Container(
              height: 25,
              width: 25,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white),
              ),
              child: IconButton(
                onPressed: () {
                  Navigator.pop(context);
                  onClose?.call();
                },
                padding: EdgeInsets.zero,
                icon: Icon(Icons.close, color: Colors.white, size: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGiftBox(BuildContext context, int index) {
    // Different gift images for each box (you can customize these)
    final giftImages = [
      Assets.assets.icons.profile.goldCoin.path,
      Assets.assets.icons.profile.giftBox.path,
      Assets.assets.icons.levels.lavelOne.path,
      Assets.assets.images.family.goldPank.path,
      Assets.assets.images.homeSection.homeFrameThree.path,
      Assets.assets.icons.myProfile.profileCircle.path,
    ];

    // Sample coin values for each gift
    final coinValues = [100, 200, 150, 300, 250, 180, 120, 220];

    final giftImage = giftImages[index % giftImages.length];
    final coinValue = coinValues[index % coinValues.length];

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.black.withValues(alpha: 0.3),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Gift Image
          Flexible(
            child: Image.asset(
              giftImage,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return Icon(
                  Icons.card_giftcard,
                  color: AppColor.white.withValues(alpha: 0.5),
                  size: 40,
                );
              },
            ),
          ),
          const SizedBox(height: 4),
          // Coins display
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(Graphics.goldCoinIcon, width: 12, height: 12),
              const SizedBox(width: 4),
              Flexible(
                child: AppText(
                  '$coinValue',
                  style: TextStyles.caption(context).copyWith(
                    color: AppColor.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

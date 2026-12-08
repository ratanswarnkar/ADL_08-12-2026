import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/assets_const.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/applied_effect/providers/apply_effect_controller_provider.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/shared/widgets/app_bar_back_button.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../settings/models/gift.dart';
import '../../store/models/gift_transaction.dart';
import '../../../core/routes/route_name.dart';

class ViewPurchasedGiftSheet extends ConsumerWidget {
  const ViewPurchasedGiftSheet({
    super.key,
    required this.gift,
    required this.transaction,
  });

  final Gift gift;
  final GiftTransaction transaction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: AppColor.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: AppBarBackButton(
          btnBgColor: AppColor.white.withValues(alpha: .2),
        ),
        actions: [
          TextButton(
            onPressed: () => _onWearPressed(context, ref),
            child: AppText(
              'Wear',
              style: TextStyles.body1(
                context,
              ).copyWith(color: AppColor.primary, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
      body: Container(
        padding: EdgeInsetsGeometry.only(bottom: AppSpacing.bottomPad(context)),
        width: ScreenSize.width,
        decoration: BoxDecoration(
          borderRadius: BorderRadiusGeometry.only(
            topRight: Radius.circular(15),
            topLeft: Radius.circular(15),
          ),
          gradient: LinearGradient(
            begin: AlignmentGeometry.topCenter,
            end: AlignmentGeometry.bottomCenter,
            colors: [
              AppColor.primary.withValues(alpha: .05),
              AppColor.white,
              AppColor.white,
            ],
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppSpacing.sizedBoxSm,
            // Gift animation/image
            CachedImage(
              imageUrl: gift.animation,
              height: ScreenSize.width / 1.9,
              fit: BoxFit.fitHeight,
            ),
            AppSpacing.sizedBoxLg,
            // Gift name and price
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: AppText(
                      gift.name,
                      style: TextStyles.heading4(context),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        Graphics.diamondIcon,
                        width: AspectSize.scale(context, 25),
                      ),
                      AppSpacing.sizedBoxXs,
                      const SizedBox(width: 5),
                      AppText(
                        '${gift.coinValue}',
                        style: TextStyles.heading4(context).copyWith(
                          color: AppColor.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            AppSpacing.sizedBoxSm,
            // Purchase date info
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.green.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      CupertinoIcons.check_mark_circled_solid,
                      color: Colors.green,
                      size: AspectSize.scale(context, 20),
                    ),
                    AppSpacing.sizedBoxXs,
                    AppText(
                      'Purchased on ${_formatDate(_parseDate(transaction.createdAt))}',
                      style: TextStyles.caption(context).copyWith(
                        color: Colors.green.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // AppSpacing.sizedBoxLg,
            // Sent gift button
            Padding(
              padding: EdgeInsetsGeometry.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.lg,
              ),
              child: AppButton(
                text: 'Sent gift',
                icon: CupertinoIcons.gift,
                height: 50,
                mainAxisAlignment: MainAxisAlignment.center,
                color: AppColor.activeBlue,
                isEnabled: true,
                onPressed: () {
                  // Navigate to a screen where user can select recipient
                  // For now, we'll navigate to home or a gift sending screen
                  if (context.mounted) {
                    context.pop(); // Close the sheet first
                    // TODO: Navigate to gift sending screen or room selection
                    // For now, show a message
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Select a room or user to send "${gift.name}" gift',
                        ),
                        behavior: SnackBarBehavior.floating,
                        action: SnackBarAction(
                          label: 'Go to Rooms',
                          onPressed: () {
                            // Navigate to home screen with rooms
                            context.go(RoutePath.home);
                          },
                        ),
                      ),
                    );
                  }
                },
              ),
            ),
            // AppSpacing.sizedBoxXs,
          ],
        ),
      ),
    );
  }

  Future<void> _onWearPressed(BuildContext context, WidgetRef ref) async {
    final user = ref.read(localUserProvider).value;
    if (user == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please login to wear this item'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return;
    }
    final controller = ref.read(applyEffectControllerProvider);
    final success = await controller.applyEffect(
      userId: user.id,
      itemId: gift.id,
    );
    if (!context.mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Now wearing "${gift.name}"'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.green,
        ),
      );
      context.pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('"${gift.name}" cannot be worn or failed to apply'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  DateTime _parseDate(String dateString) {
    try {
      return DateTime.parse(dateString);
    } catch (e) {
      // If parsing fails, return current date as fallback
      return DateTime.now();
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      // Format as MM/DD/YYYY or similar
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}

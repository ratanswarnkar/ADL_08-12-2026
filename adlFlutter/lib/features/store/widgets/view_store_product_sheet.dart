import 'package:grandMastii/core/theme/back_ground_theme.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/assets_const.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/shared/widgets/app_bar_back_button.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../settings/models/gift.dart';
import '../../profile/providers/local_user_provider.dart';
import '../providers/gift_purchase_provider.dart';
import '../../settings/providers/wallet_provider.dart';
import '../../settings/providers/wallet_state.dart';
import '../../voice_call/widgets/purchasing_sheet.dart';

class ViewStoreProductSheet extends ConsumerWidget {
  const ViewStoreProductSheet({super.key, required this.gift, this.tabIndex});
  final Gift gift;
  final int? tabIndex;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final purchaseState = ref.watch(giftPurchaseControllerProvider);
    final userAsync = ref.watch(localUserProvider);

    // Listen to purchase state changes to show messages
    ref.listen<GiftPurchaseState>(giftPurchaseControllerProvider, (
      previous,
      next,
    ) {
      if (next.status == GiftPurchaseStatus.success &&
          next.successMessage != null) {
        showSuccessMessage(context, next.successMessage!);
        if (context.mounted) {
          context.pop();
        }
        // Reset state after showing message
        ref.read(giftPurchaseControllerProvider.notifier).reset();
      } else if (next.status == GiftPurchaseStatus.error &&
          next.errorMessage != null) {
        showErrorMessage(context, next.errorMessage!);
        // Reset state after showing error message
        ref.read(giftPurchaseControllerProvider.notifier).reset();
      }
    });
    debugPrint("fff: ${gift.animation}");
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: AppColor.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: AppBarBackButton(
          btnBgColor: AppColor.primary.withValues(alpha: .2),
        ),
      ),
      body: Container(
        color: AppColor.primary.withValues(alpha: 0.1),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppSpacing.sizedBoxLg,
            CachedImage(
              imageUrl: gift.animation,
              height: ScreenSize.width / 2,
              fit: BoxFit.fitHeight,
            ),
            AppSpacing.sizedBoxLg,
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                children: [
                  AppText(
                    gift.name,
                    style: TextStyles.heading4(context),
                    color: AppColor.bottomNavDarkBg,
                  ),
                  Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        Graphics.diamondIcon,
                        width: AspectSize.scale(context, 30),
                      ),
                      AppSpacing.sizedBoxXs,
                      const SizedBox(width: 5),
                      AppText(
                        '${gift.coinValue}',
                        style: TextStyles.heading4(context).copyWith(
                          color: AppColor.bottomNavDarkBg,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            AppSpacing.sizedBoxLg,
            Padding(
              padding: EdgeInsetsGeometry.symmetric(
                horizontal: AppSpacing.md,
                // vertical: AppSpacing.lg,
              ),
              child: Row(
                children: [
                  // Expanded(
                  //   child: AppButton(
                  //     text: 'Sent gift',
                  //     icon: CupertinoIcons.gift,
                  //     height: 45,
                  //     mainAxisAlignment: MainAxisAlignment.center,
                  //     color: AppColor.activeBlue,
                  //     isEnabled: true,
                  //   ),
                  // ),
                  AppSpacing.sizedBoxMd,
                  Expanded(
                    child: AppButton(
                      text: purchaseState.status == GiftPurchaseStatus.loading
                          ? 'Purchasing...'
                          : 'Purchase',
                      icon: purchaseState.status == GiftPurchaseStatus.loading
                          ? null
                          : CupertinoIcons.check_mark_circled,
                      height: 45,
                      mainAxisAlignment: MainAxisAlignment.center,
                      isEnabled:
                          purchaseState.status != GiftPurchaseStatus.loading,
                      isLoading:
                          purchaseState.status == GiftPurchaseStatus.loading,
                      color: Colors.orange,
                      onPressed: () async {
                        userAsync.whenData((user) async {
                          if (user == null) {
                            showErrorMessage(
                              context,
                              'User not found. Please login again.',
                            );
                            return;
                          }

                          // Ensure wallet is loaded
                          final walletState = ref.read(
                            walletControllerProvider,
                          );
                          if (walletState.status == WalletStatus.initial) {
                            await ref
                                .read(walletControllerProvider.notifier)
                                .loadWallet(user.id);
                          }
                          final currentWallet = ref.read(walletProvider);

                          // Check if user has enough gold/coins (gifts use gold)
                          final currentGold = currentWallet?.gold ?? 0;
                          if (currentGold < gift.coinValue) {
                            showInfoMessage(
                              context,
                              'Insufficient coin! You need ${gift.coinValue} coin but you have $currentGold. Please purchase coin first.',
                            );
                            if (context.mounted) {
                              Future.delayed(
                                const Duration(milliseconds: 2000),
                                () {
                                  if (context.mounted) {
                                    showModalBottomSheet(
                                      context: context,
                                      backgroundColor: AppColor.bottomNavDarkBg,
                                      constraints: BoxConstraints(
                                        maxHeight: ScreenSize.height / 1.3,
                                      ),
                                      isScrollControlled: true,
                                      builder: (context) =>
                                          const PurchasingSheet(
                                            showGoldTab: true,
                                          ),
                                    );
                                  }
                                },
                              );
                            }
                            return;
                          }

                          // Purchase gift - listener will handle showing messages
                          await ref
                              .read(giftPurchaseControllerProvider.notifier)
                              .purchaseGift(userId: user.id, giftId: gift.id);
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
            AppSpacing.sizedBoxLg,
            AppSpacing.sizedBoxLg,
            AppSpacing.sizedBoxLg,
          ],
        ),
      ),
    );
  }
}

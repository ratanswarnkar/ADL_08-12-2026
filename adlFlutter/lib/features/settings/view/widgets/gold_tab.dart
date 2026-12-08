import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/assets_const.dart';
import 'package:grandMastii/features/profile/providers/followers_following_provider.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/seller/providers/seller_list_provider.dart';
import 'package:grandMastii/features/settings/models/gold_package.dart';
import 'package:grandMastii/features/settings/providers/config_provider.dart';
import 'package:grandMastii/features/settings/providers/gold_purchase_provider.dart';
import 'package:grandMastii/features/settings/view/widgets/wallet_banner_slider.dart';
import 'package:grandMastii/features/settings/providers/wallet_provider.dart';
import 'package:grandMastii/generated/assets.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/color_const.dart';

class _PaymentMethod {
  final String label;
  final String? iconPath;
  final IconData icon;

  const _PaymentMethod({
    required this.label,
    this.iconPath,
    this.icon = Icons.credit_card,
  });
}

final _paymentMethods = [
  _PaymentMethod(
    label: 'ADL VoiceChat Official agent',
    iconPath: Assets.assets.icons.appIcon.path,
  ),
  _PaymentMethod(
    label: 'Google Pay',
    iconPath: Assets.assets.icons.profile.googlePay.path,
  ),
  _PaymentMethod(label: 'PhonePe', icon: Icons.phone_android),
  _PaymentMethod(label: 'Paytm', icon: Icons.account_balance_wallet),
];

class GoldTabContent extends ConsumerStatefulWidget {
  final bool shouldShowLvlCard;
  const GoldTabContent({super.key, this.shouldShowLvlCard = true});

  @override
  ConsumerState<GoldTabContent> createState() => _GoldTabContentState();
}

class _GoldTabContentState extends ConsumerState<GoldTabContent> {
  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final goldPackages = ref.read(goldPackagesProvider);
      if (goldPackages.isNotEmpty) {
        final popularIndex = goldPackages.indexWhere(
          (pkg) => pkg.isPopular == 1,
        );
        setState(() {
          selectedIndex = popularIndex >= 0 ? popularIndex : 0;
        });
      }
    });
  }

  void _onPackageSelected(int index) {
    final goldPackages = ref.read(goldPackagesProvider);
    if (index >= 0 && index < goldPackages.length) {
      setState(() {
        selectedIndex = index;
      });
    }
  }

  void _onPaymentMethodTap(BuildContext context, int index) {
    switch (index) {
      case 0:
        // Faby Star - show seller list with real-time API data
        ref.invalidate(sellerListRefreshProvider);
        context.push(RoutePath.sellerListScreen);
        break;
      case 1:
        // Google Pay
        break;
      case 2:
        // PhonePe
        break;
      case 3:
        // Paytm
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final goldPackages = ref.watch(goldPackagesProvider);
    final wallet = ref.watch(walletProvider);
    final selectedPackage =
        goldPackages.isNotEmpty &&
            selectedIndex >= 0 &&
            selectedIndex < goldPackages.length
        ? goldPackages[selectedIndex]
        : null;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: AlignmentGeometry.bottomCenter,
          colors: !widget.shouldShowLvlCard
              ? [AppColor.white, AppColor.white]
              : [
                  AppColor.primary.withValues(alpha: .8),
                  AppColor.primary.withValues(alpha: .3),
                  AppColor.primary.withValues(alpha: 0),
                  AppColor.primary.withValues(alpha: 0),
                ],
        ),
        // gradient: LinearGradient(
        //   begin: Alignment.topCenter,
        //   end: AlignmentGeometry.bottomCenter,
        //   colors: [Color(0xffffcc33), AppColor.white, AppColor.white],
        // ),
      ),
      padding: EdgeInsetsGeometry.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
      ),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: ScreenSize.height * 0.13,
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 5,
                    offset: Offset(0, 2),
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: Stack(
                children: [
                  ClipPath(
                    clipper: _SpeechBubbleClipper(),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.purple.withValues(alpha: 3),
                            AppColor.primary.withValues(alpha: 1.2),
                            // Color(0xffffa726),
                          ],
                        ),
                      ),
                      padding: EdgeInsetsGeometry.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,

                            children: [
                              Column(
                                children: [
                                  Row(
                                    children: [
                                      Image.asset(
                                        Assets
                                            .assets
                                            .icons
                                            .profile
                                            .diamond
                                            .path,
                                        scale: 20,
                                      ),
                                      AppSpacing.sizedBoxSm,
                                      AppText(
                                        'balance :',
                                        style: TextStyles.body(context)
                                            .copyWith(
                                              color: AppColor.white,
                                              height: 0,
                                            ),
                                      ),
                                    ],
                                  ),
                                  AppText(
                                    (wallet?.diamonds ?? 0).toString(),
                                    style: TextStyles.heading1(context)
                                        .copyWith(
                                          color: AppColor.white,
                                          height: 0,
                                        ),
                                  ),
                                ],
                              ),
                              AppButton(
                                isEnabled: true,
                                onPressed: () => context.push(
                                  RoutePath.goldRechargeRecordsScreen,
                                ),
                                gradientColors: [
                                  Colors.purple.shade100,
                                  AppColor.primary.withValues(alpha: 0.8),
                                  // Color(0xfff97316).withValues(alpha: 0.9),
                                  // Color(0xffffb347).withValues(alpha: 0.9),
                                  // Color(0xffffcc33),
                                ],
                                text: 'Recharge records',
                                textColor: Colors.black,
                                fontWeight: FontWeight.w600,
                                fSize: 8,
                                height: 24,
                                width: 100,
                                shadowAllowed: true,
                                border: Border.all(color: Colors.white54),
                              ),
                            ],
                          ),
                          AppSpacing.sizedBoxSm,
                        ],
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _SpeechBubbleBorderPainter(),
                        child: Container(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            AppSpacing.sizedBoxSm,
            WalletBannerSlider(),
            AppSpacing.sizedBoxMd,
            AppText(
              'Recharge methode',
              style: TextStyles.heading4(context).copyWith(),
            ),
            AppSpacing.sizedBoxSm,
            ListView.builder(
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              itemCount: _paymentMethods.length,
              itemBuilder: (_, index) {
                final method = _paymentMethods[index];
                return GestureDetector(
                  onTap: () => _onPaymentMethodTap(context, index),
                  child: Container(
                    margin: EdgeInsets.only(bottom: AppSpacing.md),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white24),
                      gradient: LinearGradient(
                        colors: [
                          Colors.purple.withValues(alpha: 3),
                          AppColor.primary.withValues(alpha: 1.2),
                          // Color(0xfff97316),
                          // Color(0xffffb347),
                          // Color(0xffffcc33),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            if (method.iconPath != null)
                              Image.asset(method.iconPath!, height: 22)
                            else
                              Icon(
                                method.icon,
                                size: 22,
                                color: AppColor.bottomNavDarkBg,
                              ),
                            const SizedBox(width: 8),
                            AppText(
                              method.label,
                              style: TextStyles.viewAllBtn(
                                context,
                              ).copyWith(color: AppColor.bottomNavDarkBg),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            AppSpacing.sizedBoxMd,
            GridView.builder(
              physics: NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              itemCount: goldPackages.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 1.9,
                crossAxisSpacing: AppSpacing.sm,
                mainAxisSpacing: AppSpacing.md,
              ),
              itemBuilder: (_, index) {
                final goldPackage = goldPackages[index];
                return GestureDetector(
                  onTap: () => _onPackageSelected(index),
                  child: _gridItem(
                    context,
                    ref,
                    goldPackage,
                    isSelected: index == selectedIndex,
                  ),
                );
              },
            ),
            AppSpacing.sizedBoxLg,
            // AppButton(
            //   isLoading:
            //       ref.watch(goldPurchaseControllerProvider).status ==
            //       GoldPurchaseStatus.loading,
            //   isEnabled: true,
            //   color: Colors.orange,
            //   text: selectedPackage != null
            //       ? 'Purchase ${selectedPackage.golds} Gold'
            //       : 'Purchase Gold',
            //   onPressed: selectedPackage != null
            //       ? () => _purchasePackage(context, ref, selectedPackage)
            //       : null,
            // ),
            SizedBox(height: AppSpacing.bottomPad(context) * 2),
          ],
        ),
      ),
    );
  }

  Future<void> _purchasePackage(
    BuildContext context,
    WidgetRef ref,
    GoldPackage goldPackage,
  ) async {
    final localUserAsync = ref.read(localUserProvider);
    final localUser = localUserAsync.value;
    if (localUser == null) {
      showInfoMessage(context, 'User not found. Please login again.');
      return;
    }
    try {
      final success = await ref
          .read(goldPurchaseControllerProvider.notifier)
          .purchaseGoldPackage(
            userId: localUser.id,
            package: goldPackage,
            paymentMethod: 'razorpay',
          );

      if (success) {
        // Fetch profile from server to get real-time balance, sync wallet with useServerGold
        final profileRepo = ref.read(profileRepositoryProvider);
        final profileResponse = await profileRepo.fetchAndSaveProfile(
          localUser.id,
          localUser.id,
          forceRefresh: true,
          useServerGold: true,
        );
        if (profileResponse.isSuccess) {
          ref.invalidate(localUserProvider);
        }
        await ref
            .read(walletControllerProvider.notifier)
            .loadWallet(localUser.id);
        if (context.mounted) {
          showSuccessMessage(
            context,
            'Successfully purchased ${goldPackage.golds} gold!',
          );
        }
      } else {
        final purchaseState = ref.read(goldPurchaseControllerProvider);
        if (context.mounted) {
          showErrorMessage(
            context,
            purchaseState.errorMessage ?? 'Purchase failed',
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        showErrorMessage(context, 'Purchase failed: ${e.toString()}');
      }
    } finally {
      ref.read(goldPurchaseControllerProvider.notifier).reset();
    }
  }

  Widget _gridItem(
    BuildContext context,
    WidgetRef ref,
    GoldPackage goldPackage, {
    bool isSelected = false,
  }) {
    Color borderColor = Colors.transparent;
    Color popularColor = Colors.orangeAccent;
    Color backgroundColor = Colors.grey.withValues(alpha: .2);

    if (isSelected) {
      popularColor = Color(0xffffcc33);
      borderColor = Color(0xffffcc33).withValues(alpha: 0.8);
      backgroundColor = Color(0xffffcc33).withValues(alpha: .5);
    } else if (goldPackage.isPopular == 1) {
      popularColor = Colors.orangeAccent;
      borderColor = Colors.orangeAccent.withValues(alpha: 0.5);
      backgroundColor = Colors.orangeAccent.withValues(alpha: .2);
    }

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: borderColor),
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          Padding(
            padding: EdgeInsetsGeometry.only(
              left: AppSpacing.xs,
              top: AppSpacing.sm,
              right: AppSpacing.xs,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 0),
                      child: Image.asset(
                        Graphics.diamondIcon,
                        scale: 40,
                        fit: BoxFit.contain,
                      ),
                    ),
                    AppSpacing.sizedBoxXs,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppText(
                            '${goldPackage.golds}',
                            style: TextStyles.body(context).copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          if (goldPackage.bonusGolds > 0)
                            AppText(
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              ' (+ ${goldPackage.bonusGolds}) Bonus',
                              style: TextStyles.viewAllBtn(
                                context,
                              ).copyWith(height: 1.2),
                            ),
                          AppSpacing.sizedBoxXs,
                          AppText(
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            '${goldPackage.currency} ${goldPackage.price}',
                            style: TextStyles.body1(context).copyWith(
                              color: Colors.brown,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (goldPackage.isPopular == 1)
            Positioned(
              top: 6,
              right: -25,
              child: Transform.rotate(
                angle: .8,
                child: Container(
                  padding: EdgeInsetsGeometry.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: popularColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: AppText(
                    'Popular',
                    style: TextStyles.caption(context).copyWith(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SpeechBubbleClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    final topLeftRadius = 16.0;
    final topRightRadius = 16.0;
    final bottomRadius = 0.0;
    final tailWidth = 20.0;
    final tailHeight = 12.0;

    path.moveTo(topLeftRadius, 0);

    path.lineTo(size.width - topRightRadius, 0);

    path.quadraticBezierTo(size.width, 0, size.width, topRightRadius);

    path.lineTo(size.width, size.height - tailHeight - bottomRadius);

    path.quadraticBezierTo(
      size.width,
      size.height - tailHeight,
      size.width - bottomRadius,
      size.height - tailHeight,
    );

    path.lineTo(size.width / 2 + tailWidth / 2, size.height - tailHeight);

    // Curved tail with 5px radius
    path.quadraticBezierTo(
      size.width / 2 + tailWidth / 2,
      size.height - tailHeight + 5,
      size.width / 2 + 5,
      size.height - 5,
    );

    path.quadraticBezierTo(
      size.width / 2,
      size.height,
      size.width / 2 - 5,
      size.height - 5,
    );

    path.quadraticBezierTo(
      size.width / 2 - tailWidth / 2,
      size.height - tailHeight + 5,
      size.width / 2 - tailWidth / 2,
      size.height - tailHeight,
    );

    path.lineTo(bottomRadius, size.height - tailHeight);

    path.quadraticBezierTo(
      0,
      size.height - tailHeight,
      0,
      size.height - tailHeight - bottomRadius,
    );

    path.lineTo(0, topLeftRadius);

    path.quadraticBezierTo(0, 0, topLeftRadius, 0);

    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

class _SpeechBubbleBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white24
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    final topLeftRadius = 16.0;
    final topRightRadius = 16.0;
    final bottomRadius = 0.0;
    final tailWidth = 20.0;
    final tailHeight = 12.0;

    // Full border path matching the clipper with proper radius
    path.moveTo(topLeftRadius, 0);
    path.lineTo(size.width - topRightRadius, 0);

    // Top-right rounded corner
    path.quadraticBezierTo(size.width, 0, size.width, topRightRadius);

    // Right edge
    path.lineTo(size.width, size.height - tailHeight - bottomRadius);

    // Bottom-right corner
    path.quadraticBezierTo(
      size.width,
      size.height - tailHeight,
      size.width - bottomRadius,
      size.height - tailHeight,
    );

    // Bottom edge (left side of tail)
    path.lineTo(size.width / 2 + tailWidth / 2, size.height - tailHeight);

    // Curved tail with 5px radius
    path.quadraticBezierTo(
      size.width / 2 + tailWidth / 2,
      size.height - tailHeight + 5,
      size.width / 2 + 5,
      size.height - 5,
    );

    path.quadraticBezierTo(
      size.width / 2,
      size.height,
      size.width / 2 - 5,
      size.height - 5,
    );

    path.quadraticBezierTo(
      size.width / 2 - tailWidth / 2,
      size.height - tailHeight + 5,
      size.width / 2 - tailWidth / 2,
      size.height - tailHeight,
    );

    // Bottom edge (right side of tail)
    path.lineTo(bottomRadius, size.height - tailHeight);

    // Bottom-left corner
    path.quadraticBezierTo(
      0,
      size.height - tailHeight,
      0,
      size.height - tailHeight - bottomRadius,
    );

    // Left edge
    path.lineTo(0, topLeftRadius);

    // Top-left rounded corner
    path.quadraticBezierTo(0, 0, topLeftRadius, 0);

    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

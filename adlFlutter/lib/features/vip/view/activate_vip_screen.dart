import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:grandMastii/features/vip/view/widgets/identifications.dart';
import 'package:grandMastii/features/vip/view/widgets/level_page_view.dart';
import 'package:grandMastii/features/vip/view/widgets/privileges_grid.dart';

import '../../../core/routes/route_name.dart';
import '../../../core/utils/app_messaging.dart';
import '../../../core/utils/app_sizing.dart';
import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/color_const.dart';
import '../../../generated/assets.dart';
import '../../../shared/widgets/app_text.dart';
import '../../profile/providers/local_user_provider.dart';
import '../../auth/data_source/auth_local_data_source.dart';
import '../../settings/models/vip_level.dart';
import '../../settings/providers/wallet_provider.dart';
import '../../settings/providers/wallet_state.dart';
import '../../settings/providers/config_provider.dart';
import '../providers/vip_provider.dart';
import '../providers/vip_purchase_provider.dart';

class ActivateVipScreen extends ConsumerStatefulWidget {
  const ActivateVipScreen({super.key});

  @override
  ConsumerState<ActivateVipScreen> createState() => _ActivateVipScreenState();
}

class _ActivateVipScreenState extends ConsumerState<ActivateVipScreen> {
  final appBarColor = Color(0xfff5db95);
  final Set<String> _prefetchedVipUrls = <String>{};
  String _lastVipPrefetchSignature = '';

  Future<void> _onRefresh() async {
    await ref.read(configControllerProvider.notifier).refreshConfig();
  }

  Future<void> _onSubscribeTap(
    BuildContext context,
    WidgetRef ref,
    int currentLevel,
    VIPLevelsModel? level,
  ) async {
    final user = await ref.read(localUserProvider.future);
    if (user == null) {
      if (context.mounted) {
        showErrorMessage(context, 'User not found. Please login again.');
      }
      return;
    }
    if (level == null) {
      if (context.mounted) {
        showErrorMessage(context, 'VIP level not found.');
      }
      return;
    }
    final amount = level.amount ?? 0;
    if (amount <= 0) {
      if (context.mounted) {
        showErrorMessage(context, 'Invalid VIP level amount.');
      }
      return;
    }

    final walletState = ref.read(walletControllerProvider);
    if (walletState.status == WalletStatus.initial) {
      await ref.read(walletControllerProvider.notifier).loadWallet(user.id);
    }
    final currentWallet = ref.read(walletProvider);
    final currentGold = currentWallet?.gold ?? 0;

    if (currentGold < amount) {
      if (context.mounted) {
        showInfoMessage(
          context,
          'Insufficient gold! You need $amount gold but you have $currentGold. Please purchase gold first.',
        );
        context.push(RoutePath.diamondGoldScreen, extra: 0);
      }
      return;
    }

    final success = await ref
        .read(vipPurchaseControllerProvider.notifier)
        .purchaseVipLevel(
          userId: user.id,
          vipLevelId: level.id!,
          amount: amount,
        );

    if (!context.mounted) return;
    final purchaseState = ref.read(vipPurchaseControllerProvider);
    ref.read(vipPurchaseControllerProvider.notifier).reset();
    if (success) {
      showSuccessMessage(
        context,
        purchaseState.successMessage ?? 'VIP level activated successfully.',
      );
      final authLocal = AuthLocalDataSource();
      await authLocal.saveUser(user.copyWith(vipLevelId: level.id));
      ref.invalidate(localUserProvider);
      ref.read(walletControllerProvider.notifier).loadWallet(user.id);
    } else {
      showErrorMessage(
        context,
        purchaseState.errorMessage ?? 'VIP purchase failed.',
      );
    }
  }

  void _prefetchVipAssets(List<VIPLevelsModel> levels) {
    if (!mounted || levels.isEmpty) return;

    final urls = <String>{};
    for (final level in levels) {
      final levelImage = (level.levelImage ?? '').trim();
      final levelBg = (level.levelBg ?? '').trim();
      if (levelImage.startsWith('http')) {
        urls.add(levelImage);
      }
      if (levelBg.startsWith('http')) {
        urls.add(levelBg);
      }
    }

    if (urls.isEmpty) return;
    final signature = urls.toList()..sort();
    final currentSignature = signature.join('|');
    if (currentSignature == _lastVipPrefetchSignature) return;
    _lastVipPrefetchSignature = currentSignature;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      for (final url in urls) {
        if (_prefetchedVipUrls.contains(url)) continue;
        _prefetchedVipUrls.add(url);
        precacheImage(CachedNetworkImageProvider(url), context);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentLevel = ref.watch(currentVIPLevelProvider);
    final bodyContentData = ref
        .watch(vipProvider)
        .getVIPLevelIdentification(currentLevel);
    final levels = ref.watch(vipProvider).vipLevels();
    _prefetchVipAssets(levels);
    VIPLevelsModel? currentLevelModel;
    for (final l in levels) {
      if (l.id == currentLevel) {
        currentLevelModel = l;
        break;
      }
    }
    currentLevelModel ??= levels.isNotEmpty ? levels.first : null;
    final levelBg = currentLevelModel?.levelBg;

    // Background image coming from backend (levelBg)
    final ImageProvider? bgImage =
        (levelBg != null && levelBg.trim().isNotEmpty)
        ? CachedNetworkImageProvider(levelBg)
        : null;

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: BackButton(color: AppColor.bottomNavDarkBg),
        title: AppText(
          'VIP',
          style: TextStyles.heading1(
            context,
          ).copyWith(color: AppColor.bottomNavDarkBg),
        ),
        actions: [
          IconButton(
            onPressed: () {
              // context.push(RoutePath.vipDescription);
            },
            icon: Icon(
              CupertinoIcons.question_circle,
              color: AppColor.bottomNavDarkBg,
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          children: [
            SizedBox(
              height: MediaQuery.sizeOf(context).height,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xff291400),
                      image: bgImage != null
                          ? DecorationImage(
                              image: bgImage,
                              fit: BoxFit.cover,
                              alignment: Alignment.topCenter,
                            )
                          : null,
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    height: double.infinity,
                    padding: EdgeInsetsGeometry.only(
                      bottom: AppSpacing.bottomPad(context),
                    ),
                    child: Column(
                      children: [
                        const LevelPageView(),
                        AppSpacing.sizedBoxMd,
                        Expanded(
                          child: SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            child: Column(
                              children: [
                                AppText(
                                  'Identification',
                                  style: TextStyles.heading4(context).copyWith(
                                    color: AppColor.bottomNavDarkBg,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                                AppSpacing.sizedBoxMd,
                                GridView.builder(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: AppSpacing.md,
                                  ),
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 2,
                                        childAspectRatio: 1.5,
                                        mainAxisSpacing: 8,
                                        crossAxisSpacing: 8,
                                      ),
                                  itemCount: bodyContentData.length,
                                  itemBuilder: (context, index) {
                                    final c = bodyContentData[index];
                                    return IdentificationsWidget(content: c);
                                  },
                                ),
                                AppSpacing.sizedBoxLg,
                                const PrivilegesGridWidget(),
                                AppSpacing.sizedBoxLg,
                                AppSpacing.sizedBoxLg,
                                AppSpacing.sizedBoxLg,
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Builder(
        builder: (context) {
          final userAsync = ref.watch(localUserProvider);
          final user = userAsync.maybeWhen(data: (u) => u, orElse: () => null);
          final userVipLevelId = user?.vipLevelId ?? 0;
          final hasPurchasedCurrentLevel =
              userVipLevelId > 0 && userVipLevelId == currentLevel;

          final level = ref.watch(vipProvider).getVIPLevelById(currentLevel);
          final purchaseState = ref.watch(vipPurchaseControllerProvider);
          final isPurchasing =
              purchaseState.status == VipPurchaseStatus.loading;
          return GestureDetector(
            onTap: isPurchasing || hasPurchasedCurrentLevel
                ? null
                : () => _onSubscribeTap(context, ref, currentLevel, level),
            child: Container(
              height: ScreenSize.height / 16,
              margin: EdgeInsets.symmetric(horizontal: AppSpacing.md),
              padding: EdgeInsets.all(1),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(80),
                gradient: LinearGradient(
                  begin: AlignmentGeometry.centerLeft,
                  end: AlignmentGeometry.centerRight,
                  colors: [
                    appBarColor.withValues(alpha: .0),
                    appBarColor.withValues(alpha: .2),
                    appBarColor.withValues(alpha: .5),
                    appBarColor.withValues(alpha: .8),
                    appBarColor.withValues(alpha: .5),
                    appBarColor.withValues(alpha: .2),
                    appBarColor.withValues(alpha: .0),
                  ],
                ),
              ),
              width: double.infinity,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 3, vertical: 1.5),
                decoration: BoxDecoration(
                  color: Color(0xff291400),
                  borderRadius: BorderRadius.circular(80),
                ),
                child: Row(
                  children: [
                    AppSpacing.sizedBoxSm,
                    Image.asset(
                      Assets.assets.icons.profile.diamond.path,
                      scale: 10,
                    ),
                    AppSpacing.sizedBoxSm,
                    AppText(
                      level != null && (level.validityType ?? '').isNotEmpty
                          ? '${level.amount} / ${level.validityType}'
                          : '${level!.amount}/${level.validity}',
                      color: AppColor.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 20,
                    ),
                    // Spacer(),
                    // Container(
                    //   width: ScreenSize.width / 2.8,
                    //   padding: EdgeInsets.symmetric(
                    //     horizontal: AppSpacing.md,
                    //     vertical: AppSpacing.sm,
                    //   ),
                    //   alignment: AlignmentGeometry.center,
                    //   decoration: BoxDecoration(
                    //     borderRadius: BorderRadius.circular(50),
                    //     gradient: LinearGradient(
                    //       begin: AlignmentGeometry.topLeft,
                    //       end: AlignmentGeometry.bottomRight,
                    //       colors: [
                    //         Colors.orangeAccent,
                    //         appBarColor,
                    //         Colors.orangeAccent,
                    //       ],
                    //     ),
                    //   ),
                    //   child: isPurchasing
                    //       ? SizedBox(
                    //           width: 20,
                    //           height: 20,
                    //           child: CircularProgressIndicator(
                    //             strokeWidth: 2,
                    //             color: Color(0xff4a1906),
                    //           ),
                    //         )
                    //       : hasPurchasedCurrentLevel
                    //       ? AppText(
                    //           'Activated',
                    //           color: Color(0xff4a1906),
                    //           fontWeight: FontWeight.bold,
                    //           fontSize: AspectSize.scale(context, 18),
                    //         )
                    //       : AppText(
                    //           'Subscribe',
                    //           color: Color(0xff4a1906),
                    //           fontWeight: FontWeight.bold,
                    //           fontSize: AspectSize.scale(context, 18),
                    //         ),
                    // ),
                  
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

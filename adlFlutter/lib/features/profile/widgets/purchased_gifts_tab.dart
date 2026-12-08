import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/back_ground_theme.dart';
import '../../../core/utils/app_sizing.dart';
import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/color_const.dart';
import '../../../shared/widgets/app_text.dart';
import '../../../shared/widgets/cached_image.dart';
import '../../../generated/assets.dart';
import '../../store/providers/gift_transaction_provider.dart';
import '../../store/providers/store_provider.dart';
import '../../store/models/gift_transaction.dart';
import '../../settings/models/gift.dart';
import '../../settings/providers/config_provider.dart';
import '../../settings/providers/wallet_provider.dart';
import '../providers/followers_following_provider.dart';
import 'view_purchased_gift_sheet.dart';

class PurchasedGiftsTab extends ConsumerStatefulWidget {
  final int userId;
  final Function(int giftId)? onGiftTap;

  const PurchasedGiftsTab({super.key, required this.userId, this.onGiftTap});

  @override
  ConsumerState<PurchasedGiftsTab> createState() => _PurchasedGiftsTabState();
}

class _PurchasedGiftsTabState extends ConsumerState<PurchasedGiftsTab> {
  int _selectedCategoryIndex = 0;
  bool _hasTriedInitialLoad = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _ensureDataLoaded());
  }

  /// Fetch config + store when Mine opens with empty data (categories may not be in DB yet)
  Future<void> _ensureDataLoaded() async {
    if (_hasTriedInitialLoad) return;
    _hasTriedInitialLoad = true;
    final value = await ref.read(
      purchasedGiftsByCategoryProvider(widget.userId).future,
    );
    if (!mounted) return;
    final hasItems = value.any((group) => group.items.isNotEmpty);
    if (value.isEmpty || !hasItems) await _onRefresh();
  }

  Future<void> _onRefresh() async {
    // Config API + profile API (syncs gift transactions + wallet) + store + gift providers
    await ref.read(configControllerProvider.notifier).refreshConfig();
    await ref
        .read(profileRepositoryProvider)
        .fetchAndSaveProfile(widget.userId, widget.userId, forceRefresh: true);
    await ref.read(storeControllerProvider.notifier).refreshData();
    final walletNotifier = ref.read(walletControllerProvider.notifier);
    await walletNotifier.loadWallet(widget.userId);
    ref.invalidate(giftTransactionsProvider(widget.userId));
    ref.invalidate(purchasedGiftsByCategoryProvider(widget.userId));
    await ref.read(giftTransactionsProvider(widget.userId).future);
  }

  @override
  Widget build(BuildContext context) {
    final groupedAsync = ref.watch(
      purchasedGiftsByCategoryProvider(widget.userId),
    );

    return groupedAsync.when(
      loading: () => AppImageBackground(
        child: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, stackTrace) =>
          AppImageBackground(child: _ErrorState(message: error.toString())),
      data: (groupedList) {
        if (groupedList.isEmpty) {
          return AppImageBackground(child: _EmptyState());
        }

        // Ensure selected index is valid
        final safeIndex = _selectedCategoryIndex.clamp(
          0,
          groupedList.length - 1,
        );
        if (safeIndex != _selectedCategoryIndex) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) setState(() => _selectedCategoryIndex = safeIndex);
          });
        }
        final selectedGroup = groupedList[safeIndex];

        return AppImageBackground(
          child: RefreshIndicator(
            onRefresh: _onRefresh,
            color: AppColor.primary,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height,
                ),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Left: Vertical category list
                        Container(
                          width: ScreenSize.width * 0.28,
                          margin: EdgeInsets.only(
                            left: ScreenSize.width * 0.03,
                          ),
                          decoration: BoxDecoration(
                            color: AppColor.bottomNavDarkBg.withValues(
                              alpha: 0.06,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.black.withValues(alpha: 0.15),
                            ),
                          ),
                          child: ListView.builder(
                            shrinkWrap: true,
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.sm,
                              horizontal: AppSpacing.xs,
                            ),
                            itemCount: groupedList.length,
                            itemBuilder: (context, index) {
                              final group = groupedList[index];
                              final isSelected = index == safeIndex;
                              return GestureDetector(
                                onTap: () {
                                  setState(
                                    () => _selectedCategoryIndex = index,
                                  );
                                },
                                child: Container(
                                  // width: ScreenSize.width / 7,
                                  // margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                                  padding: EdgeInsetsGeometry.only(
                                    bottom: 5,
                                    top: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: isSelected
                                        ? const LinearGradient(
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                            colors: [
                                              Color(0xFFFFC857),
                                              Color(0xFFFFA000),
                                              Color(0xFFE65100),
                                            ],
                                          )
                                        : null,
                                    color: isSelected
                                        ? null
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: ScreenSize.width / 7,
                                        height: ScreenSize.width / 7,
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: AppColor.white,
                                          ),
                                          borderRadius:
                                              BorderRadiusGeometry.circular(10),
                                          color: isSelected
                                              ? AppColor.primary.withValues(
                                                  alpha: 0.4,
                                                )
                                              : AppColor.primary.withValues(
                                                  alpha: 0.1,
                                                ),
                                        ),
                                        child: ClipOval(
                                          child: CachedImage(
                                            imageUrl: group.category.icon,
                                            fit: BoxFit.cover,
                                            placeholder: Container(
                                              color: AppColor.primary
                                                  .withValues(alpha: 0.3),
                                              child: const Icon(
                                                Icons.category,
                                                color: Colors.black,
                                                size: 20,
                                              ),
                                            ),
                                            errorWidget: Container(
                                              color: AppColor.white.withValues(
                                                alpha: 0.3,
                                              ),
                                              child: const Icon(
                                                Icons.category,
                                                color: Colors.white,
                                                size: 20,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.xs),
                                      AppText(
                                        group.category.name,
                                        style: TextStyles.caption(context)
                                            .copyWith(
                                              color: AppColor.white,
                                              fontSize: 10,
                                              fontWeight: isSelected
                                                  ? FontWeight.w700
                                                  : FontWeight.w500,
                                            ),
                                        textAlign: TextAlign.center,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      AppText(
                                        '${group.items.length}',
                                        style: TextStyles.caption(context)
                                            .copyWith(
                                              color: AppColor.gold.withValues(
                                                alpha: 0.9,
                                              ),
                                              fontSize: 8,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        // Right: Horizontal list of items for selected category
                        Expanded(
                          child: Container(
                            margin: EdgeInsets.only(
                              left: AppSpacing.sm,
                              right: ScreenSize.width * 0.04,
                            ),
                            child: selectedGroup.items.isEmpty
                                ? Center(
                                    child: AppText(
                                      'No purchased items in ${selectedGroup.category.name}',
                                      style: TextStyles.caption(context)
                                          .copyWith(
                                            color: Colors.white,
                                            fontSize: 12,
                                          ),
                                      textAlign: TextAlign.center,
                                    ),
                                  )
                                : GridView.builder(
                                    shrinkWrap: true,
                                    physics: const ClampingScrollPhysics(),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: AppSpacing.sm,
                                    ),
                                    gridDelegate:
                                        const SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: 2,
                                          crossAxisSpacing: AppSpacing.sm,
                                          mainAxisSpacing: AppSpacing.sm,
                                          childAspectRatio: 0.75,
                                        ),
                                    itemCount: selectedGroup.items.length,
                                    itemBuilder: (context, index) {
                                      final item = selectedGroup.items[index];
                                      return _PurchasedGiftTile(
                                        transaction: item.transaction,
                                        gift: item.gift,
                                        onGiftTap: widget.onGiftTap,
                                      );
                                    },
                                  ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: AppSpacing.bottomPad(context)),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PurchasedGiftTile extends StatelessWidget {
  final GiftTransaction transaction;
  final Gift gift;
  final Function(int giftId)? onGiftTap;

  const _PurchasedGiftTile({
    required this.transaction,
    required this.gift,
    this.onGiftTap,
  });

  bool get _isExpired =>
      transaction.isAvailable == 0 || transaction.validity == 0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (onGiftTap != null) {
          onGiftTap!(gift.id);
          return;
        }
        showModalBottomSheet(
          backgroundColor: Colors.transparent,
          context: context,
          isScrollControlled: true,
          constraints: BoxConstraints(maxHeight: ScreenSize.height / 1.7),
          builder: (_) =>
              ViewPurchasedGiftSheet(gift: gift, transaction: transaction),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColor.primary.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColor.primary.withValues(alpha: 0.25)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(9),
                      ),
                      child: CachedImage(
                        imageUrl: gift.thumbnailImage,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  if (_isExpired)
                    Positioned(
                      top: 6,
                      left: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: AppText(
                          'Expired',
                          style: TextStyles.caption(context).copyWith(
                            color: Colors.black,

                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.4),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.play_arrow,
                        color: Colors.black,
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    gift.name,
                    style: TextStyles.body1(
                      context,
                    ).copyWith(fontWeight: FontWeight.w600, fontSize: 10),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    color: Colors.black,
                  ),
                  const SizedBox(height: 2),
                  AppText(
                    _isExpired ? 'cannot be renewed' : 'Purchased',
                    style: TextStyles.caption(context).copyWith(
                      color: _isExpired ? Colors.black54 : Colors.green,
                      fontSize: 9,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColor.bottomNavDarkBg.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.lg,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Image.asset(Assets.iconsEmptyBox, scale: 6),
            const SizedBox(height: AppSpacing.md),
            AppText('No Purchased Gifts', style: TextStyles.heading4(context)),
            const SizedBox(height: AppSpacing.xs),
            AppText(
              'Your purchased gifts will appear here',
              style: TextStyles.body(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;

  const _ErrorState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: AppText(
          'Error loading gifts: $message',
          style: TextStyles.body(context).copyWith(color: Colors.red),
        ),
      ),
    );
  }
}

import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/store/widgets/view_store_product_sheet.dart';
import 'package:grandMastii/shared/widgets/app_bar_back_button.dart';
import 'package:grandMastii/shared/widgets/no_data_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/assets_const.dart';
import '../../../core/utils/color_const.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/back_ground_theme.dart';
import '../../../shared/widgets/app_text.dart';
import '../../../shared/widgets/cached_image.dart';
import '../../profile/widgets/app_bar_icon_wudget.dart';
import '../../settings/providers/wallet_provider.dart';
import '../../settings/providers/config_provider.dart';
import '../providers/store_provider.dart';
import '../models/store_state.dart';
import '../data_source/store_local_data_source.dart';
import '../../../features/settings/models/gift_category.dart';
import '../../../features/settings/models/gift.dart';

class StoreScreen extends ConsumerStatefulWidget {
  const StoreScreen({super.key});

  @override
  ConsumerState<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends ConsumerState<StoreScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;

  Future<void> _onRefresh() async {
    // Config API + all store data + wallet
    await ref.read(configControllerProvider.notifier).refreshConfig();
    await ref.read(storeControllerProvider.notifier).refreshData();
    final user = ref.read(localUserProvider).value;
    if (user != null) {
      await ref.read(walletControllerProvider.notifier).loadWallet(user.id);
    }
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 0, vsync: this);
    // Fetch config + store data when screen opens (in case local DB is empty)
    WidgetsBinding.instance.addPostFrameCallback((_) => _ensureDataLoaded());
  }

  /// Fetch config from API and load store from DB when categories are empty
  Future<void> _ensureDataLoaded() async {
    // Small delay so StoreController's initial loadFromDB can complete first
    await Future.delayed(const Duration(milliseconds: 100));
    if (!mounted) return;
    final storeState = ref.read(storeControllerProvider);
    if (storeState.categories.isEmpty) {
      await _onRefresh();
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final storeState = ref.watch(storeControllerProvider);
    final categories = ref.watch(storeCategoriesProvider);

    // Update tab controller when categories change
    if (categories.length != _tabController.length) {
      _tabController.dispose();
      _tabController = TabController(length: categories.length, vsync: this);
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        leading: AppBarBackButton(),
        title: AppText(
          'Shop',
          style: TextStyles.heading2(
            context,
          ).copyWith(color: Theme.of(context).colorScheme.onSurface),
          color: AppColor.primary,
        ),
        actions: [
          GestureDetector(
            onTap: () {
              context.push(
                RoutePath.giftScreen,
                extra: ref.read(localUserProvider).value!.id,
              );
            },
            child: Container(
              margin: EdgeInsets.only(right: 10),
              height: ScreenSize.height * .035,
              width: ScreenSize.width * 0.2,
              decoration: BoxDecoration(
                color: AppColor.primary.withValues(alpha: 0.4),
                border: Border.all(color: AppColor.primary),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Icon(
                    Icons.shopping_bag,
                    size: 20,
                    color: AppColor.bottomNavDarkBg,
                  ),
                  AppText("Mine", color: AppColor.bottomNavDarkBg),
                ],
              ),
            ),
          ),
        ],
        backgroundColor: Colors.transparent,
        bottom: categories.isNotEmpty
            ? PreferredSize(
                preferredSize: Size.fromHeight(kToolbarHeight * 3),
                child: Column(
                  children: [
                    Container(
                      width: ScreenSize.width,
                      height: 4,
                      color: AppColor.primary.withValues(alpha: .15),
                    ),
                    Consumer(
                      builder: (context, ref, _) {
                        final wallet = ref.watch(walletProvider);
                        final diamondValue = wallet?.diamonds ?? 0;
                        return Container(
                          padding: EdgeInsetsGeometry.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.sm,
                          ),
                          child: Row(
                            children: [
                              AppText(
                                'Balance:  ',
                                style: TextStyles.body1(
                                  context,
                                ).copyWith(color: Colors.white),
                              ),
                              Container(
                                padding: EdgeInsetsGeometry.symmetric(
                                  vertical: AppSpacing.xs,
                                  horizontal: AppSpacing.xs,
                                ),
                                decoration: BoxDecoration(
                                  border: Border.all(color: AppColor.primary),

                                  color: AppColor.primary.withValues(alpha: .2),
                                  borderRadius: BorderRadiusGeometry.circular(
                                    40,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    appBarIcon(
                                      context,
                                      Graphics.diamondIcon,
                                      35,
                                      value: diamondValue,
                                      shouldShowAdd: false,
                                    ),
                                    AppSpacing.sizedBoxSm,
                                    appBarIcon(
                                      context,
                                      Graphics.goldCoinIcon,
                                      20,
                                      value: 0,
                                      shouldShowAdd: false,
                                    ),
                                    AppSpacing.sizedBoxSm,
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    Container(
                      width: ScreenSize.width,
                      height: 4,
                      color: AppColor.white.withValues(alpha: .15),
                    ),
                    AppSpacing.sizedBoxSm,
                    TabBar(
                      controller: _tabController,
                      dividerColor: Colors.transparent,
                      isScrollable: true,
                      indicatorColor: AppColor.gold,
                      labelColor: AppColor.white,
                      tabAlignment: TabAlignment.start,
                      unselectedLabelColor: AppColors.textSecondary,
                      tabs: categories.map((category) {
                        return _CategoryTab(category: category);
                      }).toList(),
                    ),
                  ],
                ),
              )
            : null,
      ),
      body: AppImageBackground(
        child: Container(
          margin: EdgeInsetsGeometry.only(
            top: categories.isNotEmpty
                ? kToolbarHeight * 0.0
                : kToolbarHeight * 0.7,
          ),
          child: RefreshIndicator(
            onRefresh: _onRefresh,
            notificationPredicate: (notification) => notification.depth >= 1,
            child: storeState.status == StoreStatus.loading
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 120),
                      Center(child: CircularProgressIndicator()),
                    ],
                  )
                : storeState.status == StoreStatus.error
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(height: 120),
                      _ErrorState(
                        message:
                            storeState.errorMessage ??
                            'Failed to load store data',
                        onRetry: () async {
                          await _onRefresh();
                        },
                      ),
                    ],
                  )
                : categories.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 120),
                      Center(child: AppText('No categories available')),
                    ],
                  )
                : TabBarView(
                    controller: _tabController,
                    children: categories.map((category) {
                      return _CategoryContent(category: category);
                    }).toList(),
                  ),
          ),
        ),
      ),
    );
  }
}

class _CategoryTab extends StatelessWidget {
  final GiftCategory category;

  const _CategoryTab({required this.category});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: ScreenSize.width / 7,
      padding: EdgeInsetsGeometry.only(bottom: 5, top: 3),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: ScreenSize.width / 7,
            height: ScreenSize.width / 7,
            decoration: BoxDecoration(
              border: Border.all(color: AppColor.white),
              // shape: BoxShape.circle
              borderRadius: BorderRadiusGeometry.circular(10),
              color: AppColor.gold.withValues(alpha: .2),
            ),
            child: ClipOval(
              child: CachedImage(
                imageUrl: category.icon,
                fit: BoxFit.cover,
                placeholder: const CircularProgressIndicator(),
                errorWidget: const Icon(Icons.category),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppText(
            category.name,
            style: TextStyles.caption(context).copyWith(fontSize: 10),
            textAlign: TextAlign.center,
            color: AppColor.primary,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _CategoryContent extends ConsumerStatefulWidget {
  final GiftCategory category;

  const _CategoryContent({required this.category});

  @override
  ConsumerState<_CategoryContent> createState() => _CategoryContentState();
}

class _CategoryContentState extends ConsumerState<_CategoryContent>
    with TickerProviderStateMixin {
  TabController? _subTabController;

  @override
  void initState() {
    super.initState();
  }

  @override
  void didUpdateWidget(_CategoryContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.category.id != widget.category.id) {
      // Reset tab controller when category changes
      _subTabController?.dispose();
      _subTabController = null;
    }
  }

  @override
  void dispose() {
    _subTabController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<dynamic>>(
      future: ref
          .read(storeControllerProvider.notifier)
          .getSubcategoriesForCategory(widget.category.id),
      builder: (context, subcategoriesSnapshot) {
        if (subcategoriesSnapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (subcategoriesSnapshot.hasError) {
          return _ErrorState(
            message: subcategoriesSnapshot.error.toString(),
            onRetry: () => setState(() {}),
          );
        }

        final subcategories = subcategoriesSnapshot.data ?? [];

        // If no subcategories, show all gifts directly
        if (subcategories.isEmpty) {
          return _GiftsGridForCategory(widget.category.id, null);
        }

        // Initialize tab controller for subcategories
        if (_subTabController == null ||
            _subTabController!.length != subcategories.length) {
          _subTabController?.dispose();
          _subTabController = TabController(
            length: subcategories.length,
            vsync: this,
          );
        }

        return Column(
          children: [
            // Subcategories TabBar
            Container(
              color: Colors.transparent,
              child: TabBar(
                controller: _subTabController,
                isScrollable: true,
                indicatorColor: AppColor.gold,
                labelColor: AppColor.bottomNavDarkBg,
                dividerColor: Colors.transparent,
                labelStyle: TextStyles.body1(
                  context,
                ).copyWith(fontWeight: FontWeight.bold, color: Colors.black),
                tabAlignment: TabAlignment.start,
                unselectedLabelColor: AppColors.textSecondary,
                indicatorWeight: 1,
                unselectedLabelStyle: TextStyles.viewAllBtn(context),
                tabs: subcategories.map((subcategory) {
                  return _SubcategoryTab(
                    name: subcategory.name,
                    icon: subcategory.icon,
                  );
                }).toList(),
              ),
            ),

            // Content
            Expanded(
              child: TabBarView(
                controller: _subTabController,
                children: subcategories.map((subcategory) {
                  return _GiftsGridForCategory(
                    widget.category.id,
                    subcategory.id,
                  );
                }).toList(),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SubcategoryTab extends StatelessWidget {
  final String name;
  final String icon;

  const _SubcategoryTab({required this.name, required this.icon});

  @override
  Widget build(BuildContext context) {
    return AppText(
      padding: EdgeInsetsGeometry.only(
        top: AppSpacing.lg,
        bottom: AppSpacing.sm,
      ),
      color: AppColor.gold,
      name,
      // style: TextStyles.caption(context).copyWith(fontSize: 12),
    );
  }
}

class _GiftsGridForCategory extends StatelessWidget {
  final int categoryId;
  final int? subcategoryId;

  const _GiftsGridForCategory(this.categoryId, this.subcategoryId);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.transparent,
      child: FutureBuilder<List<Gift>>(
        future: subcategoryId != null
            ? StoreLocalDataSource().getGiftsForSubcategory(subcategoryId!)
            : StoreLocalDataSource().getGiftsForCategory(categoryId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return _ErrorState(
              message: snapshot.error.toString(),
              onRetry: () => (context as Element).markNeedsBuild(),
            );
          }

          final gifts = snapshot.data ?? [];

          if (gifts.isEmpty) {
            return const Center(
              child: NoDataWidget(
                message: "Ops!",
                content:
                    "Their is no gifts available for the selected category at a moment",
              ),
            );
          }

          final crossAxisCount = _getCrossAxisCountForCategory(categoryId);
          
          return Container(
            color: Colors.transparent,
            child: GridView.builder(
              padding: EdgeInsets.only(
                left: AppSpacing.md,
                right: AppSpacing.md,
                top: AppSpacing.md,
                bottom: AppSpacing.bottomPad(context),
              ),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: AppSpacing.sm,
                mainAxisSpacing: AppSpacing.sm,
                childAspectRatio: crossAxisCount == 2 ? 0.5 : 0.8,
              ),
              itemCount: gifts.length,
              itemBuilder: (context, index) {
                print("gifts[index]: ${gifts[index].thumbnailImage}");
                return _GiftTile(gift: gifts[index]);
              },
            ),
          );
        },
      ),
    );
  }

  int _getCrossAxisCountForCategory(int categoryId) {
    if (categoryId == 8) {
      return 2;
    }
    return 3;
  }
}

class _GiftTile extends StatelessWidget {
  final Gift gift;

  const _GiftTile({required this.gift});

  @override
  Widget build(BuildContext context) {
    final isRoomTheme = gift.categoryId == 8;
    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          backgroundColor: Colors.white,
          context: context,
          constraints: BoxConstraints(maxHeight: ScreenSize.height / 2.1),
          builder: (_) => ViewStoreProductSheet(gift: gift),
        );
      },
      child: Container(
        padding: EdgeInsetsGeometry.only(top: 3, left: 3, right: 3, bottom: 3),
        decoration: BoxDecoration(
          // color: AppColor.gold.withValues(alpha: 0.7),
          gradient: AppColor.goldGradient,
          border: Border.all(color: Colors.grey.shade500),
          borderRadius: BorderRadiusGeometry.circular(5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (isRoomTheme)
              Expanded(
                flex: 8,
                child: CachedImage(
                  borderRadius: BorderRadius.circular(5),
                  width: ScreenSize.width,
                  imageUrl: gift.thumbnailImage,
                  fit: BoxFit.fill,
                ),
              )
            else
              Expanded(
                flex: 3,
                child: CachedImage(
                  imageUrl: gift.thumbnailImage,
                  fit: BoxFit.cover,
                ),
              ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xs),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AppText(
                      gift.name,
                      style: TextStyles.viewAllBtn(
                        context,
                      ).copyWith(fontWeight: FontWeight.w500),
                      textAlign: TextAlign.center,
                      color: AppColor.bottomNavDarkBg,
                      maxLines: 1,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          Graphics.diamondIcon,
                          width: AspectSize.scale(context, 20),
                        ),
                        AppSpacing.sizedBoxXs,
                        const SizedBox(width: 2),
                        AppText(
                          '${gift.coinValue}',
                          style: TextStyles.caption(context).copyWith(
                            color: AppColor.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: AppSpacing.md),
          AppText(
            message,
            style: TextStyles.body(context),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.md),
          ElevatedButton(
            onPressed: onRetry,
            child: AppText('Retry', color: AppColor.bottomNavDarkBg),
          ),
        ],
      ),
    );
  }
}

import 'package:grandMastii/features/settings/view/widgets/diamond_tab.dart';
import 'package:grandMastii/features/settings/view/widgets/gold_tab.dart';
import 'package:grandMastii/features/settings/view/widgets/super_bean_tab.dart';
import 'package:grandMastii/shared/widgets/app_bar_back_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/assets_const.dart';
import '../../../core/utils/color_const.dart';
import '../../../shared/widgets/app_text.dart';
import '../../profile/providers/followers_following_provider.dart';
import '../../profile/providers/local_user_provider.dart';
import '../../voice_party/providers/super_beans_provider.dart';
import '../providers/wallet_provider.dart';

class DiamondGoldScreen extends ConsumerStatefulWidget {
  final int initialTabIndex;
  const DiamondGoldScreen({super.key, this.initialTabIndex = 0});

  @override
  ConsumerState<DiamondGoldScreen> createState() => _DiamondGoldScreenState();
}

class _DiamondGoldScreenState extends ConsumerState<DiamondGoldScreen>
    with TickerProviderStateMixin {
  late TabController _filterTabController;
  late AnimationController _coinController;

  @override
  void initState() {
    final initialIndex = widget.initialTabIndex.clamp(0, 2).toInt();
    _filterTabController = TabController(
      length: 3,
      vsync: this,
      initialIndex: initialIndex,
    );
    _filterTabController.addListener(_handleTabChange);
    super.initState();

    // Load wallet data when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshWallet();
    });
    _coinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(); // continuous rotate
  }

  void _handleTabChange() {
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _refreshWallet() async {
    // Wait for user to load (FutureProvider may still be resolving)
    final user = await ref.read(localUserProvider.future);
    if (user == null || !mounted) return;
    final profileRepo = ref.read(profileRepositoryProvider);
    // Fetch profile API (real-time diamonds + golds + superbeans) and sync to wallet
    final profileResponse = await profileRepo.fetchAndSaveProfile(
      user.id,
      user.id,
      forceRefresh: true,
      useServerGold: true,
      waitForInProgress: true,
    );
    if (profileResponse.isSuccess) {
      ref.invalidate(localUserProvider);
    }
    ref.invalidate(superBeansHistoryProvider(user.id));
    ref.invalidate(superBeansProvider(user.id));
    if (!mounted) return;
    await ref.read(walletControllerProvider.notifier).loadWallet(user.id);
  }

  @override
  void dispose() {
    _filterTabController.removeListener(_handleTabChange);
    _filterTabController.dispose();
    _coinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        final tabIndex = _filterTabController.index;
        List<Color> color = tabIndex == 1
            ? [
                AppColor.primary.withValues(alpha: .08),
                Color(0xffffb347),
                Color(0xffffcc33),
              ]
            : [
                AppColor.primary.withValues(alpha: .08),
                AppColor.primary.withValues(alpha: 0),
                AppColor.primary.withValues(alpha: 0),
                AppColor.primary.withValues(alpha: 0),
              ];

        final appbarColor = tabIndex == 1
            ? [Color(0xffffb347), Color(0xffffcc33)]
            : [
                Colors.purple.withValues(alpha: 1),
                AppColor.primary.withValues(alpha: .8),
              ];
        return Scaffold(
          body: Column(
            children: [
              Container(
                padding: EdgeInsetsGeometry.only(
                  top: AppSpacing.topPad(context),
                  bottom: AppSpacing.lg,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: AlignmentGeometry.bottomCenter,
                    colors: appbarColor,
                    tileMode: TileMode.mirror,
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      top: 5,
                      bottom: 0,
                      right: 0,
                      child: Opacity(
                        opacity: .3,
                        child: tabIndex == 0
                            ? AnimatedBuilder(
                                animation: _coinController,
                                builder: (context, child) {
                                  return Transform(
                                    alignment: Alignment.center,
                                    transform: Matrix4.identity()
                                      ..setEntry(3, 2, 0.001)
                                      ..rotateY(_coinController.value * 6.283),
                                    child: child,
                                  );
                                },
                                child: Image.asset(
                                  Graphics.diamondIcon,
                                  height: 120,
                                  width: 120,
                                ),
                              )
                            : tabIndex == 1
                            ? Image.asset(
                                Graphics.goldCoinIcon,
                                height: 120,
                                width: 120,
                              )
                            : Image.asset(
                                'assets/images/voice_party/coffee-beans.png',
                                height: 120,
                                width: 120,
                              ),
                      ),
                    ),
                    Column(
                      children: [
                        Row(
                          children: [
                            AppBarBackButton(
                              btnColor: AppColor.white,
                              btnBgColor: Colors.white.withValues(alpha: .1),
                            ),
                            SizedBox(width: 90),
                            AppText(
                              "Wallet",
                              style: TextStyles.heading3(context).copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),

                        TabBar(
                          controller: _filterTabController,
                          indicator: UnderlineTabIndicator(
                            borderSide: const BorderSide(
                              color: Colors.white,
                              width: 2,
                            ),
                            insets: EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                            ),
                          ),
                          indicatorSize: TabBarIndicatorSize.label,
                          indicatorPadding: EdgeInsetsGeometry.zero,
                          labelColor: AppColor.white,
                          dividerHeight: 0,
                          tabAlignment: TabAlignment.center,
                          isScrollable: true,
                          labelPadding: EdgeInsetsGeometry.symmetric(
                            horizontal: 13,
                          ),
                          labelStyle: TextStyles.heading3(
                            context,
                          ).copyWith(color: Colors.white),
                          dividerColor: Colors.transparent,

                          unselectedLabelColor: AppColor.white,
                          unselectedLabelStyle: TextStyle(
                            fontWeight: FontWeight.normal,
                            fontSize: TextStyles.heading4(context).fontSize,
                          ),
                          tabs: const [
                            Tab(text: 'Diamonds'),
                            Tab(text: 'Coins'),
                            Tab(text: 'Super Bean'),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: AlignmentGeometry.bottomCenter,
                      colors: color,
                    ),
                  ),
                  child: TabBarView(
                    controller: _filterTabController,
                    children: [
                      RefreshIndicator(
                        onRefresh: _refreshWallet,
                        child: const GoldTabContent(),
                      ),
                      RefreshIndicator(
                        onRefresh: _refreshWallet,
                        child: const DiamondTabContent(),
                      ),
                      RefreshIndicator(
                        onRefresh: _refreshWallet,
                        child: const SuperBeanTabContent(),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

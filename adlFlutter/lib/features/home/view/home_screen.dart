import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/theme/back_ground_theme.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/home/view/home_content.dart';
import 'package:grandMastii/features/home/providers/home_socket_provider.dart';
import 'package:grandMastii/features/home/providers/home_posts_provider.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/settings/providers/wallet_provider.dart';
import 'package:grandMastii/features/settings/providers/wallet_state.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/loading_interaction_overlay.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../party/providers/live_room_socket_provider.dart';
import '../providers/social_tab_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with TickerProviderStateMixin {
  static const List<String> _tabKeys = ['following', 'for_you', 'new'];
  static const Map<String, HomeFeedTileVariant> _tabVariants = {
    'following': HomeFeedTileVariant.standard,
    'for_you': HomeFeedTileVariant.standard,
    'new': HomeFeedTileVariant.standard,
  };

  late ScrollController _scrollController;
  late AnimationController _fabAnimationController;
  late Animation<double> _fabAnimation;
  late AnimationController _refreshRotationController;
  late TabController _tabController;
  bool _isFabVisible = false;
  int _lastFetchedTabIndex = 0;
  double _lastScrollOffset = 0;
  bool _isScrollingDown = true;
  bool _isVoicePartyLoading = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _fabAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fabAnimation = CurvedAnimation(
      parent: _fabAnimationController,
      curve: Curves.easeInOut,
    );
    _refreshRotationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat();
    _scrollController.addListener(_onScroll);
    _tabController = TabController(length: _tabKeys.length, vsync: this);
    _tabController.addListener(_onTabChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Initialize socket connection for real-time features
      ref
          .read(homeSocketControllerProvider.notifier)
          .initialize(tab: _tabKeys.first, force: true);
      // Initialize and ensure live rooms socket controller is connected
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(liveRoomSocketControllerProvider.notifier).refreshRooms();
      });
      _ensureWalletLoaded();
    });
  }

  Future<void> _ensureWalletLoaded() async {
    final user = await ref.read(localUserProvider.future);
    if (!mounted || user == null) return;
    final walletState = ref.read(walletControllerProvider);
    final notifier = ref.read(walletControllerProvider.notifier);
    if (walletState.wallet == null || walletState.status == WalletStatus.initial) {
      await notifier.bootstrap(user.id);
      if (mounted) ref.invalidate(localUserProvider);
    } else {
      await notifier.refreshFromLocal(user.id);
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _fabAnimationController.dispose();
    _refreshRotationController.dispose();
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final scrollOffset = _scrollController.offset;

    // Detect scroll direction: if scrolling up, show top button, else show refresh
    final isScrollingDown = scrollOffset > _lastScrollOffset;

    // Show button whenever there's any scroll (with small threshold)
    final shouldShow = scrollOffset > 50;

    // Always update scroll position
    _lastScrollOffset = scrollOffset;

    // Update state if direction or visibility changed
    if (isScrollingDown != _isScrollingDown || shouldShow != _isFabVisible) {
      setState(() {
        _isFabVisible = shouldShow;
        _isScrollingDown = isScrollingDown;
      });

      if (shouldShow) {
        _fabAnimationController.forward();
      } else {
        _fabAnimationController.reverse();
      }
    }
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification is ScrollUpdateNotification) {
      final scrollOffset = notification.metrics.pixels;

      // Detect scroll direction: if scrolling up, show top button, else show refresh
      // Use delta to determine direction, not absolute position
      final scrollDelta = scrollOffset - _lastScrollOffset;
      final isScrollingDown = scrollDelta > 0;

      // Show button whenever there's any scroll (with small threshold)
      final shouldShow = scrollOffset > 50;

      // Always update scroll position
      _lastScrollOffset = scrollOffset;

      // Update state if direction or visibility changed
      if (isScrollingDown != _isScrollingDown || shouldShow != _isFabVisible) {
        setState(() {
          _isFabVisible = shouldShow;
          _isScrollingDown = isScrollingDown;
        });

        if (shouldShow) {
          _fabAnimationController.forward();
        } else {
          _fabAnimationController.reverse();
        }
      }
    } else if (notification is ScrollEndNotification) {
      // When scrolling ends, we can optionally reset or maintain state
      // For now, we'll keep the last direction
    }
    return false; // Allow notification to continue propagating
  }

  void _handleRefresh() {
    final tabKey = _tabKeys[_tabController.index];

    ref.read(homeTabPostsProvider(tabKey).notifier).refresh();
  }

  void _scrollToTop() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOut,
      );
    }
  }

  void _onTabChanged() {
    setState(() {
      // Force UI rebuild when tab changes
    });
    if (_tabController.indexIsChanging) return;
    final currentIndex = _tabController.index;
    if (currentIndex == _lastFetchedTabIndex) return;
    _lastFetchedTabIndex = currentIndex;

    // Set the appropriate filter for frontend filtering tabs
    final tabKey = _tabKeys[currentIndex];
    _setFilterForTab(tabKey);

    _fetchCurrentTab();
  }

  String _getFetchTabKey(String displayTabKey) {
    if (displayTabKey == 'online' ||
        displayTabKey == 'following' ||
        displayTabKey == 'new') {
      return 'for_you'; // Use for_you as the base tab for all filtered content
    }
    return displayTabKey; // Use the original tab for non-filtered tabs
  }

  void _setFilterForTab(String tabKey) {
    final filterNotifier = ref.read(homePostsFilterProvider.notifier);

    switch (tabKey) {
      case 'online':
        filterNotifier.setFilter(PostFilterType.online);
        break;
      case 'following':
        filterNotifier.setFilter(PostFilterType.following);
        break;
      case 'new':
        filterNotifier.setFilter(PostFilterType.newest);
        break;
      default:
        // For other tabs, keep current filter or set to newest
        filterNotifier.setFilter(PostFilterType.newest);
        break;
    }
  }

  void _fetchCurrentTab() {
    final displayTabKey = _tabKeys[_tabController.index];
    final fetchTabKey = _getFetchTabKey(displayTabKey);

    ref.read(homeTabPostsProvider(fetchTabKey).notifier).refresh();
  }

  @override
  Widget build(BuildContext context) {
    ScreenSize.init(context);
    final socialTabs = ref.watch(socialTabsProvider);
    final homeState = ref.watch(homeSocketControllerProvider);
    final liveRoomSocketState = ref.watch(
      liveRoomSocketControllerProvider,
    ); // Keep alive
    final isRefreshing = homeState.isFetching;

    // Control rotation animation based on refresh state
    if (isRefreshing && !_refreshRotationController.isAnimating) {
      _refreshRotationController.repeat();
    } else if (!isRefreshing && _refreshRotationController.isAnimating) {
      _refreshRotationController.stop();
      _refreshRotationController.reset();
    }

    assert(
      socialTabs.length == _tabKeys.length,
      'Update _tabKeys to match the number of home tabs.',
    );

    return LoadingInteractionOverlay(
      isBlocking: _isVoicePartyLoading,
      showIndicator: true,
      showGlassBarrier: _isVoicePartyLoading,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          toolbarHeight: 0,
          centerTitle: false,
          backgroundColor: Colors.transparent,
          elevation: 2,
          bottom: PreferredSize(preferredSize: Size.fromHeight(kToolbarHeight/1.3), child: Container(
            padding: EdgeInsets.only(left: 15),
            child: AnimatedBuilder(
              animation: _tabController.animation ?? _tabController,
              builder: (context, child) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: _tabKeys.asMap().entries.map((entry) {
                    final index = entry.key;
                    // final tabKey = entry.value;
                    final currentIndex = _tabController.index;
                    final isSelected = currentIndex == index;
                    final tabLabel = socialTabs[index];
            
                    return GestureDetector(
                      onTap: () {
                        _tabController.animateTo(index);
                      },
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: index < _tabKeys.length - 1 ? 20 : 0,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            AppGradientText(
                              tabLabel,
                              fontSize: AspectSize.scale(context, 20),
                              fontWeight: FontWeight.w800,
                              gradientType: isSelected
                                  ? AppGradientType.gold
                                  : AppGradientType.whiteGray,
                            ),
                            SizedBox(
                              height: 6,
                              child: isSelected
                                  ? Container(
                                      margin: const EdgeInsets.only(top: 4),
                                      height: 2,
                                      width: 30,
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          colors: [
                                            Color(0xFFFFE7A3),
                                            Color(0xFFFFC857),
                                            Color(0xFFFFA000),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(1),
                                      ),
                                    )
                                  : const SizedBox(),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ),
          )
        ),
        floatingActionButton: FadeTransition(
          opacity: _fabAnimation,
          child: ScaleTransition(
            scale: _fabAnimation,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: _isScrollingDown ? _handleRefresh : _scrollToTop,
                  child: Container(
                    padding: EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade800),
                      shape: BoxShape.circle,
                      color: AppColor.bottomNavDarkBg,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: _isScrollingDown
                        ? RotationTransition(
                            turns: Tween<double>(begin: 0, end: 1).animate(
                              CurvedAnimation(
                                parent: _refreshRotationController,
                                curve: Curves.linear,
                              ),
                            ),
                            child: Icon(
                              Icons.refresh,
                              color: AppColor.white,
                              size: AspectSize.scale(context, 30),
                            ),
                          )
                        : Icon(
                            Icons.arrow_upward,
                            color: AppColor.white,
                            size: AspectSize.scale(context, 30),
                          ),
                  ),
                ),
                AppSpacing.sizedBoxMd,
                GestureDetector(
                  onTap: () => context.push(RoutePath.createPost),
                  child: Container(
                    padding: EdgeInsets.all(AppSpacing.sm),
                    margin: EdgeInsets.only(bottom: ScreenSize.height / 7),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade800),
                      shape: BoxShape.circle,
                      color: AppColor.white,
                      gradient: LinearGradient(
                        colors: [
                          AppColor.primary.withValues(alpha: 1),
                          Colors.purpleAccent.withValues(alpha: 1),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.add,
                      color: AppColor.white,
                      size: AspectSize.scale(context, 45),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        body: Stack(
          children: [
            AppImageBackground(
              child: NotificationListener<ScrollNotification>(
                onNotification: _handleScrollNotification,
                child: TabBarView(
                  controller: _tabController,
                  physics: const BouncingScrollPhysics(),
                  children: _tabKeys
                      .map(
                        (tab) => LocalFeedTab(
                          tabKey: tab,
                          variant:
                              _tabVariants[tab] ?? HomeFeedTileVariant.standard,
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget featuredTopics() {
  return Column(
    children: [
      Row(children: [AppText("Featured Topics")]),
    ],
  );
}

class SocialTabsHeader extends SliverPersistentHeaderDelegate {
  SocialTabsHeader({
    required this.child,
    required this.height,
    this.color,
    this.bChild,
    this.topPad,
  });

  final Widget child;
  final Widget? bChild;
  final double height;
  final Color? color;
  final double? topPad;

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return bChild ??
        Container(
          color: color ?? AppColor.bottomNavDarkBg,
          child: SizedBox(height: height, child: child),
        );
  }

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) {
    return true;
  }
}

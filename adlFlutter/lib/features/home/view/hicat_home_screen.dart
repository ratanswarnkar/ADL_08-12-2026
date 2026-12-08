import 'package:grandMastii/core/localization/extensions/translation_extension.dart';
import 'package:grandMastii/core/theme/back_ground_theme.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/features/home/view/event_home_screen.dart';
import 'package:grandMastii/generated/assets.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/api/services/token_service.dart';
import '../../../core/localization/models/translation_keys.dart';
import '../../../core/routes/route_name.dart';
import '../../../core/utils/app_messaging.dart';
import '../../../core/utils/color_const.dart';
import '../../../shared/widgets/no_data_widget.dart';
import '../../party/live/live_screen.dart';
import '../../party/live/zego/zego_live_tab_screen.dart';
import '../../../shared/zego_live/config/zego_live_config.dart';
import '../../party/models/live_room.dart';
import '../../party/providers/live_room_provider.dart';
import '../../party/providers/live_room_socket_provider.dart';
import '../../party/view/explore_tab_screen.dart';
import '../../profile/view/followers_following_screen.dart';
import '../../voice_party/providers/room_socket_provider.dart';
import '../../profile/providers/local_user_provider.dart';
import '../providers/video_chat_provider.dart';
import '../widgets/banner_slider.dart';
import '../widgets/room_section_banner_slider.dart';
import '../mine/mine_home_screen.dart';

class HicatHomeScreen extends ConsumerStatefulWidget {
  const HicatHomeScreen({super.key});

  @override
  ConsumerState<HicatHomeScreen> createState() => _HicatHomeScreenState();
}

class _HicatHomeScreenState extends ConsumerState<HicatHomeScreen> {
  int _currentSection = 1;
  late PageController _pageController;
  late final dynamic _liveKitController;
  int _selectedTab = 1;
  bool _loading = false;
  @override
  void initState() {
    super.initState();

    _pageController = PageController(initialPage: _currentSection);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _liveKitController = ref.read(liveKitControllerProvider);
      ref.read(liveRoomSocketControllerProvider);
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: kToolbarHeight,
        centerTitle: false,
        title: Row(
          children: [
            GestureDetector(
              onTap: () {
                _pageController.animateToPage(
                  0,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: ScreenSize.height * 0.02),
                  AppGradientText(
                    "Mine",
                    fontSize: AspectSize.scale(context, 20),
                    fontWeight: FontWeight.w800,
                    gradientType: _currentSection == 0
                        ? AppGradientType.gold
                        : AppGradientType.whiteGray,
                  ),
                  SizedBox(
                    height: 6,
                    child: _currentSection == 0
                        ? Container(
                            margin: const EdgeInsets.only(top: 4),
                            height: 2,
                            width: 35,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFFFA1D9A),
                                  Color(0xFFFF6D9A),
                                  Color(0xFFFF2D9A),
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
            SizedBox(width: ScreenSize.width * 0.06),
            GestureDetector(
              onTap: () {
                _pageController.animateToPage(
                  1,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: ScreenSize.height * 0.02),
                  AppGradientText(
                    "Party",
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    gradientType: _currentSection == 1
                        ? AppGradientType.gold
                        : AppGradientType.whiteGray,
                  ),
                  SizedBox(
                    height: 6,
                    child: _currentSection == 1
                        ? Container(
                            margin: const EdgeInsets.only(top: 4),
                            height: 2,
                            width: 35,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFFFA1D9A),
                                  Color(0xFFFF6D9A),
                                  Color(0xFFFF2D9A),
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
            SizedBox(width: ScreenSize.width * 0.06),
            // --- LIVE BUTTON ---
            GestureDetector(
              onTap: () {
                _pageController.animateToPage(
                  2,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: ScreenSize.height * 0.02),
                  AppGradientText(
                    "Live",
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    // FIX: Jab section 2 ho tabhi gold dikhe
                    gradientType: _currentSection == 2
                        ? AppGradientType.gold
                        : AppGradientType.whiteGray,
                  ),
                  SizedBox(
                    height: 6,
                    child:
                        _currentSection ==
                            2 // FIX: Yahan 1 ki jagah 2 hoga
                        ? Container(
                            margin: const EdgeInsets.only(top: 4),
                            height: 2,
                            width: 35,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFFFA1D9A),
                                  Color(0xFFFF6D9A),
                                  Color(0xFFFF2D9A),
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
            SizedBox(width: ScreenSize.width * 0.06),
          ],
        ),
        actions: [
          Row(
            children: [
              IconButton(
                onPressed: () {
                  context.push(RoutePath.homeScreen);
                },
                // _handleMyRoom,
                icon: Image.asset(
                  Assets.assets.icons.bottomNavbar.discover.path,
                  scale: 7,
                ),
              ),

              IconButton(
                onPressed: () {
                  context.push(RoutePath.homeSearchScreen);
                },
                icon: Image.asset(Assets.assets.icons.search.path),
              ),
            ],
          ),
        ],
        backgroundColor: Colors.transparent,
      ),
      extendBodyBehindAppBar: true,
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    return Stack(
      children: [
        Container(
          margin: EdgeInsetsGeometry.only(top: kToolbarHeight * 2),
          child: PageView(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentSection = index;
              });
            },
            children: [
              _buildSectionContent(0), // Mine
              _buildSectionContent(1), // Party
              _buildSectionContent(2), // Events
            ],
          ),
        ),
        if (_currentSection == 1)
          Consumer(
            builder: (context, ref, _) {
              final liveRooms = ref.watch(liveRoomsListProvider);
              if (liveRooms.isEmpty) {
                return const SizedBox.shrink();
              }

              final currentUser = ref.watch(localUserProvider).value;
              return Positioned(
                right: 2,
                bottom: MediaQuery.of(context).padding.bottom + 30,
                child: _HomeFollowersPartyButton(
                  avatarUrl: currentUser?.avatarUrl ?? '',
                  onTap: () async {
                    final tokenUserId = int.tryParse(
                      await TokenService().getUserId() ?? '',
                    );
                    final userId = tokenUserId ?? currentUser?.id;
                    if (userId == null || !context.mounted) return;
                    context.push(
                      RoutePath.followersFollowingScreen,
                      extra: {
                        'userId': userId,
                        'displayMode': 'followers',
                      },
                    );
                  },
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildSectionContent(int sectionIndex) {
    if (sectionIndex == 0) {
      return const MinePage();
    }

    if (sectionIndex == 1) {
      return _buildPartyContent();
    }

    if (sectionIndex == 2) {
      return ZegoLiveConfig.enableZegoLiveTab
          ? const ZegoLiveTabScreen()
          : const LiveScreen();
    }

    return _buildPartyContent();
  }

  Widget _buildPartyContent() {
    return DefaultTabController(
      length: 2,
      child: NestedScrollView(
        physics: NeverScrollableScrollPhysics(),
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverToBoxAdapter(child: BannerSlider()),
          SliverToBoxAdapter(child: AppSpacing.sizedBoxMd),

          SliverToBoxAdapter(
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 10),
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF2d0226),
                    Color(0xFF590530),
                    Color(0xFF8b1657),
                  ],
                ),
                border: Border.all(color: Color(0xff1d001c)),
                // color: Colors.red,
              ),

              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // const SizedBox(width: AppSpacing.sm),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedTab = 0;
                          });
                          DefaultTabController.of(context).animateTo(0);
                        },
                        child: circleTab(
                          label: 'Popular',
                          image: Assets.assets.images.homeSection.popular.path,
                          selected: _selectedTab == 0,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xl),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedTab = 1;
                          });
                          DefaultTabController.of(context).animateTo(1);
                        },
                        child: circleTab(
                          label: 'New',
                          image: Assets.assets.images.homeSection.new_.path,
                          selected: _selectedTab == 1,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: AppSpacing.xl),

                  /// 🔥 RIGHT SIDE (Video / Audio)
                  // Row(
                  //   children: [
                  //     /// 🎥 VIDEO BUTTON
                  //     GestureDetector(
                  //       onTap: () {
                  //         Navigator.push(
                  //           context,
                  //           MaterialPageRoute(builder: (_) => LiveScreen()),
                  //         );
                  //         // _startCall();LiveScreen4s
                  //       },
                  //       // onTap: () {
                  //       //   ref.read(callTypeProvider.notifier).state = true;
                  //       //
                  //       //   /// 2. get current user id
                  //       //   final currentUserName = ref
                  //       //       .read(localUserProvider)
                  //       //       .value
                  //       //       ?.name;
                  //       //
                  //       //   Navigator.push(
                  //       //     context,
                  //       //     MaterialPageRoute(
                  //       //       builder: (_) => VideoCallScreen(
                  //       //         serverUrl: "widget.serverUrl",
                  //       //         token: "",
                  //       //         roomName: currentUserName.toString(),
                  //       //         participantName: participantName,
                  //       //       ),
                  //       //     ),
                  //       //   );
                  //       // },
                  //       // onTap: () {
                  //       //   /// 1. set call type
                  //       //   ref.read(callTypeProvider.notifier).state = true;
                  //       //
                  //       //   /// 2. get current user id
                  //       //   final currentUserId = ref
                  //       //       .read(localUserProvider)
                  //       //       .value
                  //       //       ?.id;
                  //
                  //       //   /// 3. navigate to user list screen
                  //       //   if (currentUserId != null) {
                  //       //     Navigator.push(
                  //       //       context,
                  //       //       MaterialPageRoute(
                  //       //         builder: (_) => FollowersFollowingScreen(
                  //       //           // displayMode: DisplayMode.friends, // ✅ set displayMode
                  //       //           userId: currentUserId, // ✅ int type
                  //       //         ),
                  //       //       ),
                  //       //     );
                  //       //   }
                  //       // },
                  //       child: circleTab(
                  //         label: 'Video',
                  //         image:
                  //             Assets.assets.images.homeSection.videoChat.path,
                  //         selected: ref.watch(callTypeProvider),
                  //       ),
                  //     ),
                  //
                  //     const SizedBox(width: AppSpacing.xl),
                  //
                  //     /// 📞 AUDIO BUTTON
                  //     GestureDetector(
                  //       onTap: () {
                  //         /// 1. set call type
                  //         ref.read(callTypeProvider.notifier).state = false;
                  //
                  //         /// 2. get current user id
                  //         final currentUserId = ref
                  //             .read(localUserProvider)
                  //             .value
                  //             ?.id;
                  //
                  //         /// 3. navigate
                  //         if (currentUserId != null) {
                  //           Navigator.push(
                  //             context,
                  //             MaterialPageRoute(
                  //               builder: (_) => FollowersFollowingScreen(
                  //                 // displayMode: DisplayMode.friends, // ✅ set displayMode
                  //                 userId: currentUserId, // ✅ int type
                  //               ),
                  //             ),
                  //           );
                  //         }
                  //       },
                  //       child: circleTab(
                  //         label: 'Audio',
                  //         image:
                  //             Assets.assets.images.homeSection.audioChat.path,
                  //         selected: !ref.watch(callTypeProvider),
                  //       ),
                  //     ),
                  //   ],
                  // ),
                ],
              ),
            ),
          ),
          // ),
          SliverPersistentHeader(
            pinned: true,
            delegate: _StickyTabBarDelegate(
              height: 20.0, // Match TabBar's natural height with padding
              child: Container(),
            ),
          ),
          SliverToBoxAdapter(child: RoomSectionBannerSlider()),
        ],

        body: TabBarView(
          physics: const NeverScrollableScrollPhysics(),
          children: [_buildPopularTab(), _buildNewTab()],
        ),
      ),
    );
  }

  void _joinRoom(LiveRoom room) {
    if (!mounted) return;

    // Check if current user is the host of this room
    final currentUserAsync = ref.read(localUserProvider);
    final currentUser = currentUserAsync.value;

    if (currentUser != null && room.hostId == currentUser.id) {
      // User is the host - navigate to manage their room instead of joining
      showInfoMessage(context, 'Managing your room...');
      context.go(
        RoutePath.voicePartyScreen,
        extra: {'roomId': room.id, 'roomCode': room.roomCode},
      );
      return;
    }

    // User is not the host - join the room normally
    showInfoMessage(context, TranslationKeys.homeJoiningRoom.tr(ref));

    // Get the room socket provider and attempt to join
    final roomSocketNotifier = ref.read(roomSocketProvider.notifier);

    roomSocketNotifier
        .joinRoom(
          roomCode: room.roomCode,
          context: context,
          shouldCheckPassword: true,
          isLocked: room.isLocked,
          roomTitle: room.title,
          roomPassword: room.roomPassword,
          hostId: room.hostId,
        )
        .then((success) {
          if (!mounted) return;

          if (success) {
            // Navigate to voice party screen
            context.go(
              RoutePath.voicePartyScreen,
              extra: {'roomId': room.id, 'roomCode': room.roomCode},
            );
          } else {
            final errorMessage = ref.read(roomSocketProvider).errorMessage;
            if (isRoomJoinCancelled(errorMessage)) {
              return;
            }
            // Show error message
            showErrorMessage(
              context,
              joinRoomErrorText(errorMessage),
            );
          }
        })
        .catchError((error) {
          if (!mounted) return;

          showErrorMessage(
            context,
            joinRoomErrorText(joinFailureErrorText(error)),
          );
        });
  }

  Widget _buildPopularTab() {
    return _buildLiveRooms();
  }

  Widget _buildNewTab() {
    return _buildLiveRooms();
  }

  Widget _buildLiveRooms() {
    return Consumer(
      builder: (context, ref, child) {
        final liveRooms = ref.watch(liveRoomsListProvider);
        final isLoading = ref.watch(liveRoomsLoadingProvider);
        final error = ref.watch(liveRoomsErrorProvider);

        /// 🔄 LOADING
        if (isLoading && liveRooms.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        /// ❌ ERROR
        if (error != null && liveRooms.isEmpty) {
          return Center(
            child: Text(error, style: const TextStyle(color: Colors.red)),
          );
        }

        /// 📭 EMPTY
        if (liveRooms.isEmpty) {
          return NoDataWidget(
            hadMargin: false,
            message: TranslationKeys.homeNoLiveRoomsAvailable.tr(ref),
            content: TranslationKeys.homeCheckBackLater.tr(ref),
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            await ref.read(liveRoomsProvider.notifier).refresh();
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              /// 🔥 VIDEO + AUDIO BUTTONS (FULL WIDTH + PROPER SPACING)
              // SliverToBoxAdapter(
              //   child: Padding(
              //     padding: EdgeInsets.symmetric(
              //       horizontal: AppSpacing.md,
              //       vertical: AppSpacing.sm,
              //     ),
              //     child: buildVideoAudioButtons(context),
              //   ),
              // ),

              /// 🔥 ROOMS GRID
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final room = liveRooms[index];

                    return LiveRoomItem(
                      room: room,
                      onTap: () => _joinRoom(room),
                    );
                  }, childCount: liveRooms.length),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: AppSpacing.sm,
                    crossAxisSpacing: AppSpacing.sm,
                    childAspectRatio: .7,
                  ),
                ),
              ),

              /// 🔻 BOTTOM SPACE (important for UI cut issue)
              SliverToBoxAdapter(
                child: SizedBox(height: AppSpacing.bottomPad(context)),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget circleTab({
    required String label,
    required String image,
    required bool selected,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            // gradient: selected
            //     ? AppColor.goldGradient
            //     : AppColor.whiteGrayGradient,
          ),
          child: CircleAvatar(
            radius: ScreenSize.height * 0.033,
            backgroundImage: AssetImage(image),
            backgroundColor: Colors.transparent,
          ),
        ),
        const SizedBox(height: 4),
        AppText(
          label,
          color: selected ? AppColor.gold : Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ],
    );
  }

  Widget tabContainerCountry({required String countryIcon}) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: LinearGradient(
          colors: [
            Colors.orangeAccent,
            Colors.orangeAccent.withValues(alpha: .7),
          ],
        ),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: CachedImage(imageUrl: countryIcon, width: ScreenSize.width / 15),
    );
  }

  Widget gateInt(String imgUrl) {
    return Expanded(
      child: Container(
        // width: 200,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(imgUrl),
            fit: BoxFit.contain,
          ),
        ),
        child: Column(
          children: [
            // AppText(
            //   padding: EdgeInsetsGeometry.only(top: ScreenSize.height * 0.089),
            //   label,
            //   style: TextStyles.caption(
            //     context,
            //   ).copyWith(color: Colors.black, fontWeight: FontWeight.w800),
            // ),
          ],
        ),
      ),
    );
  }
}

class _StickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  _StickyTabBarDelegate({required this.child, required this.height});

  final Widget child;
  final double height;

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
    return Container(height: height, color: Colors.transparent, child: child);
  }

  @override
  bool shouldRebuild(covariant _StickyTabBarDelegate oldDelegate) {
    return oldDelegate.height != height || oldDelegate.child != child;
  }
}

class _HomeFollowersPartyButton extends StatelessWidget {
  const _HomeFollowersPartyButton({
    required this.avatarUrl,
    required this.onTap,
  });

  final String avatarUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xff10d6a0), Color(0xff0abf8c)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.22),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CachedCircleAvatar(
              imageUrl: avatarUrl,
              radius: 12,
              backgroundColor: Colors.white.withValues(alpha: 0.9),
            ),
            const SizedBox(width: 8),
            const AppText(
              'Followers',
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
            const SizedBox(width: 4),
            const AppText('in the party', color: Colors.white, fontSize: 12),
          ],
        ),
      ),
    );
  }
}

class LiveRoomItem extends ConsumerWidget {
  const LiveRoomItem({super.key, this.onTap, required this.room});
  final void Function()? onTap;
  final LiveRoom room;

  Widget _buildStackedUserAvatars(LiveRoom room, BuildContext context) {
    // Get active members count
    final totalCount = room.activeMembers.length;
    if (totalCount == 0) {
      return const SizedBox.shrink();
    }

    // Show person icon + total user count
    final double badgeSize = AspectSize.scale(context, 28);
    final double iconSize = badgeSize * 0.45;
    final double borderWidth = 1.0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: AppColor.postTileBgDarkBlue,
        borderRadius: BorderRadius.circular(badgeSize),
        border: Border.all(color: AppColor.bottomNavDarkBg, width: borderWidth),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.person, size: iconSize, color: AppColor.white),
          const SizedBox(width: 4),
          AppText(
            '$totalCount',
            style: TextStyles.caption(context).copyWith(
              color: AppColor.white,
              fontWeight: FontWeight.bold,
              fontSize: badgeSize * 0.4,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade400, width: 1.5),
          borderRadius: BorderRadiusGeometry.circular(10),
          color: AppColor.white,
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: CachedImage(
                          width: ScreenSize.width,
                          imageUrl:
                              room.roomAvtarImg ?? room.host.avatarUrl ?? '',
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(10),
                            topRight: Radius.circular(10),
                          ),
                        ),
                      ),
                      if (room.activeMembers.isNotEmpty)
                        Positioned(
                          bottom: 8,
                          right: 8,
                          child: _buildStackedUserAvatars(room, context),
                        ),
                    ],
                  ),
                ),

                AppSpacing.sizedBoxXs,
                AppText(
                  textAlign: TextAlign.left,
                  room.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  padding: EdgeInsetsGeometry.symmetric(
                    horizontal: AppSpacing.sm,
                  ),
                  style: TextStyles.viewAllBtn(
                    context,
                  ).copyWith(color: AppColor.bottomNavDarkBg),
                ),
                AppSpacing.sizedBoxXs,
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      AppText(
                        '${TranslationKeys.homeHostPrefix.tr(ref)}${room.roomCode}',
                        style: TextStyles.caption(
                          context,
                        ).copyWith(color: AppColor.bottomNavDarkBg),
                      ),
                      if (room.isLive)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 10,
                              width: 10,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.black),
                                color: Colors.green,
                              ),
                            ),
                            AppSpacing.sizedBoxSm,
                            AppText(
                              TranslationKeys.homeLive.tr(ref),
                              style: TextStyles.viewAllBtn(
                                context,
                              ).copyWith(color: AppColor.bottomNavDarkBg),
                            ),
                            AppSpacing.sizedBoxSm,
                            Equalizer(
                              barCount: 3,
                              barWidth: 2.5,
                              maxBarHeight: 15,
                              minBarHeight: 5,
                              barColor: AppColor.bottomNavDarkBg,
                            ),
                            AppSpacing.sizedBoxXs,
                          ],
                        ),
                    ],
                  ),
                ),
                AppSpacing.sizedBoxSm,
              ],
            ),
            Builder(
              builder: (context) {
                String? value;
                IconData? icon;
                if (room.roomType == 3) {
                  value = TranslationKeys.partyVideo.tr(ref);
                  icon = CupertinoIcons.video_camera;
                } else {
                  value = room.roomTopicId;
                  if (value == 'chat') {
                    value = TranslationKeys.partyChat.tr(ref);
                    icon = Icons.chat;
                  } else if (value == 'friend') {
                    value = TranslationKeys.partyFriend.tr(ref);
                    icon = Icons.people_alt;
                  } else {
                    value = TranslationKeys.partyMusic.tr(ref);
                    icon = Icons.music_note_outlined;
                  }
                }
                return Container(
                  decoration: BoxDecoration(
                    color: AppColor.primary,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(10),
                      bottomRight: Radius.circular(10),
                    ),
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                    vertical: AppSpacing.xs,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        icon,
                        color: AppColor.white,
                        size: AspectSize.scale(context, 14),
                      ),
                      AppSpacing.sizedBoxXs,
                      AppText(
                        value.toUpperCase(),
                        style: TextStyles.caption(context).copyWith(
                          color: AppColor.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

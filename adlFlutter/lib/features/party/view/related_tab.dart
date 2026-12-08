import 'package:grandMastii/core/localization/localization.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/assets_const.dart';
import 'package:grandMastii/generated/assets.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/no_data_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/app_sizing.dart';
import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/color_const.dart';
import '../models/user_rooms_response.dart';
import '../providers/live_room_socket_provider.dart';
import '../providers/user_rooms_provider.dart';
import '../widgets/room_tile_widgets.dart';
import 'create_sheet.dart';

class RelatedTab extends ConsumerStatefulWidget {
  const RelatedTab({super.key});

  @override
  ConsumerState<RelatedTab> createState() => _RelatedTabState();
}

class _RelatedTabState extends ConsumerState<RelatedTab>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late TabController _filterTabController;

  @override
  void initState() {
    _filterTabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addObserver(this);

    // Initialize and ensure socket controller is connected for real-time room updates
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(liveRoomSocketControllerProvider.notifier).refreshRooms();
    });

    super.initState();
  }

  @override
  void dispose() {
    _filterTabController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    final userRoomsNotifier = ref.read(userRoomsProvider.notifier);

    if (state == AppLifecycleState.resumed) {
      // App came to foreground - setup background refresh
      userRoomsNotifier.setupBackgroundRefresh();

      // Refresh data if it's stale (older than 2 minutes)
      final userRoomsState = ref.read(userRoomsProvider);
      final lastUpdated = userRoomsState.lastUpdated;
      final shouldRefresh =
          lastUpdated == null ||
          DateTime.now().difference(lastUpdated).inMinutes > 2;

      if (shouldRefresh &&
          !userRoomsState.isLoading &&
          !userRoomsState.isRefreshing) {
        userRoomsNotifier.refresh();
      }
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      // App went to background - cancel background refresh
      userRoomsNotifier.cancelBackgroundRefresh();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Setup background refresh when dependencies change
    final userRoomsNotifier = ref.read(userRoomsProvider.notifier);
    userRoomsNotifier.setupBackgroundRefresh();

    // Always refresh data when visiting the screen (if data is older than 1 minute)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userRoomsState = ref.read(userRoomsProvider);
      final lastUpdated = userRoomsState.lastUpdated;
      final shouldRefresh =
          lastUpdated == null ||
          DateTime.now().difference(lastUpdated).inMinutes > 1;

      if (shouldRefresh &&
          !userRoomsState.isLoading &&
          !userRoomsState.isRefreshing) {
        userRoomsNotifier.refresh();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return NestedScrollView(
      headerSliverBuilder: (context, innerBoxIsScrolled) => [
        // SliverOverlapAbsorber(
        //   handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
        //   sliver: SliverToBoxAdapter(
        //     child: GestureDetector(
        //       onTap: () {
        //         showModalBottomSheet(
        //           context: context,
        //           builder: (_) {
        //             return CreateOptionSheet();
        //           },
        //         );
        //       },
        //       child: Container(
        //         height: ScreenSize.height / 4.28,
        //         alignment: AlignmentGeometry.center,
        //         padding: EdgeInsets.fromLTRB(
        //           AppSpacing.md,
        //           AppSpacing.lg,
        //           AppSpacing.md,
        //           AppSpacing.md,
        //         ),
        //         child: Container(
        //           height: ScreenSize.height / 8,
        //           width: ScreenSize.width,
        //           decoration: BoxDecoration(
        //             color: AppColor.white,
        //             borderRadius: BorderRadius.circular(15),
        //           ),
        //           padding: EdgeInsets.only(
        //             left: AppSpacing.md,
        //             top: AppSpacing.lg,
        //             bottom: AppSpacing.lg,
        //           ),
        //           child: Row(
        //             children: [
        //               Container(
        //                 padding: EdgeInsets.all(AppSpacing.sm),
        //                 decoration: BoxDecoration(
        //                   borderRadius: BorderRadius.circular(10),
        //                   gradient: LinearGradient(
        //                     colors: [
        //                       AppColor.primary.withValues(alpha: .2),
        //                       AppColor.activeBlue.withValues(alpha: .2),
        //                     ],
        //                   ),
        //                 ),
        //                 child: IconButton(
        //                   onPressed: () {},
        //                   icon: Image(
        //                     image: AssetImage(Assets.bottomNavSHome),
        //                     width: ScreenSize.width / 10,
        //                   ),
        //                 ),
        //               ),
        //               AppSpacing.sizedBoxMd,
        //               Expanded(
        //                 child: AppText(
        //                   TranslationKeys.partyCreateMyRoom.tr(ref),
        //                   style: TextStyles.heading4(context).copyWith(
        //                     color: AppColor.primary,
        //                     fontWeight: FontWeight.normal,
        //                   ),
        //                 ),
        //               ),
        //               Image.asset(Graphics.micIcon),
        //             ],
        //           ),
        //         ),
        //       ),
        //     ),
        //   ),
        // ),
        SliverPersistentHeader(
          pinned: true,
          delegate: _SocialTabsHeader(
            color: Colors.white,
            child: TabBar(
              controller: _filterTabController,
              dividerColor: Colors.transparent,
              unselectedLabelColor: AppColor.bottomNavDarkBg,
              tabs: [
                Tab(text: TranslationKeys.partyTabRecently.tr(ref)),
                Tab(text: TranslationKeys.partyTabFollowing.tr(ref)),
                Tab(text: TranslationKeys.partyTabManaged.tr(ref)),
              ],
            ),
            height: 50,
          ),
        ),
      ],
      body: Container(
        color: AppColor.white,
        child: TabBarView(
          controller: _filterTabController,
          children: [
            contentData('recently'),
            contentData('following'),
            contentData('managed'),
          ],
        ),
      ),
    );
  }

  Widget contentData(String storageKey) {
    final userRoomsState = ref.watch(userRoomsProvider);

    // Show loading indicator
    if (userRoomsState.isLoading && userRoomsState.response == null) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2));
    }

    // Show error state
    if (userRoomsState.error != null && userRoomsState.response == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            AppText(
              'Failed to load rooms',
              style: TextStyles.heading4(context),
            ),
            const SizedBox(height: 8),
            AppText(
              userRoomsState.error!,
              style: TextStyles.body1(context),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            AppButton(
              text: 'Retry',
              onPressed: () {
                ref.read(userRoomsProvider.notifier).refresh();
              },
            ),
          ],
        ),
      );
    }

    // Get rooms based on tab
    List<UserRoom> rooms;
    String? message;
    switch (storageKey) {
      case 'recently':
        rooms = userRoomsState.recentlyRooms;
        message =
            'You have not joined any party room recently! join room and check back later for recent activities.';
        break;
      case 'following':
        rooms = userRoomsState.followingRooms;
        message =
            'You have not followed any party room yet! follow room and check back later.';
        break;
      case 'managed':
        final managedRoom = userRoomsState.managedRoom;
        rooms = managedRoom != null ? [managedRoom] : [];
        message =
            'You have not created any party room yet! create room and manage it here.';
        break;
      default:
        rooms = [];
    }

    // Show empty state
    if (rooms.isEmpty) {
      return NoDataWidget(message: 'No room found', content: message!);
    }

    return Builder(
      builder: (context) {
        return ListView.builder(
          primary: false,
          padding: EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.bottomPad(context),
          ),
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          itemCount: rooms.length,
          itemBuilder: (context, index) {
            final room = rooms[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: buildRoomListing(
                context,
                room.hostAvatar,
                room.title,
                storageKey,
                hasShield: room.isLive,
                room: room,
              ),
            );
          },
        );
      },
    );
  }
}

class _SocialTabsHeader extends SliverPersistentHeaderDelegate {
  final double height;
  final Color color;
  final Widget child;

  _SocialTabsHeader({
    required this.height,
    required this.color,
    required this.child,
  });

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
    return Container(height: height, color: color, child: child);
  }

  @override
  bool shouldRebuild(covariant _SocialTabsHeader oldDelegate) {
    return oldDelegate.height != height ||
        oldDelegate.color != color ||
        oldDelegate.child != child;
  }
}


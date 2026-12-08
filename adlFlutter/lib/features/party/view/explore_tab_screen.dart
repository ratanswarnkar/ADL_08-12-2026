import 'dart:math';
import 'package:grandMastii/core/localization/localization.dart';
import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/core/utils/assets_const.dart';
import 'package:grandMastii/generated/assets.dart';
import 'package:grandMastii/shared/widgets/no_data_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/app_sizing.dart';
import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/color_const.dart';
import '../../../shared/widgets/app_text.dart';
import '../../voice_party/providers/room_socket_provider.dart';
import '../models/live_room.dart';
import '../providers/live_room_provider.dart';
import '../providers/live_room_socket_provider.dart';
import '../widgets/room_tile_widgets.dart';

class ExploreTabScreen extends ConsumerStatefulWidget {
  const ExploreTabScreen({super.key});

  @override
  ConsumerState<ExploreTabScreen> createState() => _ExploreTabScreenState();
}

class _ExploreTabScreenState extends ConsumerState<ExploreTabScreen> {
  int _selectedFilterIndex = 0; // 0: Recommend (all), 1: New (< 1 hour)

  @override
  void initState() {
    super.initState();
    // Initialize and ensure socket controller is connected for real-time updates
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(liveRoomSocketControllerProvider.notifier).refreshRooms();
    });

    // Refresh room data to get latest lock status
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 300), () {
        ref.read(liveRoomsProvider.notifier).refresh();
      });
    });
  }

  /// Filter rooms based on selected filter index
  List<LiveRoom> _filterRooms(List<LiveRoom> rooms) {
    // First filter to only live rooms
    final liveRooms = rooms.where((room) => room.isLive).toList();

    switch (_selectedFilterIndex) {
      case 1: // New filter - rooms created within last 1 hour
        final oneHourAgo = DateTime.now().subtract(const Duration(hours: 1));
        return liveRooms
            .where((room) => room.createdAt.isAfter(oneHourAgo))
            .toList();
      case 0:
      default:
        return liveRooms;
    }
  }

  /// Join a room by room code and navigate to voice party screen
  void _joinRoom(LiveRoom room) {
    if (!mounted) return;
    showInfoMessage(context, 'Joining room...');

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
            context.go(
              RoutePath.voicePartyScreen,
              extra: {'roomId': room.id, 'roomCode': room.roomCode},
            );
          } else {
            final errorMessage = ref.read(roomSocketProvider).errorMessage;
            if (isRoomJoinCancelled(errorMessage)) {
              return;
            }
            showErrorMessage(context, joinRoomErrorText(errorMessage));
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

  @override
  Widget build(BuildContext context) {
    return ListView(
      primary: false,
      children: [
        AppSpacing.sizedBoxLg,
        AppSpacing.sizedBoxMd,
        Container(
          height: ScreenSize.height / 6,
          width: ScreenSize.width,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: NetworkImage(
                'https://marketplace.canva.com/EAGM-Zkspf0/1/0/1600w/canva-white-and-pink-illustrative-gaming-channel-banner-MovuV-IGVjw.jpg',
              ),
              fit: BoxFit.cover,
            ),
            borderRadius: BorderRadius.circular(15),
          ),
          margin: EdgeInsetsGeometry.only(
            left: AppSpacing.md,
            right: AppSpacing.md,
          ),
        ),
        Container(
          margin: EdgeInsetsGeometry.only(top: AppSpacing.lg),
          width: ScreenSize.width,
          decoration: BoxDecoration(color: AppColor.white),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppSpacing.sizedBoxMd,
              AppSpacing.sizedBoxMd,
              Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildCategoryCard(
                      context,
                      TranslationKeys.partyRanking.tr(ref),
                      Icons.workspace_premium,
                      [Color(0xffFFB74D), Color(0xffFFA726)],
                      Assets.assets.icons.crown.path,
                    ),
                    // _buildCategoryCard(
                    //   context,
                    //   TranslationKeys.partyGame.tr(ref),
                    //   Icons.sports_esports,
                    //   [Color(0xffBA68C8), Color(0xffAB47BC)],
                    //   Assets.iconsProfileGiftBox,
                    // ),
                    _buildCategoryCard(
                      context,
                      TranslationKeys.partyFamily.tr(ref),
                      Icons.castle,
                      [Color(0xff64B5F6), Color(0xff42A5F5)],
                      Assets.assets.icons.castle.path,
                    ),
                  ],
                ),
              ),
              AppSpacing.sizedBoxMd,
              Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Row(
                  children: [
                    _buildFilterChip(
                      context,
                      TranslationKeys.partyRecommend.tr(ref),
                      0,
                    ),
                    SizedBox(width: AppSpacing.sm),
                    _buildFilterChip(
                      context,
                      TranslationKeys.partyNew.tr(ref),
                      1,
                    ),
                  ],
                ),
              ),
              AppSpacing.sizedBoxMd,
              Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Consumer(
                  builder: (context, ref, child) {
                    final allRooms = ref.watch(liveRoomsListProvider);
                    final isLoading = ref.watch(liveRoomsLoadingProvider);
                    final error = ref.watch(liveRoomsErrorProvider);

                    // Filter rooms based on selected filter
                    final liveRooms = _filterRooms(allRooms);

                    // Show loading indicator
                    if (isLoading && liveRooms.isEmpty) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32.0),
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      );
                    }

                    // Show error message
                    if (error != null && liveRooms.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.error_outline,
                                size: 48,
                                color: Colors.red,
                              ),
                              const SizedBox(height: 16),
                              AppText('Error: $error'),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: () {
                                  ref
                                      .read(liveRoomsProvider.notifier)
                                      .refresh();
                                },
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    // Show empty state
                    if (liveRooms.isEmpty) {
                      return NoDataWidget(
                        message: 'No live rooms available',
                        content: 'Check back later for active rooms',
                      );
                    }

                    return RefreshIndicator(
                      onRefresh: () async {
                        await ref.read(liveRoomsProvider.notifier).refresh();
                      },
                      child: ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: liveRooms.length,
                        itemBuilder: (context, index) {
                          final room = liveRooms[index];

                          return Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.md,
                            ),
                            child: buildLiveRoomListing(
                              context,
                              room,
                              onTap: () {
                                final currentRooms = ref.read(
                                  liveRoomsListProvider,
                                );
                                final currentRoom = currentRooms.firstWhere(
                                  (r) => r.id == room.id,
                                  orElse: () => room,
                                );
                                _joinRoom(currentRoom);
                              },
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
              AppSpacing.sizedBoxMd,
              // Padding(
              //   padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
              //   child: Column(
              //     crossAxisAlignment: CrossAxisAlignment.start,
              //     children: [
              //       AppText(
              //         TranslationKeys.partyRecommendUserInRoom.tr(ref),
              //         style: TextStyles.body(
              //           context,
              //         ).copyWith(color: Colors.black),
              //       ),
              //       SizedBox(height: AppSpacing.md),
              //       SingleChildScrollView(
              //         scrollDirection: Axis.horizontal,
              //         child: Row(
              //           children: List.generate(4, (index) {
              //             final users = [
              //               {
              //                 'name': 'lado',
              //                 'image':
              //                     'https://randomuser.me/api/portraits/women/44.jpg',
              //                 'hasBadge': false,
              //               },
              //               {
              //                 'name': 'SONIA',
              //                 'image':
              //                     'https://randomuser.me/api/portraits/women/45.jpg',
              //                 'hasBadge': false,
              //               },
              //               {
              //                 'name': '🍓honeysh...',
              //                 'image':
              //                     'https://randomuser.me/api/portraits/women/46.jpg',
              //                 'hasBadge': false,
              //               },
              //               {
              //                 'name': '♡Kittu...',
              //                 'image':
              //                     'https://randomuser.me/api/portraits/women/47.jpg',
              //                 'hasBadge': true,
              //               },
              //             ];
              //             final user = users[index];
              //             return Padding(
              //               padding: EdgeInsets.only(right: AppSpacing.md),
              //               child: _buildRecommendedUser(context, user),
              //             );
              //           }),
              //         ),
              //       ),
              //     ],
              //   ),
              // ),
              // AppSpacing.sizedBoxMd,
              // Padding(
              //   padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
              //   child: Builder(
              //     builder: (context) {
              //       final List<Map<String, String>> roomData = [
              //         {
              //           'img': 'https://randomuser.me/api/portraits/men/32.jpg',
              //           'name': 'ツ, Mr. Silent★Boy.',
              //         },
              //         {
              //           'img':
              //               'https://randomuser.me/api/portraits/women/12.jpg',
              //           'name': '★ Queen Melody ツ',
              //         },
              //         {
              //           'img': 'https://randomuser.me/api/portraits/men/44.jpg',
              //           'name': 'Dark Knight • 47',
              //         },
              //         {
              //           'img':
              //               'https://randomuser.me/api/portraits/women/18.jpg',
              //           'name': 'Luna☆Dreamer',
              //         },
              //         {
              //           'img': 'https://randomuser.me/api/portraits/men/7.jpg',
              //           'name': 'Ghost•Riderツ',
              //         },
              //         {
              //           'img':
              //               'https://randomuser.me/api/portraits/women/33.jpg',
              //           'name': 'Ruby ♥ Heart',
              //         },
              //         {
              //           'img': 'https://randomuser.me/api/portraits/men/25.jpg',
              //           'name': 'Ace ✦ Legend',
              //         },
              //         {
              //           'img':
              //               'https://randomuser.me/api/portraits/women/21.jpg',
              //           'name': 'Crystal♡Vibes',
              //         },
              //         {
              //           'img': 'https://randomuser.me/api/portraits/men/52.jpg',
              //           'name': 'Blaze 🔥 Storm',
              //         },
              //         {
              //           'img':
              //               'https://randomuser.me/api/portraits/women/9.jpg',
              //           'name': 'Moonlight ☆ Fairy',
              //         },
              //       ];
              //
              //       return ListView.builder(
              //         shrinkWrap: true,
              //         physics: NeverScrollableScrollPhysics(),
              //         itemCount: (roomData.length).round(),
              //         itemBuilder: (context, index) {
              //           final item = roomData[index];
              //
              //           return Padding(
              //             padding: const EdgeInsets.only(bottom: AppSpacing.md),
              //             child: _buildRoomListing(
              //               context,
              //               item['img']!,
              //               item['name']!,
              //               hasShield: false,
              //             ),
              //           );
              //         },
              //       );
              //     },
              //   ),
              // ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryCard(
    BuildContext context,
    String title,
    IconData icon,
    List<Color> colors,
    String imgIcon,
  ) {
    return Expanded(
      child: Stack(
        clipBehavior: Clip.none,
        alignment: AlignmentGeometry.topCenter,
        children: [
          Container(
            width: ScreenSize.width / 4,
            margin: EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            padding: EdgeInsets.only(
              left: AppSpacing.md,
              right: AppSpacing.md,
              top: AppSpacing.lg,
              bottom: AppSpacing.md,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: colors,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: AlignmentGeometry.bottomCenter,
            child: AppText(
              title,
              style: TextStyles.body1(
                context,
              ).copyWith(color: AppColor.white, fontWeight: FontWeight.bold),
            ),
          ),
          Positioned(
            top: -30,
            child: Container(
              width: ScreenSize.width / 9,
              height: ScreenSize.width / 9,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(imgIcon),
                  alignment: AlignmentGeometry.center,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(BuildContext context, String label, int index) {
    final isSelected = _selectedFilterIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilterIndex = index;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColor.primary : AppColor.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: AppText(
          label,
          style: TextStyles.caption(context).copyWith(
            color: isSelected ? AppColor.white : Colors.black,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildRoomListing(
    BuildContext context,
    String imageUrl,
    String name, {
    bool hasShield = false,
    bool isSquare = false,
  }) {
    final roomIconSize = ScreenSize.width / 6;
    return Row(
      children: [
        Container(
          width: roomIconSize,
          height: roomIconSize,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            image: DecorationImage(
              image: NetworkImage(imageUrl),
              fit: BoxFit.cover,
            ),
          ),
        ),
        SizedBox(width: AppSpacing.md),
        Expanded(
          child: AppText(
            name,
            style: TextStyles.body(
              context,
            ).copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        Column(
          children: [
            Image.asset(Graphics.goldCoinIcon, scale: 6),
            AppSpacing.sizedBoxSm,
            Row(
              children: [
                Equalizer(
                  barCount: 3,
                  barWidth: 2.5,
                  maxBarHeight: roomIconSize / 5,
                  minBarHeight: roomIconSize / 12,
                ),
                AppSpacing.sizedBoxXs,
                AppText(
                  '4',
                  style: TextStyles.caption(
                    context,
                  ).copyWith(color: Colors.grey, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRecommendedUser(
    BuildContext context,
    Map<String, dynamic> user,
  ) {
    return Column(
      children: [
        Stack(
          children: [
            Container(
              padding: EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [AppColor.activeBlue, AppColor.primary],
                ),
              ),
              child: Container(
                padding: EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColor.white,
                ),
                child: CircleAvatar(
                  radius: 35,
                  backgroundImage: NetworkImage(user['image'] as String),
                ),
              ),
            ),
            if (user['hasBadge'] == true)
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  padding: EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColor.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.card_giftcard,
                    color: AppColor.white,
                    size: 12,
                  ),
                ),
              ),
          ],
        ),
        SizedBox(height: AppSpacing.xs),
        SizedBox(
          width: 70,
          child: AppText(
            user['name'] as String,
            style: TextStyles.caption2(
              context,
            ).copyWith(color: AppColor.bottomNavDarkBg),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class Equalizer extends StatefulWidget {
  /// Number of bars; default 3 for this example.
  final int barCount;

  /// Width of each bar in logical pixels.
  final double barWidth;

  /// Maximum height of the bars.
  final double maxBarHeight;

  /// Minimum height of the bars.
  final double minBarHeight;

  /// Color of the bars.
  final Color barColor;

  /// Duration of the animation loop.
  final Duration duration;

  const Equalizer({
    super.key,
    this.barCount = 3,
    this.barWidth = 14,
    this.maxBarHeight = 120,
    this.minBarHeight = 12,
    this.barColor = AppColor.activeBlue,
    this.duration = const Duration(milliseconds: 700),
  });

  @override
  State<Equalizer> createState() => _EqualizerState();
}

class _EqualizerState extends State<Equalizer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final List<double> _phases = [];

  @override
  void initState() {
    super.initState();
    // One controller for the whole equalizer; we use sin waves with different phase offsets per bar.
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..repeat();

    // Precompute phase offsets so each bar looks independent.
    for (int i = 0; i < widget.barCount; i++) {
      // Spread phases evenly around the circle and add a small random jitter for more organic motion.
      final basePhase = (2 * pi * i) / widget.barCount;
      final jitter = (Random().nextDouble() - 0.5) * 0.6; // small random offset
      _phases.add(basePhase + jitter);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // Tap to speed up/slow down (demo interactivity)
      onTap: () async {
        // toggle between two speeds
        if (_controller.duration == widget.duration) {
          _controller.duration = Duration(
            milliseconds: (widget.duration.inMilliseconds * 0.6).round(),
          );
        } else {
          _controller.duration = widget.duration;
        }
        // restart repeat so new duration takes effect smoothly
        _controller
          ..stop()
          ..repeat();
      },
      child: SizedBox(
        height: widget.maxBarHeight,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final t = _controller.value; // 0..1 looping

            // Build bars
            return Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(widget.barCount, (i) {
                // Make each bar follow a sin wave with its own phase and a small amplitude variance
                final phase = _phases[i];
                final freq = 2 * pi; // one full sine cycle per controller loop
                final sineValue = sin(freq * t + phase);

                final normalized = (sineValue + 1) / 2;

                // Apply an ease curve to make motion nicer
                final eased = Curves.easeInOut.transform(normalized);

                // Scale to height range
                final height =
                    widget.minBarHeight +
                    eased * (widget.maxBarHeight - widget.minBarHeight);

                // Slight width/spacing styling
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // Bar container
                      Container(
                        width: widget.barWidth,
                        height: height,
                        decoration: BoxDecoration(
                          color: widget.barColor,
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: [
                            BoxShadow(
                              color: widget.barColor.withValues(alpha: 0.25),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
            );
          },
        ),
      ),
    );
  }
}

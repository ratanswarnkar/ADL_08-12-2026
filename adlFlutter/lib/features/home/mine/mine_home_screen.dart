import 'package:grandMastii/core/localization/extensions/translation_extension.dart';
import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/features/party/models/user_rooms_response.dart';
import 'package:grandMastii/features/party/providers/user_rooms_provider.dart';
import 'package:grandMastii/features/party/providers/live_room_provider.dart';
import 'package:grandMastii/features/party/view/explore_tab_screen.dart'
    show Equalizer;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:grandMastii/core/api/api_client.dart';
import '../../../core/localization/models/translation_keys.dart';
import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/app_sizing.dart';
import '../../../core/utils/color_const.dart';
import '../../../shared/widgets/app_text.dart';
import '../../../shared/widgets/cached_image.dart';
import '../../../shared/widgets/no_data_widget.dart';
import '../../auth/models/my_room.dart';
import '../../auth/models/user_data.dart';
import '../../party/models/live_room.dart';
import '../../party/providers/live_room_socket_provider.dart';
import '../../profile/providers/local_user_provider.dart';
import '../../voice_party/providers/room_socket_provider.dart';
import '../../voice_party/providers/voice_party_call_provider.dart';
import '../../game/view/chess_room_joined_parser.dart';
import '../../e-commerce/models/product.dart' as ecom_model;
import '../../e-commerce/repository/product_repository.dart' as ecom_repo;
import '../../e-commerce/view/product_details.dart';
import '../../game/ludo_game/online/ui/widget/online_play_friend_sheet.dart';

class MinePage extends ConsumerStatefulWidget {
  const MinePage({super.key});

  @override
  ConsumerState<MinePage> createState() => _MinePageState();
}

class _MinePageState extends ConsumerState<MinePage> {
  final ApiClient _api = ApiClient.instance;
  bool _isStartingChessMatch = false;

  @override
  void initState() {
    super.initState();
    // Initialize and ensure socket controller is connected for real-time room updates
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(liveRoomSocketControllerProvider.notifier).refreshRooms();
    });
  }

  @override
  void dispose() {
    _api.offChessRoomJoined();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ScreenSize.init(context);

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        // Allow nested scrolling
        return false;
      },
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // SizedBox(height: AppSpacing.md),
            // My room section
            _buildMyRoomSection(),
            SizedBox(height: AppSpacing.lg),
            // Recents section - Horizontal
            _buildRecentsSection(),
            SizedBox(height: AppSpacing.lg),
            _buildRecentGamesSection(),
            SizedBox(height: AppSpacing.lg),
            _buildRecentEcommerceSection(),
            SizedBox(height: AppSpacing.lg),
            // Following section - Vertical
            _buildFollowingSection(),
            SizedBox(height: AppSpacing.lg),
            // Managed section - Vertical
            _buildManagedSection(),
            SizedBox(height: ScreenSize.height * 0.15),
          ],
        ),
      ),
    );
  }

  Widget _buildMyRoomSection() {
    final userAsync = ref.watch(localUserProvider);
    final user = userAsync.maybeWhen(data: (data) => data, orElse: () => null);
    final hasMyRoom = user?.myRoom != null && user!.myRoom!.roomCode.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          'My room',
          style: TextStyles.heading3(
            context,
          ).copyWith(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: AppSpacing.md),
        if (hasMyRoom)
          _buildMyRoomCard(user)
        else
          GestureDetector(
            onTap: () => context.push(RoutePath.createRoom),
            child: Container(
              padding: EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: Colors.grey.shade300.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(12),
              ),
              child: AppText(
                'No active room',
                style: TextStyles.body(context),
                color: Colors.black,
              ),
            ),
          ),
      ],
    );
  }

  void _handleMyRoom(UserData? user) {
    if (!mounted) return;
    // Check if user has a room
    final myRoom = user?.myRoom;
    if (myRoom != null && myRoom.roomCode.isNotEmpty) {
      // User has a room - attempt to join it
      _joinRoom(myRoom);
    } else {
      // No room found - navigate to create room screen
      context.push(RoutePath.createRoom);
    }
  }

  /// Join room directly via socket - simple format
  void _joinRoom(MyRoom room) async {
    if (!mounted) return;

    final roomCode = room.roomCode;
    final roomId = room.id;

    showInfoMessage(context, TranslationKeys.homeJoiningRoom.tr(ref));

    // Join the room via socket
    final roomSocketNotifier = ref.read(roomSocketProvider.notifier);

    roomSocketNotifier
        .joinRoom(
          roomCode: roomCode,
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
              extra: {'roomId': roomId, 'roomCode': roomCode},
            );
          } else {
            // Check if this was a password cancellation
            final errorMessage = ref.read(roomSocketProvider).errorMessage;
            if (isRoomJoinCancelled(errorMessage)) {
              return;
            }

            showErrorMessage(context, joinRoomErrorText(errorMessage));
            if (errorMessage != null &&
                !errorMessage.toLowerCase().contains('not found')) {
              return;
            }

            // If join fails because room is missing, refresh profile and go to create
            ref.invalidate(localUserProvider);
            ref.read(localUserProvider.future).then((_) {
              if (!mounted) return;
              context.push(RoutePath.createRoom);
            });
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

  /// Join UserRoom directly via socket
  void _joinUserRoom(UserRoom room) async {
    if (!mounted) return;

    final roomCode = room.roomCode;
    final roomId = room.id;

    showInfoMessage(context, TranslationKeys.homeJoiningRoom.tr(ref));

    // Join the room via socket
    final roomSocketNotifier = ref.read(roomSocketProvider.notifier);

    roomSocketNotifier
        .joinRoom(
          roomCode: roomCode,
          context: context,
          shouldCheckPassword: true,
          isLocked: room.isLocked,
          roomTitle: room.title,
          hostId: room.hostId,
        )
        .then((success) {
          if (!mounted) return;

          if (success) {
            // Navigate to voice party screen
            context.go(
              RoutePath.voicePartyScreen,
              extra: {'roomId': roomId, 'roomCode': roomCode},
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

  Widget _buildMyRoomCard(user) {
    final callState = ref.watch(voicePartyCallProvider);
    final roomSocketState = ref.watch(roomSocketProvider);
    final roomState = roomSocketState.roomState;
    final room = roomState.room;

    // Use myRoom data as primary source for room name, fallback to socket room state
    final myRoom = user?.myRoom;
    final roomName =
        myRoom?.title ??
        room?.title ??
        room?.roomCode ??
        callState.session.roomName ??
        'Room';
    final memberCount = roomState.members.length;

    return GestureDetector(
      onTap: () => _handleMyRoom(user),
      child: Container(
        padding: EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade400),
        ),
        child: Row(
          children: [
            // Avatar
            Stack(
              children: [
                Container(
                  width: ScreenSize.width * 0.2,
                  height: ScreenSize.width * 0.2,
                  decoration: BoxDecoration(
                    color: AppColor.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: AppText(
                      roomName.isNotEmpty ? roomName[0].toUpperCase() : 'R',
                      style: TextStyles.heading1(
                        context,
                      ).copyWith(color: AppColor.white, fontSize: 32),
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.lightBlue,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: AppText(
                      'New',
                      style: TextStyles.caption(context).copyWith(
                        color: AppColor.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(width: AppSpacing.sm),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: AppColor.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: AppText(
                            roomName.isNotEmpty
                                ? roomName[0].toUpperCase()
                                : 'R',
                            style: TextStyles.caption(
                              context,
                            ).copyWith(color: AppColor.white, fontSize: 10),
                          ),
                        ),
                      ),
                      SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: AppText(
                          roomName.isNotEmpty ? roomName : 'Room',
                          style: TextStyles.body(context).copyWith(
                            color: Colors.black87,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.sm),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 0,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade500,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Equalizer(
                              barCount: 3,
                              barWidth: 2.0,
                              maxBarHeight: 10,
                              minBarHeight: 5,
                              barColor: AppColor.white,
                            ),
                            AppSpacing.sizedBoxSm,
                            AppText(
                              memberCount.toString(),
                              style: TextStyles.viewAllBtn(
                                context,
                              ).copyWith(color: AppColor.white),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentsSection() {
    final userRoomsState = ref.watch(userRoomsProvider);
    final liveRoomsState = ref.watch(liveRoomsProvider);
    final rooms = userRoomsState.recentlyRooms;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            AppText(
              'Recents',
              style: TextStyles.heading3(
                context,
              ).copyWith(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Colors.grey.shade600,
            ),
          ],
        ),
        SizedBox(height: AppSpacing.md),
        Container(
          padding: EdgeInsets.all(3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF6c0c37).withValues(alpha: 0.3), // Light blue
                Color(0xFF6c0c37).withValues(alpha: 0.6), // Lighter blue
                Color(0xFF4d0530).withValues(alpha: 0.7), // Medium blue
              ],
            ),
            border: Border.all(color: Color(0xFF4d0530), width: 1.5),
          ),
          child: Stack(
            children: [
              if (rooms.isEmpty)
                Container(
                  // height: 120,
                  padding: EdgeInsets.all(AppSpacing.md),
                  child: Center(
                    child: AppText(
                      'No recent rooms',
                      style: TextStyles.body(
                        context,
                      ).copyWith(color: Colors.grey.shade600),
                    ),
                  ),
                )
              else
                SizedBox(
                  height: 120,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: rooms.length,
                    itemBuilder: (context, index) {
                      final room = rooms[index];
                      // Get member count from live rooms data
                      LiveRoom? liveRoom;
                      try {
                        liveRoom = liveRoomsState.rooms.firstWhere(
                          (lr) => lr.id == room.id,
                        );
                      } catch (e) {
                        liveRoom = null;
                      }
                      final memberCount = liveRoom?.members?.length ?? 0;
                      return _buildHorizontalRoomItem(
                        room,
                        'recently',
                        memberCount,
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _startChessQuickMatch() async {
    if (_isStartingChessMatch || !mounted) return;
    final user = ref.read(localUserProvider).value;
    final userId = user?.id.toString() ?? '';
    final userName = user?.name ?? user?.username ?? 'Player';
    final userImage = user?.avatarUrl;
    if (userId.isEmpty) {
      showErrorMessage(context, 'Unable to start game. Please login again.');
      return;
    }

    setState(() => _isStartingChessMatch = true);
    showInfoMessage(context, 'Finding an opponent...');

    _api.offChessRoomJoined();
    _api.onChessRoomJoined((data) {
      if (!mounted) return;
      final flat = flattenChessRoomJoinedPayload(data);
      if (flat.isEmpty) return;

      final roomId = (flat['roomId'] ?? '').toString();
      if (roomId.isEmpty) return;

      final turnPlayerId = flat['turnPlayerId']?.toString();
      final plist = flat['players'];
      final players = plist is List
          ? List<Map<String, dynamic>>.from(
              plist.map(
                (p) => p is Map
                    ? Map<String, dynamic>.from(p)
                    : <String, dynamic>{},
              ),
            )
          : <Map<String, dynamic>>[];
      final isMyTurn =
          turnPlayerId != null && turnPlayerId.trim() == userId.trim();

      bool? initialWhiteTurn;
      final iw = flat['isWhiteTurn'];
      if (iw is bool) {
        initialWhiteTurn = iw;
      } else if (iw is num) {
        initialWhiteTurn = iw != 0;
      }

      _api.offChessRoomJoined();
      if (mounted) {
        setState(() => _isStartingChessMatch = false);
      }

      context.push(
        RoutePath.waitingScreen,
        extra: <String, dynamic>{
          'roomId': roomId,
          'myUserId': userId,
          'myName': userName,
          'myImage': userImage,
          'players': players,
          'isMyTurn': isMyTurn,
          'turnPlayerId': turnPlayerId,
          'isChessLobbyCreator': true,
          'isWhiteTurn': initialWhiteTurn ?? true,
        },
      );
    });

    try {
      await _api.emitChessFindOrCreateGame(userId: userId, name: userName);
    } catch (_) {
      _api.offChessRoomJoined();
      if (!mounted) return;
      setState(() => _isStartingChessMatch = false);
      showErrorMessage(context, 'Unable to start game. Please try again.');
    }
  }

  Future<void> _openLudoSection() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const OnlineFriendsSheet(),
    );
  }

  Widget _buildRecentGamesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          'Recent Games',
          style: TextStyles.heading3(
            context,
          ).copyWith(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: _openLudoSection,
                child: Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white24),
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                  child: Column(
                    children: [
                      Image.asset(
                        'assets/images/home_section/ludo_icon.jpeg',
                        height: 42,
                        width: 42,
                        fit: BoxFit.cover,
                      ),
                      SizedBox(height: AppSpacing.sm),
                      AppText(
                        'Ludo',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.white70,
                      ),
                      const SizedBox(height: 2),
                      AppText(
                        'Tap to play',
                        fontSize: 10,
                        color: Colors.white70,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(width: AppSpacing.md),
            Expanded(
              child: GestureDetector(
                onTap: _isStartingChessMatch ? null : _startChessQuickMatch,
                child: Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFF6366F1), width: 1.2),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFF1E1B4B).withValues(alpha: 0.9),
                        const Color(0xFF312E81).withValues(alpha: 0.95),
                      ],
                    ),
                  ),
                  child: Column(
                    children: [
                      _isStartingChessMatch
                          ? const SizedBox(
                              width: 40,
                              height: 40,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Image.asset(
                              'assets/images/home_section/chess.jpeg',
                              height: 42,
                              width: 42,
                              fit: BoxFit.cover,
                            ),
                      SizedBox(height: AppSpacing.sm),
                      AppText(
                        _isStartingChessMatch ? 'Creating...' : 'Chess',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 2),
                      AppText(
                        _isStartingChessMatch ? 'Finding...' : 'Tap to play',
                        fontSize: 10,
                        color: Colors.white70,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRecentEcommerceSection() {
    return FutureBuilder<Map<String, List<ecom_model.Product>>>(
      future: ecom_repo.ProductRepository().getSections(limit: 8),
      builder: (context, snapshot) {
        final sections = snapshot.data ?? <String, List<ecom_model.Product>>{};
        final merged = <ecom_model.Product>[
          ...(sections['topSelling'] ?? const <ecom_model.Product>[]),
          ...(sections['topRated'] ?? const <ecom_model.Product>[]),
        ];
        final unique = <int, ecom_model.Product>{};
        for (final item in merged) {
          unique[item.id] = item;
        }
        final items = unique.values.take(8).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(
              'Recent E-commerce',
              style: TextStyles.heading3(
                context,
              ).copyWith(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: AppSpacing.md),
            if (snapshot.connectionState == ConnectionState.waiting)
              const Center(child: CircularProgressIndicator())
            else if (items.isEmpty)
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: AppText(
                  'No e-commerce items found',
                  style: TextStyles.body(context).copyWith(color: Colors.white70),
                ),
              )
            else
              SizedBox(
                height: 135,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: items.length,
                  separatorBuilder: (_, __) => SizedBox(width: AppSpacing.sm),
                  itemBuilder: (_, i) {
                    final item = items[i];
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ProductDetailScreen(productId: item.id),
                          ),
                        );
                      },
                      child: Container(
                        width: 110,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: Colors.white.withValues(alpha: 0.92),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: CachedImage(
                                  imageUrl: item.imageUrl ?? '',
                                  width: 94,
                                  height: 74,
                                  fit: BoxFit.cover,
                                  placeholderColor: Colors.grey.shade300,
                                  errorColor: Colors.grey.shade300,
                                ),
                              ),
                            ),
                            SizedBox(height: 6),
                            AppText(
                              item.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyles.caption(
                                context,
                              ).copyWith(color: Colors.black87),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildFollowingSection() {
    final userRoomsState = ref.watch(userRoomsProvider);
    final liveRoomsState = ref.watch(liveRoomsProvider);
    final rooms = userRoomsState.followingRooms;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          'My followings',
          style: TextStyles.heading3(
            context,
          ).copyWith(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: AppSpacing.md),
        if (rooms.isEmpty)
          NoDataWidget(
            message: 'No following rooms yet',
            content:
                'You have not followed any party room yet! follow room and check back later.',
            textColor: Colors.black87,
          )
        else
          ...rooms.map((room) {
            LiveRoom? liveRoom;
            try {
              liveRoom = liveRoomsState.rooms.firstWhere(
                (lr) => lr.id == room.id,
              );
            } catch (e) {
              liveRoom = null;
            }
            final memberCount = liveRoom?.members?.length ?? 0;
            return _buildVerticalRoomItem(room, 'following', memberCount);
          }),
      ],
    );
  }

  Widget _buildManagedSection() {
    final userRoomsState = ref.watch(userRoomsProvider);
    final liveRoomsState = ref.watch(liveRoomsProvider);
    final managedRoom = userRoomsState.managedRoom;
    final rooms = managedRoom != null ? [managedRoom] : [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          'Managed',
          style: TextStyles.heading3(
            context,
          ).copyWith(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: AppSpacing.md),
        if (rooms.isEmpty)
          NoDataWidget(
            message: 'No managed rooms yet',
            content:
                'You have not created any party room yet! create room and manage it here.',
            textColor: Colors.black87,
          )
        else
          ...rooms.map((room) {
            LiveRoom? liveRoom;
            try {
              liveRoom = liveRoomsState.rooms.firstWhere(
                (lr) => lr.id == room.id,
              );
            } catch (e) {
              liveRoom = null;
            }
            final memberCount = liveRoom?.members?.length ?? 0;
            return _buildVerticalRoomItem(room, 'managed', memberCount);
          }),
      ],
    );
  }

  Widget _buildHorizontalRoomItem(
    UserRoom room,
    String storageKey,
    int memberCount,
  ) {
    return GestureDetector(
      onTap: () => _joinUserRoom(room),
      // onTap: () {
      //   buildRoomListing(
      //     context,
      //     room.hostAvatar,
      //     room.title,
      //     storageKey,
      //     hasShield: room.isLive,
      //     room: room,
      //   );
      // },
      child: Container(
        width: 100,
        margin: EdgeInsets.only(right: AppSpacing.sm),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF6c0c37).withValues(alpha: 0.3), // Light blue
              Color(0xFF6c0c37), // Lighter blue
              Color(0xFF4d0530).withValues(alpha: 0.7), // Medium blue
            ],
          ),
          border: Border.all(color: Color(0xFF4d0530), width: 1),
        ),
        child: Stack(
          children: [
            Column(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(10),
                      topRight: Radius.circular(10),
                      bottomLeft: Radius.circular(10),
                      bottomRight: Radius.circular(10),
                    ),
                    child: CachedImage(
                      imageUrl: room.hostAvatar,
                      width: 100,
                      height: 100,
                      fit: BoxFit.cover,
                      placeholderColor: Colors.grey.shade300,
                      errorColor: Colors.grey.shade300,
                    ),
                  ),
                ),
              ],
            ),
            Positioned(
              bottom: 8,
              right: 8,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Equalizer(
                      barCount: 3,
                      barWidth: 2.0,
                      maxBarHeight: 8,
                      minBarHeight: 4,
                      barColor: AppColor.white,
                    ),
                    SizedBox(width: 4),
                    AppText(
                      memberCount.toString(),
                      style: TextStyles.caption(
                        context,
                      ).copyWith(color: AppColor.white, fontSize: 9),
                    ),
                    // AppText(
                    //   "",
                    //   style: TextStyles.caption(
                    //     context,
                    //   ).copyWith(color: AppColor.white, fontSize: 9),
                    // ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVerticalRoomItem(
    UserRoom room,
    String storageKey,
    int memberCount,
  ) {
    return GestureDetector(
      onTap: () => _joinUserRoom(room),
      child: Container(
        margin: EdgeInsets.only(bottom: AppSpacing.md),
        padding: EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF6c0c37).withValues(alpha: 0.3), // Light blue
              Color(0xFF6c0c37), // Lighter blue
              Color(0xFF4d0530).withValues(alpha: 0.7), // Medium blue
            ],
          ),
          border: Border.all(color: Color(0xFF4d0530), width: 1),
        ),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: Colors.grey.shade200,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: CachedImage(
                  imageUrl: room.hostAvatar,
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                  placeholderColor: Colors.grey.shade300,
                  errorColor: Colors.grey.shade300,
                ),
              ),
            ),
            SizedBox(width: AppSpacing.md),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    room.title,
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4),
                  AppText('ID: ${room.roomCode}', color: Colors.white),
                ],
              ),
            ),
            // Activity indicator
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Equalizer(
                    barCount: 3,
                    barWidth: 2.0,
                    maxBarHeight: 10,
                    minBarHeight: 5,
                    barColor: Colors.grey.shade700,
                  ),
                  SizedBox(width: 4),
                  AppText(
                    memberCount.toString(),
                    style: TextStyles.caption(
                      context,
                    ).copyWith(color: Colors.grey.shade700),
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

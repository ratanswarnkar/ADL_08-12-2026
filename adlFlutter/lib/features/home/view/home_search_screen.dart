import 'package:grandMastii/core/localization/extensions/translation_extension.dart';
import 'package:grandMastii/core/localization/models/translation_keys.dart';
import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/theme/back_ground_theme.dart';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/core/utils/debouncer.dart';
import 'package:grandMastii/features/home/models/home_feed_models.dart';
import 'package:grandMastii/features/party/models/live_room.dart';
import 'package:grandMastii/features/party/models/search_responce.dart';
import 'package:grandMastii/features/party/providers/live_room_provider.dart';
import 'package:grandMastii/features/party/providers/party_provider.dart';
import 'package:grandMastii/features/party/view/explore_tab_screen.dart';
import 'package:grandMastii/features/voice_party/providers/room_socket_provider.dart';
import 'package:grandMastii/shared/widgets/app_bar_back_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:grandMastii/shared/widgets/no_data_widget.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../party/providers/live_room_socket_provider.dart';

class HomeSearchScreen extends ConsumerStatefulWidget {
  const HomeSearchScreen({super.key});

  @override
  ConsumerState<HomeSearchScreen> createState() => _HomeSearchScreenState();
}

class _HomeSearchScreenState extends ConsumerState<HomeSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final Debouncer _searchDebouncer = Debouncer(
    delay: Duration(milliseconds: 400),
  );

  List<LiveRoom> _filteredRooms = [];
  List<SearchUser> _searchUsers = [];
  List<LiveRoom> _searchRoomsFromApi = [];
  bool _isSearching = false;
  bool _isLoadingSearch = false;
  bool _useApiResults = false;

  @override
  void initState() {
    super.initState();
    // Auto-focus on text field when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchFocusNode.requestFocus();
      // Initialize and ensure socket controller is connected for real-time updates
      ref.read(liveRoomSocketControllerProvider.notifier).refreshRooms();

      // Refresh room data to get latest lock status
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) {
          ref.read(liveRoomsProvider.notifier).refresh();
        }
      });
    });
    _searchController.addListener(_onSearchChanged);
    // Initialize with all rooms
    _filteredRooms = ref.read(liveRoomsListProvider);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchDebouncer.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.trim();
    setState(() {
      _isSearching = query.isNotEmpty;
      if (!_isSearching) {
        _useApiResults = false;
        _searchUsers = [];
        _searchRoomsFromApi = [];
        _filteredRooms = ref.read(liveRoomsListProvider);
      } else {
        // Show local filtered rooms while waiting for API (during debounce)
        final allRooms = ref.read(liveRoomsListProvider);
        final q = query.toLowerCase();
        _filteredRooms = allRooms.where((room) {
          final titleMatch = room.title.toLowerCase().contains(q);
          final roomCodeMatch = room.roomCode.toLowerCase().contains(q);
          final roomIdMatch = room.id.toString().contains(q);
          final hostNameMatch = room.host.name.toLowerCase().contains(q);
          final hostIdMatch = room.host.id.toString().contains(q);
          return titleMatch ||
              roomCodeMatch ||
              roomIdMatch ||
              hostNameMatch ||
              hostIdMatch;
        }).toList();
        _searchDebouncer(() => _performApiSearch(query));
      }
    });
  }

  Future<void> _performApiSearch(String query) async {
    if (query.isEmpty || !mounted) return;

    setState(() => _isLoadingSearch = true);

    final repository = ref.read(partyRepositoryProvider);
    final response = await repository.searchRoom(roomCode: query);

    if (!mounted) return;

    setState(() {
      _isLoadingSearch = false;
      if (response.isSuccess && response.data != null) {
        _useApiResults = true;
        _searchUsers = response.data!.users;
        _searchRoomsFromApi = response.data!.rooms.map((searchRoom) {
          HomePostUser host;
          try {
            host = response.data!.users
                .firstWhere((u) => u.id == searchRoom.hostId)
                .toHomePostUser();
          } catch (_) {
            host = HomePostUser(
              id: searchRoom.hostId,
              name: 'User',
              avatarUrl: null,
            );
          }
          return searchRoom.toLiveRoom(host);
        }).toList();
      } else {
        _searchUsers = [];
        _searchRoomsFromApi = [];
      }
    });
  }

  void _openUserProfile(int userId) {
    if (!mounted) return;
    context.push(RoutePath.userProfileVisit, extra: {'userId': userId});
  }

  Widget _buildUserItem(SearchUser user) {
    return Material(
      color: Colors.transparent,
      child: ListTile(
        onTap: () => _openUserProfile(user.id),
        tileColor: AppColor.postTileBgDarkBlue.withValues(alpha: 0.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        leading: CircleAvatar(
          radius: 24,
          backgroundImage: user.avatarUrl != null && user.avatarUrl!.isNotEmpty
              ? NetworkImage(user.avatarUrl!)
              : null,
          backgroundColor: AppColor.primary.withValues(alpha: 0.5),
          child: user.avatarUrl == null || user.avatarUrl!.isEmpty
              ? Icon(CupertinoIcons.person_fill, color: AppColor.white)
              : null,
        ),
        title: AppText(
          user.name ?? user.username,
          style: TextStyles.body(context).copyWith(color: AppColor.white),
        ),
        subtitle: user.roomCode != null && user.roomCode!.isNotEmpty
            ? AppText(
                'Room: ${user.roomCode}',
                style: TextStyles.caption(
                  context,
                ).copyWith(color: AppColor.white.withValues(alpha: 0.7)),
              )
            : null,
        trailing: Icon(
          CupertinoIcons.chevron_right,
          color: AppColor.white.withValues(alpha: 0.6),
        ),
      ),
    );
  }

  void _joinRoom(LiveRoom room) {
    if (!mounted) return;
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

  @override
  Widget build(BuildContext context) {
    ref.watch(liveRoomsListProvider); // Rebuild when rooms update

    // Re-apply filter when room data changes from provider (only when not using API results)
    ref.listen(liveRoomsListProvider, (previous, next) {
      if (previous != next && mounted && !_useApiResults) {
        _onSearchChanged();
      }
    });

    final roomsToShow = _useApiResults ? _searchRoomsFromApi : _filteredRooms;
    final hasUsers = _searchUsers.isNotEmpty;
    final hasRooms = roomsToShow.isNotEmpty;
    final hasAnyResults = hasUsers || hasRooms;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        toolbarHeight: kToolbarHeight,
        backgroundColor: Colors.transparent,

        elevation: 0, // ❌ shadow remove
        scrolledUnderElevation: 0, // ❌ scroll pe white overlay remove
        surfaceTintColor: Colors.transparent,
        leading: AppBarBackButton(
          btnColor: Colors.black,
          btnBgColor: Colors.black.withValues(alpha: 0.15),
        ),
        title: AppText(
          'Search',
          style: TextStyles.heading2(context).copyWith(color: Colors.white),
        ),

        bottom: PreferredSize(
          preferredSize: Size.fromHeight(kToolbarHeight * 1.5),
          child: Material(
            color: Colors.transparent,
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: _searchController,
              builder: (context, value, child) {
                return Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.md,
                  ),
                  color: Colors.transparent,
                  child: TextField(
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    cursorColor: Colors.white,
                    style: TextStyles.body(
                      context,
                    ).copyWith(color: Colors.black),
                    decoration: InputDecoration(
                      hintText: TranslationKeys.homeSearchHint.tr(ref),
                      hintStyle: TextStyles.body(
                        context,
                      ).copyWith(color: Colors.black),
                      prefixIcon: Icon(
                        CupertinoIcons.search,
                        color: Colors.black,
                        size: 20,
                      ),
                      suffixIcon: value.text.isNotEmpty
                          ? IconButton(
                              icon: Icon(
                                CupertinoIcons.clear_circled_solid,
                                color: Colors.black,
                                size: 20,
                              ),
                              onPressed: () {
                                _searchController.clear();
                                _searchFocusNode.requestFocus();
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      isDense: true,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: AppImageBackground(
          child: Container(
            // margin: EdgeInsetsGeometry.only(top: kToolbarHeight * 2.2),
            child: _isLoadingSearch
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CupertinoActivityIndicator(color: Colors.white),
                        AppSpacing.sizedBoxSm,
                        AppText(
                          'Searching...',
                          style: TextStyles.body(
                            context,
                          ).copyWith(color: AppColor.white),
                        ),
                      ],
                    ),
                  )
                : !hasAnyResults
                ? Center(
                    child: NoDataWidget(
                      hadMargin: false,
                      message: _isSearching
                          ? TranslationKeys.homeNoSearchResults.tr(ref)
                          : TranslationKeys.homeNoLiveRoomsAvailable.tr(ref),
                      content: _isSearching
                          ? ''
                          : TranslationKeys.homeCheckBackLater.tr(ref),
                    ),
                  )
                : CustomScrollView(
                    slivers: [
                      if (hasUsers) ...[
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              AppSpacing.md,
                              AppSpacing.md,
                              AppSpacing.md,
                              AppSpacing.xs,
                            ),
                            child: AppText(
                              'Users',
                              style: TextStyles.heading3(context).copyWith(
                                color: AppColor.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        SliverList(
                          delegate: SliverChildBuilderDelegate((
                            context,
                            index,
                          ) {
                            final user = _searchUsers[index];
                            return Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: AppSpacing.xs,
                              ),
                              child: _buildUserItem(user),
                            );
                          }, childCount: _searchUsers.length),
                        ),
                        SliverToBoxAdapter(child: AppSpacing.sizedBoxMd),
                      ],
                      if (hasRooms) ...[
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              AppSpacing.md,
                              hasUsers ? AppSpacing.sm : AppSpacing.md,
                              AppSpacing.md,
                              AppSpacing.xs,
                            ),
                            child: AppText(
                              'Rooms',
                              style: TextStyles.heading3(context).copyWith(
                                color: AppColor.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        SliverPadding(
                          padding: EdgeInsets.all(AppSpacing.md),
                          sliver: SliverGrid(
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  mainAxisSpacing: AppSpacing.sm,
                                  crossAxisSpacing: AppSpacing.sm,
                                  childAspectRatio: .7,
                                ),
                            delegate: SliverChildBuilderDelegate((
                              context,
                              index,
                            ) {
                              final room = roomsToShow[index];
                              return _buildRoomItem(room);
                            }, childCount: roomsToShow.length),
                          ),
                        ),
                      ],
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoomItem(LiveRoom room) {
    return GestureDetector(
      onTap: () => _joinRoom(room),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: AppColor.white,
          border: Border.all(color: Colors.grey.shade600),
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: CachedImage(
                    width: ScreenSize.width,
                    imageUrl: room.roomAvtarImg ?? room.host.avatarUrl ?? '',
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(10),
                      topRight: Radius.circular(10),
                    ),
                  ),
                ),
                AppSpacing.sizedBoxXs,
                AppText(
                  textAlign: TextAlign.left,
                  room.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  padding: const EdgeInsets.symmetric(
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
                return Positioned(
                  top: 0,
                  left: 0,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColor.primary,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(10),
                        bottomRight: Radius.circular(10),
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(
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

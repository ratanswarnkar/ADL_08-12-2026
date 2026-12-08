import 'package:grandMastii/core/localization/extensions/translation_extension.dart';
import 'package:grandMastii/core/localization/models/translation_keys.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/profile/models/follower_user.dart';
import 'package:grandMastii/features/profile/models/visitor_user.dart';
import 'package:grandMastii/features/profile/providers/followers_following_provider.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/voice_party/models/room.dart';
import 'package:grandMastii/features/voice_party/models/room_member.dart';
import 'package:grandMastii/shared/widgets/app_bar_back_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/share_to_friend_popup.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routes/route_name.dart';
import '../../../shared/live_kit/config/livekit_config.dart';
import '../../../shared/live_kit/services/livekit/livekit_token_generator.dart';
import '../../chat/utils/conversation_utils.dart';
import '../../home/providers/video_chat_provider.dart';
import '../../home/view/audio_chat_screen.dart';
import '../../home/view/video_chat_screen.dart';

/// Enum to specify which data to display on the screen
enum DisplayMode { followers, following, friends, visitors }

/// Screen to display followers, following, or friends lists for a user
/// When [room] and [hostMember] are provided, shows "Share friends" mode for room sharing
class FollowersFollowingScreen extends ConsumerStatefulWidget {
  const FollowersFollowingScreen({
    super.key,
    required this.userId,
    this.displayModeString = 'followers', // What to display as string
    this.room,
    this.hostMember,
  });

  final int userId;
  final String displayModeString;
  final Room? room;
  final RoomMember? hostMember;

  bool get isShareMode => room != null && hostMember != null;

  DisplayMode get displayMode {
    switch (displayModeString) {
      case 'following':
        return DisplayMode.following;
      case 'friends':
        return DisplayMode.friends;
      case 'visitors':
        return DisplayMode.visitors;
      case 'followers':
      default:
        return DisplayMode.followers;
    }
  }

  @override
  ConsumerState<FollowersFollowingScreen> createState() =>
      _FollowersFollowingScreenState();
}

class _FollowersFollowingScreenState
    extends ConsumerState<FollowersFollowingScreen> {
  @override
  Widget build(BuildContext context) {
    final provider = ref.watch(followersFollowingProvider);

    return Scaffold(
      backgroundColor: AppColor.white,
      appBar: AppBar(
        backgroundColor: AppColor.white,
        elevation: 0,
        leading: AppBarBackButton(),
        centerTitle: false,
        title: AppText(
          _getScreenTitle(),
          style: TextStyles.heading4(
            context,
          ).copyWith(color: Colors.black, fontWeight: FontWeight.w600),
        ),
      ),
      body: _UserListTab(
        userId: widget.userId,
        displayMode: widget.displayMode,
        provider: provider,
        room: widget.room,
        hostMember: widget.hostMember,
      ),
    );
  }

  String _getScreenTitle() {
    if (widget.isShareMode && widget.displayMode == DisplayMode.friends) {
      return 'Share friends';
    }
    switch (widget.displayMode) {
      case DisplayMode.followers:
        return TranslationKeys.profileFollowers.tr(ref);
      case DisplayMode.following:
        return TranslationKeys.profileFollowing.tr(ref);
      case DisplayMode.friends:
        return TranslationKeys.profileFriends.tr(ref);
      case DisplayMode.visitors:
        return TranslationKeys.profileVisitors.tr(ref);
    }
  }
}

/// Content for displaying list of users (followers, following, or friends)
class _UserListTab extends ConsumerStatefulWidget {
  const _UserListTab({
    required this.userId,
    required this.displayMode,
    required this.provider,
    this.room,
    this.hostMember,
  });

  final int userId;
  final DisplayMode displayMode;
  final FollowersFollowingProvider provider;
  final Room? room;
  final RoomMember? hostMember;

  bool get isShareMode => room != null && hostMember != null;

  @override
  ConsumerState<_UserListTab> createState() => _UserListTabState();
}

class _UserListTabState extends ConsumerState<_UserListTab> {
  @override
  void initState() {
    super.initState();
    // Force refresh data when screen is first displayed
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.provider.forceRefreshData(widget.userId);
    });
  }

  void _showSharePopup(BuildContext context, FollowerUser friend) {
    if (widget.room == null || widget.hostMember == null) return;
    showDialog(
      context: context,
      builder: (ctx) => ShareToFriendPopup(
        friend: friend,
        room: widget.room!,
        hostMember: widget.hostMember!,
        currentUserId: widget.userId,
        onSent: () {
          Navigator.of(ctx).pop(); // Close share dialog
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: AppText(
                'Room shared with ${friend.name}',
                style: TextStyles.body(context).copyWith(color: AppColor.white),
              ),
              backgroundColor: AppColor.primary,
            ),
          );
          // Navigate back to our room
          context.go(
            RoutePath.voicePartyScreen,
            extra: {
              'roomId': widget.room!.id,
              'roomCode': widget.room!.roomCode,
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final users = switch (widget.displayMode) {
      DisplayMode.followers => widget.provider.getFollowers(widget.userId),
      DisplayMode.following => widget.provider.getFollowings(widget.userId),
      DisplayMode.friends => widget.provider.getFriends(widget.userId),
      DisplayMode.visitors => widget.provider.getVisitors(widget.userId),
    };

    final isLoading = widget.provider.isLoading(widget.userId);
    final error = widget.provider.getError(widget.userId);
    final hasData = widget.provider.isLoaded(widget.userId);

    if (isLoading && !hasData) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2));
    }

    if (error != null && !hasData) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: Colors.grey.shade400),
            AppSpacing.sizedBoxMd,
            AppText(
              error,
              style: TextStyles.body(
                context,
              ).copyWith(color: Colors.grey.shade600),
              textAlign: TextAlign.center,
            ),
            AppSpacing.sizedBoxMd,
            ElevatedButton(
              onPressed: () =>
                  widget.provider.fetchFollowersFollowing(widget.userId),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.primary,
                foregroundColor: AppColor.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: AppText(
                TranslationKeys.profileRetry.tr(ref),
                style: TextStyles.button(
                  context,
                ).copyWith(color: AppColor.white),
              ),
            ),
          ],
        ),
      );
    }

    if (users.isEmpty && hasData) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              switch (widget.displayMode) {
                DisplayMode.friends => Icons.group,
                DisplayMode.followers => Icons.people_outline,
                DisplayMode.following => Icons.person_add_outlined,
                DisplayMode.visitors => Icons.visibility,
              },
              size: 64,
              color: Colors.grey.shade300,
            ),
            AppSpacing.sizedBoxMd,
            AppText(
              switch (widget.displayMode) {
                DisplayMode.friends => TranslationKeys.profileNoFriendsYet.tr(
                  ref,
                ),
                DisplayMode.followers =>
                  TranslationKeys.profileNoFollowersYet.tr(ref),
                DisplayMode.following =>
                  TranslationKeys.profileNotFollowingAnyoneYet.tr(ref),
                DisplayMode.visitors => TranslationKeys.profileNoVisitorsYet.tr(
                  ref,
                ),
              },
              style: TextStyles.heading4(
                context,
              ).copyWith(color: Colors.grey.shade500),
            ),
            AppSpacing.sizedBoxSm,
            AppText(
              switch (widget.displayMode) {
                DisplayMode.friends =>
                  TranslationKeys.profileFriendsWillAppearHere.tr(ref),
                DisplayMode.followers =>
                  TranslationKeys.profileFollowersWillAppearHere.tr(ref),
                DisplayMode.following =>
                  TranslationKeys.profileFollowingWillAppearHere.tr(ref),
                DisplayMode.visitors =>
                  TranslationKeys.profileVisitorsWillAppearHere.tr(ref),
              },
              style: TextStyles.body(
                context,
              ).copyWith(color: Colors.grey.shade400),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        await widget.provider.forceRefreshData(widget.userId);
      },
      color: AppColor.primary,
      child: ListView.builder(
        padding: EdgeInsets.zero,
        itemCount: users.length,
        itemBuilder: (context, index) {
          final user = users[index];
          return UserListItem(
            user: user,
            displayMode: widget.displayMode,
            currentUserId: widget.userId,
            provider: widget.provider,
            room: widget.room,
            hostMember: widget.hostMember,
            onShareTap:
                widget.isShareMode &&
                    widget.displayMode == DisplayMode.friends &&
                    user is FollowerUser
                ? () => _showSharePopup(context, user)
                : null,
            onTap: () {
              if (widget.isShareMode &&
                  widget.displayMode == DisplayMode.friends &&
                  user is FollowerUser) {
                _showSharePopup(context, user);
              } else {
                final userId = user is FollowerUser
                    ? user.id
                    : (user as VisitorUser).visitorId;
                context.push(
                  RoutePath.userProfileVisit,
                  extra: {'userId': userId},
                );
              }
            },
          );
        },
      ),
    );
  }
}

/// Individual user item in the followers/following/visitors list

class UserListItem extends ConsumerWidget {
  const UserListItem({
    super.key,
    required this.user,
    required this.onTap,
    required this.displayMode,
    required this.currentUserId,
    required this.provider,
    this.room,
    this.hostMember,
    this.onShareTap,
  });

  final dynamic user;
  final VoidCallback? onTap;
  final DisplayMode displayMode;
  final int currentUserId;
  final FollowersFollowingProvider provider;
  final Room? room;
  final RoomMember? hostMember;
  final VoidCallback? onShareTap;

  bool get isShareMode => room != null && hostMember != null;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isVisitor = user is VisitorUser;

    final username = isVisitor
        ? (user as VisitorUser).username
        : (user as FollowerUser).username;

    final avatarUrl = isVisitor
        ? (user as VisitorUser).avatarUrl
        : (user as FollowerUser).avatarUrl;

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
        ),
        child: Row(
          children: [
            /// Avatar
            Container(
              width: AspectSize.scale(context, 50),
              height: AspectSize.scale(context, 50),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.grey.shade50, width: .5),
                image: avatarUrl.isNotEmpty
                    ? DecorationImage(
                        image: CachedNetworkImageProvider(avatarUrl),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: avatarUrl.isEmpty
                  ? CircleAvatar(
                      backgroundColor: AppColor.primary.withValues(alpha: 0.1),
                      child: Icon(Icons.person, color: AppColor.primary),
                    )
                  : null,
            ),

            AppSpacing.sizedBoxMd,

            /// USER INFO
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    isVisitor ? username : (user as FollowerUser).name,
                    style: TextStyles.body(
                      context,
                    ).copyWith(fontWeight: FontWeight.w600),
                  ),

                  AppSpacing.sizedBoxXs,

                  if (isVisitor) ...[
                    AppText(
                      'Visited ${_formatLastVisited((user as VisitorUser).lastVisited)}',
                    ),
                    AppText('@$username'),
                  ] else ...[
                    AppText('@${(user as FollowerUser).username}'),
                  ],
                ],
              ),
            ),

            /// ACTION BUTTONS
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_shouldShowFollowButton())
                  InkWell(
                    onTap: () => _handleFollowButtonTap(context),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      child: Text(_getFollowButtonText()),
                    ),
                  )
                else if (_shouldShowFriendsChatButton())
                  Row(
                    children: [
                      /// AUDIO
                      InkWell(
                        onTap: () => _startCall(context, ref),
                        child: Container(
                          padding: EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: const [
                              Icon(Icons.call, color: Colors.white, size: 14),
                              SizedBox(width: 4),
                              Text(
                                "Audio",
                                style: TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(width: 6),

                      /// VIDEO
                      InkWell(
                        onTap: () => _startCall(context, ref),
                        child: Container(
                          padding: EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.blue,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: const [
                              Icon(
                                Icons.videocam,
                                color: Colors.white,
                                size: 14,
                              ),
                              SizedBox(width: 4),
                              Text(
                                "Video",
                                style: TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// 🔥 CALL FUNCTION (FIXED)
  Future<void> _startCall(BuildContext context, WidgetRef ref) async {
    final isVideo = ref.read(callTypeProvider);

    final currentUserIdStr = currentUserId.toString();
    final friendIdStr = user.id.toString();

    final roomName = _makeRoomName(currentUserIdStr, friendIdStr);

    final participantName =
        '${currentUserIdStr}_${DateTime.now().millisecondsSinceEpoch}';

    String token;

    try {
      token = LiveKitTokenGenerator.generateToken(
        roomName: roomName,
        participantName: participantName,
        validForHours: 24,
        apiKey: LiveKitConfig.apiKey,
        apiSecret: LiveKitConfig.apiSecret,
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Token error: $e')));
      return;
    }

    if (isVideo) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => VideoCallScreen(
            serverUrl: LiveKitConfig.serverUrl,
            token: token,
            roomName: roomName,
            participantName: participantName,
          ),
        ),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => VideoCallScreen(
            serverUrl: LiveKitConfig.serverUrl,
            token: token,
            roomName: roomName,
            participantName: participantName,
          ),
        ),
      );
    }
  }

  String _makeRoomName(String a, String b) {
    final ids = [a, b]..sort();
    return 'one_to_one_${ids[0]}_${ids[1]}';
  }

  bool _shouldShowFollowButton() {
    return displayMode == DisplayMode.followers &&
        !provider.isCurrentUserFollowing(currentUserId, user.id);
  }

  bool _shouldShowFriendsChatButton() {
    return displayMode == DisplayMode.followers &&
        provider.isCurrentUserFollowing(currentUserId, user.id);
  }

  String _getFollowButtonText() => 'Follow Back';

  void _handleFollowButtonTap(BuildContext context) async {
    await provider.toggleFollow(user.id);
  }

  String _formatLastVisited(String lastVisited) {
    try {
      final dateTime = DateTime.parse(lastVisited);
      final diff = DateTime.now().difference(dateTime);

      if (diff.inMinutes < 1) return 'Just now';
      if (diff.inHours < 1) return '${diff.inMinutes} min ago';
      if (diff.inDays < 1) return '${diff.inHours} hr ago';
      return '${diff.inDays} day ago';
    } catch (e) {
      return 'Recently';
    }
  }
}

// class UserListItem extends StatelessWidget {
//   const UserListItem({
//     required this.user,
//     required this.onTap,
//     required this.displayMode,
//     required this.currentUserId,
//     required this.provider,
//     this.room,
//     this.hostMember,
//     this.onShareTap,
//   });
//
//   final dynamic user; // Can be FollowerUser or VisitorUser
//   final VoidCallback? onTap;
//   final DisplayMode displayMode;
//   final int currentUserId;
//   final FollowersFollowingProvider provider;
//   final Room? room;
//   final RoomMember? hostMember;
//   final VoidCallback? onShareTap;
//
//   bool get isShareMode => room != null && hostMember != null;
//
//   @override
//   Widget build(BuildContext context) {
//     // Handle different user types
//     final isVisitor = user is VisitorUser;
//     final username = isVisitor
//         ? (user as VisitorUser).username
//         : (user as FollowerUser).username;
//     final avatarUrl = isVisitor
//         ? (user as VisitorUser).avatarUrl
//         : (user as FollowerUser).avatarUrl;
//
//     return InkWell(
//       onTap: onTap,
//       child: Container(
//         padding: EdgeInsets.symmetric(
//           horizontal: AppSpacing.md,
//           vertical: AppSpacing.md,
//         ),
//         decoration: BoxDecoration(
//           border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
//         ),
//         child: Row(
//           children: [
//             // Avatar
//             Container(
//               width: AspectSize.scale(context, 50),
//               height: AspectSize.scale(context, 50),
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 border: Border.all(color: Colors.grey.shade50, width: .5),
//                 image: DecorationImage(
//                   image: CachedNetworkImageProvider(avatarUrl),
//                   fit: BoxFit.cover,
//                   onError: (exception, stackTrace) {
//                     // Handle image loading error
//                   },
//                 ),
//               ),
//               child: avatarUrl.isEmpty
//                   ? CircleAvatar(
//                       backgroundColor: AppColor.primary.withValues(alpha: 0.1),
//                       child: Icon(
//                         Icons.person,
//                         color: AppColor.primary,
//                         size: AspectSize.scale(context, 24),
//                       ),
//                     )
//                   : null,
//             ),
//             AppSpacing.sizedBoxMd,
//
//             // User info
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // Name and verification
//                   AppText(
//                     isVisitor ? username : (user as FollowerUser).name,
//                     style: TextStyles.body(context).copyWith(
//                       fontWeight: FontWeight.w600,
//                       color: Colors.black,
//                     ),
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                   AppSpacing.sizedBoxXs,
//                   if (isVisitor) ...[
//                     // For visitors, show last visited time
//                     AppText(
//                       'Visited ${_formatLastVisited((user as VisitorUser).lastVisited)}',
//                       style: TextStyles.caption(context).copyWith(
//                         color: Colors.grey.shade600,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                     AppText(
//                       '@$username',
//                       style: TextStyles.caption(context).copyWith(
//                         color: Colors.grey.shade600,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                   ] else ...[
//                     // For followers/following, show age and gender
//                     Row(
//                       crossAxisAlignment: CrossAxisAlignment.center,
//                       children: [
//                         Container(
//                           padding: EdgeInsets.symmetric(
//                             horizontal: AppSpacing.sm,
//                             vertical: 2,
//                           ),
//                           decoration: BoxDecoration(
//                             color:
//                                 (user as FollowerUser).gender.toLowerCase() ==
//                                     'male'
//                                 ? AppColor.activeBlue.withValues(alpha: 0.1)
//                                 : Colors.pink.withValues(alpha: 0.1),
//                             borderRadius: BorderRadius.circular(12),
//                             border: Border.all(
//                               color:
//                                   (user as FollowerUser).gender.toLowerCase() ==
//                                       'male'
//                                   ? AppColor.activeBlue.withValues(alpha: 0.3)
//                                   : Colors.pink.withValues(alpha: 0.3),
//                               width: 1,
//                             ),
//                           ),
//                           child: AppText(
//                             (user as FollowerUser).gender.toUpperCase(),
//                             style: TextStyles.viewAllBtn(context).copyWith(
//                               color:
//                                   (user as FollowerUser).gender.toLowerCase() ==
//                                       'male'
//                                   ? AppColor.activeBlue
//                                   : Colors.pink,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                         ),
//                         AppSpacing.sizedBoxSm,
//                         Container(
//                           margin: EdgeInsets.symmetric(
//                             horizontal: AppSpacing.xs,
//                           ),
//                           width: 4,
//                           height: 4,
//                           decoration: BoxDecoration(
//                             color: Colors.grey.shade400,
//                             shape: BoxShape.circle,
//                           ),
//                         ),
//                         AppText(
//                           '${(user as FollowerUser).age} years old',
//                           style: TextStyles.caption(
//                             context,
//                           ).copyWith(color: Colors.grey.shade600),
//                         ),
//                       ],
//                     ),
//                     AppText(
//                       '@${(user as FollowerUser).username}',
//                       style: TextStyles.caption(context).copyWith(
//                         color: Colors.grey.shade600,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                   ],
//                 ],
//               ),
//             ),
//
//             // Action buttons row
//             Row(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 // Follow button - conditional based on tab type and relationship
//                 if (_shouldShowFollowButton())
//                   Builder(
//                     builder: (context) => InkWell(
//                       onTap: () => _handleFollowButtonTap(context),
//                       borderRadius: BorderRadius.circular(20),
//                       child: Container(
//                         padding: EdgeInsets.symmetric(
//                           horizontal: AppSpacing.md,
//                           vertical: AppSpacing.xs,
//                         ),
//                         decoration: BoxDecoration(
//                           color: AppColor.primary.withValues(alpha: 0.1),
//                           borderRadius: BorderRadius.circular(20),
//                           border: Border.all(
//                             color: AppColor.primary.withValues(alpha: 0.3),
//                             width: 1,
//                           ),
//                         ),
//                         child: AppText(
//                           _getFollowButtonText(),
//                           style: TextStyles.viewAllBtn(context).copyWith(
//                             color: AppColor.primary,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                       ),
//                     ),
//                   )
//                 else if (_shouldShowFriendsChatButton())
//                   // Followers tab: we followed them back = now friends, show Chat
//                   Consumer(
//                     builder: (context, ref, _) {
//                       final userId = ref.watch(localUserProvider).value!.id;
//                       return InkWell(
//                         onTap: () => _handleChatButtonTap(context, userId),
//                         borderRadius: BorderRadius.circular(20),
//                         child: Container(
//                           padding: EdgeInsets.symmetric(
//                             horizontal: AppSpacing.sm,
//                             vertical: AppSpacing.sm,
//                           ),
//                           decoration: BoxDecoration(
//                             color: AppColor.activeBlue,
//                             borderRadius: BorderRadius.circular(20),
//                             border: Border.all(
//                               color: Colors.grey.withValues(alpha: 0.3),
//                               width: 1,
//                             ),
//                           ),
//                           child: Row(
//                             children: [
//                               /// 📞 AUDIO CALL
//                               InkWell(
//                                 onTap: () =>
//                                     _startCall(context, isVideo: false),
//                                 borderRadius: BorderRadius.circular(20),
//                                 child: Container(
//                                   padding: EdgeInsets.symmetric(
//                                     horizontal: AppSpacing.sm,
//                                     vertical: AppSpacing.sm,
//                                   ),
//                                   decoration: BoxDecoration(
//                                     color: Colors.green,
//                                     borderRadius: BorderRadius.circular(20),
//                                   ),
//                                   child: Row(
//                                     children: [
//                                       Icon(
//                                         Icons.call,
//                                         color: Colors.white,
//                                         size: 15,
//                                       ),
//                                       AppSpacing.sizedBoxSm,
//                                       AppText(
//                                         'Audio',
//                                         style: TextStyles.viewAllBtn(context)
//                                             .copyWith(
//                                               color: Colors.white,
//                                               fontWeight: FontWeight.w600,
//                                             ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                               ),
//
//                               AppSpacing.sizedBoxSm,
//
//                               /// 🎥 VIDEO CALL
//                               InkWell(
//                                 onTap: () => _startCall(context, isVideo: true),
//                                 borderRadius: BorderRadius.circular(20),
//                                 child: Container(
//                                   padding: EdgeInsets.symmetric(
//                                     horizontal: AppSpacing.sm,
//                                     vertical: AppSpacing.sm,
//                                   ),
//                                   decoration: BoxDecoration(
//                                     color: AppColor.activeBlue,
//                                     borderRadius: BorderRadius.circular(20),
//                                   ),
//                                   child: Row(
//                                     children: [
//                                       Icon(
//                                         Icons.videocam,
//                                         color: Colors.white,
//                                         size: 15,
//                                       ),
//                                       AppSpacing.sizedBoxSm,
//                                       AppText(
//                                         'Video',
//                                         style: TextStyles.viewAllBtn(context)
//                                             .copyWith(
//                                               color: Colors.white,
//                                               fontWeight: FontWeight.w600,
//                                             ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                           // Row(
//                           //   children: [
//                           //     Icon(
//                           //       CupertinoIcons.chat_bubble_text,
//                           //       color: Colors.white,
//                           //       size: AspectSize.scale(context, 15),
//                           //     ),
//                           //     AppSpacing.sizedBoxSm,
//                           //     AppText(
//                           //       'Chat',
//                           //       style: TextStyles.viewAllBtn(context).copyWith(
//                           //         color: Colors.white,
//                           //         fontWeight: FontWeight.w600,
//                           //       ),
//                           //     ),
//                           //   ],
//                           // ),
//                         ),
//                       );
//                     },
//                   )
//                 else if (displayMode == DisplayMode.following)
//                   // Show "Following" status for following tab
//                   Container(
//                     padding: EdgeInsets.symmetric(
//                       horizontal: AppSpacing.md,
//                       vertical: AppSpacing.xs,
//                     ),
//                     decoration: BoxDecoration(
//                       color: Colors.grey.withValues(alpha: 0.1),
//                       borderRadius: BorderRadius.circular(20),
//                       border: Border.all(
//                         color: Colors.grey.withValues(alpha: 0.3),
//                         width: 1,
//                       ),
//                     ),
//                     child: AppText(
//                       'Following',
//                       style: TextStyles.viewAllBtn(context).copyWith(
//                         color: Colors.grey.shade600,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   )
//                 else if (displayMode == DisplayMode.friends)
//                   // Share button when in share mode, else Chat button
//                   isShareMode
//                       ? InkWell(
//                           onTap: () => onShareTap?.call(),
//                           borderRadius: BorderRadius.circular(20),
//                           child: Container(
//                             padding: EdgeInsets.symmetric(
//                               horizontal: AppSpacing.sm,
//                               vertical: AppSpacing.sm,
//                             ),
//                             decoration: BoxDecoration(
//                               color: AppColor.gold,
//                               borderRadius: BorderRadius.circular(20),
//                               border: Border.all(
//                                 color: Colors.grey.withValues(alpha: 0.3),
//                                 width: 1,
//                               ),
//                             ),
//                             child: Row(
//                               children: [
//                                 Icon(
//                                   Icons.share,
//                                   color: Colors.white,
//                                   size: AspectSize.scale(context, 15),
//                                 ),
//                                 AppSpacing.sizedBoxSm,
//                                 AppText(
//                                   'Share',
//                                   style: TextStyles.viewAllBtn(context)
//                                       .copyWith(
//                                         color: Colors.white,
//                                         fontWeight: FontWeight.w600,
//                                       ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         )
//                       : Consumer(
//                           builder: (context, ref, _) {
//                             final userId = ref
//                                 .watch(localUserProvider)
//                                 .value!
//                                 .id;
//                             return InkWell(
//                               onTap: () =>
//                                   _handleChatButtonTap(context, userId),
//                               borderRadius: BorderRadius.circular(20),
//                               child: Container(
//                                 padding: EdgeInsets.symmetric(
//                                   horizontal: AppSpacing.sm,
//                                   vertical: AppSpacing.sm,
//                                 ),
//                                 decoration: BoxDecoration(
//                                   color: AppColor.activeBlue,
//                                   borderRadius: BorderRadius.circular(20),
//                                   border: Border.all(
//                                     color: Colors.grey.withValues(alpha: 0.3),
//                                     width: 1,
//                                   ),
//                                 ),
//                                 child: Row(
//                                   children: [
//                                     Icon(
//                                       CupertinoIcons.chat_bubble_text,
//                                       color: Colors.white,
//                                       size: AspectSize.scale(context, 15),
//                                     ),
//                                     AppSpacing.sizedBoxSm,
//                                     AppText(
//                                       'Chat',
//                                       style: TextStyles.viewAllBtn(context)
//                                           .copyWith(
//                                             color: Colors.white,
//                                             fontWeight: FontWeight.w600,
//                                           ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             );
//                           },
//                         ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   // Future<void> _startCall(BuildContext context, {required bool isVideo}) async {
//   //   final currentUserIdStr = currentUserId.toString();
//   //   final friendIdStr = user.id.toString();
//   //
//   //   final roomName = _makeRoomName(currentUserIdStr, friendIdStr);
//   //
//   //   final participantName =
//   //       '${currentUserIdStr}_${DateTime.now().millisecondsSinceEpoch}';
//   //
//   //   String token;
//   //
//   //   try {
//   //     token = LiveKitTokenGenerator.generateToken(
//   //       roomName: roomName,
//   //       participantName: participantName,
//   //       validForHours: 24,
//   //       apiKey: LiveKitConfig.apiKey,
//   //       apiSecret: LiveKitConfig.apiSecret,
//   //     );
//   //   } catch (e) {
//   //     ScaffoldMessenger.of(
//   //       context,
//   //     ).showSnackBar(SnackBar(content: Text('Token error: $e')));
//   //     return;
//   //   }
//   //
//   //   if (isVideo) {
//   //     Navigator.push(
//   //       context,
//   //       MaterialPageRoute(
//   //         builder: (_) => VideoCallScreen(
//   //           serverUrl: LiveKitConfig.serverUrl,
//   //           token: token,
//   //           roomName: roomName,
//   //           participantName: participantName,
//   //         ),
//   //       ),
//   //     );
//   //   } else {
//   //     Navigator.push(
//   //       context,
//   //       MaterialPageRoute(
//   //         builder: (_) => VoiceChatScreen(
//   //           serverUrl: LiveKitConfig.serverUrl,
//   //           token: token,
//   //           roomName: roomName,
//   //           participantName: participantName,
//   //         ),
//   //       ),
//   //     );
//   //   }
//   // }
//
//   Future<void> _startCall(BuildContext context, WidgetRef ref) async {
//     final isVideo = ref.read(callTypeProvider);
//
//     final currentUserIdStr = currentUserId.toString();
//     final friendIdStr = user.id.toString();
//
//     final roomName = _makeRoomName(currentUserIdStr, friendIdStr);
//
//     final participantName =
//         '${currentUserIdStr}_${DateTime.now().millisecondsSinceEpoch}';
//
//     String token;
//
//     try {
//       token = LiveKitTokenGenerator.generateToken(
//         roomName: roomName,
//         participantName: participantName,
//         validForHours: 24,
//         apiKey: LiveKitConfig.apiKey,
//         apiSecret: LiveKitConfig.apiSecret,
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('Token error: $e')));
//       return;
//     }
//
//     if (isVideo) {
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (_) => VideoCallScreen(
//             serverUrl: LiveKitConfig.serverUrl,
//             token: token,
//             roomName: roomName,
//             participantName: participantName,
//           ),
//         ),
//       );
//     } else {
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (_) => VoiceChatScreen(
//             serverUrl: LiveKitConfig.serverUrl,
//             token: token,
//             roomName: roomName,
//             participantName: participantName,
//           ),
//         ),
//       );
//     }
//   }
//
//   String _makeRoomName(String a, String b) {
//     final ids = [a, b]..sort();
//     return 'one_to_one_${ids[0]}_${ids[1]}';
//   }
//
//   /// Determine if follow button should be shown
//   bool _shouldShowFollowButton() {
//     switch (displayMode) {
//       case DisplayMode.friends:
//       case DisplayMode.visitors:
//         // Never show follow button in friends or visitors tab
//         return false;
//
//       case DisplayMode.followers:
//         // In followers tab, show follow button only if current user doesn't follow them back yet
//         return !provider.isCurrentUserFollowing(currentUserId, user.id);
//
//       case DisplayMode.following:
//         // In following tab, don't show follow button (they're already followed)
//         return false;
//     }
//   }
//
//   /// In Followers tab: when we follow them back = mutual follow = friends. Show Chat button.
//   bool _shouldShowFriendsChatButton() {
//     if (displayMode != DisplayMode.followers || user is! FollowerUser) {
//       return false;
//     }
//     return provider.isCurrentUserFollowing(currentUserId, user.id);
//   }
//
//   /// Get the appropriate text for the follow button
//   String _getFollowButtonText() {
//     switch (displayMode) {
//       case DisplayMode.followers:
//         return 'Follow Back';
//       case DisplayMode.following:
//       case DisplayMode.friends:
//       case DisplayMode.visitors:
//         return 'Follow';
//     }
//   }
//
//   /// Handle follow button tap
//   void _handleFollowButtonTap(BuildContext context) async {
//     final scaffoldMessenger = ScaffoldMessenger.of(context);
//     final wasFollowing = provider.isCurrentUserFollowing(
//       currentUserId,
//       user.id,
//     );
//
//     try {
//       // Use toggleFollow which handles both follow/unfollow and refreshes data
//       await provider.toggleFollow(user.id);
//
//       final isNowFollowing = provider.isCurrentUserFollowing(
//         currentUserId,
//         user.id,
//       );
//
//       // Follow back from Followers tab = they become friends
//       final becameFriends =
//           displayMode == DisplayMode.followers &&
//           !wasFollowing &&
//           isNowFollowing;
//
//       scaffoldMessenger.showSnackBar(
//         SnackBar(
//           content: AppText(
//             isNowFollowing
//                 ? (becameFriends
//                       ? '${user.name} is now in your Friends list!'
//                       : 'You are now following ${user.name}!')
//                 : 'You have unfollowed ${user.name}',
//             style: TextStyles.body(context).copyWith(color: AppColor.white),
//           ),
//           backgroundColor: AppColor.primary,
//           duration: const Duration(seconds: 2),
//           action: becameFriends
//               ? SnackBarAction(
//                   label: 'View Friends',
//                   textColor: AppColor.white,
//                   onPressed: () {
//                     context.pushReplacement(
//                       RoutePath.followersFollowingScreen,
//                       extra: {
//                         'userId': currentUserId,
//                         'displayMode': 'friends',
//                       },
//                     );
//                   },
//                 )
//               : null,
//         ),
//       );
//     } catch (e) {
//       scaffoldMessenger.showSnackBar(
//         SnackBar(
//           content: AppText(
//             'Failed to update follow status. Please try again.',
//             style: TextStyles.body(context).copyWith(color: AppColor.white),
//           ),
//           backgroundColor: Colors.red,
//           duration: const Duration(seconds: 3),
//         ),
//       );
//     }
//   }
//
//   /// Handle chat button tap
//   void _handleChatButtonTap(BuildContext context, int userId) {
//     final conversationId = ConversationUtils.generateConversationId(
//       userId,
//       user.id,
//     );
//     context.push(
//       RoutePath.chatDetail,
//       extra: {
//         'conversationId': conversationId,
//         'otherUserId': user.id,
//         'contactName': user.name,
//         'contactAvatarUrl': user.avatarUrl,
//       },
//     );
//   }
//
//   /// Format the last visited timestamp into a readable string
//   String _formatLastVisited(String lastVisited) {
//     try {
//       final dateTime = DateTime.parse(lastVisited);
//       final now = DateTime.now();
//       final difference = now.difference(dateTime);
//
//       if (difference.inDays > 0) {
//         return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
//       } else if (difference.inHours > 0) {
//         return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
//       } else if (difference.inMinutes > 0) {
//         return '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''} ago';
//       } else {
//         return 'Just now';
//       }
//     } catch (e) {
//       return 'Recently';
//     }
//   }
// }

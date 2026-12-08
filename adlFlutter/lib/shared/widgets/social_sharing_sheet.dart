import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_labels.dart';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/assets_const.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/core/utils/social_sharing_option.dart';
import 'package:grandMastii/features/profile/models/follower_user.dart';
import 'package:grandMastii/features/profile/providers/followers_following_provider.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/settings/providers/config_provider.dart';
import 'package:grandMastii/features/voice_party/models/room.dart';
import 'package:grandMastii/features/voice_party/models/room_member.dart';
import 'package:grandMastii/features/voice_party/utils/room_invite_helper.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/bottom_sheet_layout.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class SocialShareSheet extends ConsumerStatefulWidget {
  const SocialShareSheet({super.key, this.room, this.hostMember});

  final Room? room;
  final RoomMember? hostMember;

  @override
  ConsumerState<SocialShareSheet> createState() => _SocialShareSheetState();
}

class _SocialShareSheetState extends ConsumerState<SocialShareSheet> {
  final Set<int> _invitingIds = {};
  final Set<int> _invitedIds = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = ref.read(localUserProvider).value?.id;
      if (userId != null) {
        ref.read(followersFollowingProvider).forceRefreshData(userId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final playStoreUrl = ref.watch(playStoreUrlProvider);
    final userId = ref.watch(localUserProvider).value?.id ?? 0;
    final friendsProvider = ref.watch(followersFollowingProvider);
    final friends = userId > 0 ? friendsProvider.getFriends(userId) : <FollowerUser>[];
    final friendsLoading = userId > 0 && friendsProvider.isLoading(userId);
    final canInvite =
        widget.room != null && widget.hostMember != null && userId > 0;

    return InsetBottomSheetOverlay(
      widget: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                'Invite your friends',
                style: TextStyles.heading4(context),
              ),
              AppSpacing.sizedBoxMd,
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _shareOption(
                      context,
                      icon: Graphics.momentsNetworkImage,
                      color: Colors.blue,
                      label: 'Moments',
                      onTap: () {
                        Navigator.pop(context);
                        _shareRoomToMoments(context, playStoreUrl);
                      },
                    ),
                    _shareOption(
                      context,
                      icon: Graphics.facebookNetworkImage,
                      color: Colors.blue,
                      label: 'Facebook',
                      onTap: () {
                        Navigator.pop(context);
                        _shareRoomToFacebook(context, playStoreUrl);
                      },
                    ),
                    _shareOption(
                      context,
                      icon: Graphics.instagramNetworkImage,
                      color: Colors.purple,
                      label: 'Instagram',
                      onTap: () {
                        Navigator.pop(context);
                        _shareRoomToInstagram(context, playStoreUrl);
                      },
                    ),
                    _shareOption(
                      context,
                      icon: Graphics.whatsappNetworkImage,
                      color: Colors.green,
                      label: 'WhatsApp',
                      onTap: () {
                        Navigator.pop(context);
                        _shareRoomToWhatsApp(context, playStoreUrl);
                      },
                    ),
                  ],
                ),
              ),
              AppSpacing.sizedBoxLg,
              AppText(
                'Friends in app',
                style: TextStyles.body(context).copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColor.bottomNavDarkBg,
                ),
              ),
              AppSpacing.sizedBoxSm,
              if (!canInvite)
                AppText(
                  'Sign in to invite friends from the app.',
                  style: TextStyles.caption(context).copyWith(
                    color: AppColor.textOnWhite.withValues(alpha: 0.6),
                  ),
                )
              else if (friendsLoading && friends.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (friends.isEmpty)
                AppText(
                  'No friends yet. Add friends to invite them quickly.',
                  style: TextStyles.caption(context).copyWith(
                    color: AppColor.textOnWhite.withValues(alpha: 0.6),
                  ),
                )
              else
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.32,
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: friends.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final friend = friends[index];
                      return _friendInviteRow(context, friend, userId);
                    },
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _friendInviteRow(
    BuildContext context,
    FollowerUser friend,
    int userId,
  ) {
    final isInviting = _invitingIds.contains(friend.id);
    final isInvited = _invitedIds.contains(friend.id);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          CachedCircleAvatar(
            imageUrl: friend.avatarUrl,
            radius: AspectSize.scale(context, 20),
          ),
          AppSpacing.sizedBoxMd,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  friend.name,
                  style: TextStyles.body(context).copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColor.bottomNavDarkBg,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (friend.username.isNotEmpty)
                  AppText(
                    '@${friend.username}',
                    style: TextStyles.caption(context).copyWith(
                      color: AppColor.textOnWhite.withValues(alpha: 0.55),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          AppSpacing.sizedBoxSm,
          SizedBox(
            height: 34,
            child: ElevatedButton(
              onPressed: isInviting || isInvited
                  ? null
                  : () => _inviteFriend(context, friend, userId),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.primary,
                disabledBackgroundColor: AppColor.primary.withValues(alpha: 0.3),
                foregroundColor: AppColor.white,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                elevation: 0,
              ),
              child: isInviting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColor.white,
                      ),
                    )
                  : AppText(
                      isInvited ? 'Invited' : 'Invite',
                      style: TextStyles.caption(context).copyWith(
                        color: AppColor.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _inviteFriend(
    BuildContext context,
    FollowerUser friend,
    int userId,
  ) async {
    final room = widget.room;
    final hostMember = widget.hostMember;
    if (room == null || hostMember == null) return;

    setState(() => _invitingIds.add(friend.id));

    final ok = await RoomInviteHelper.sendRoomInviteToFriend(
      ref: ref,
      friend: friend,
      room: room,
      hostMember: hostMember,
      currentUserId: userId,
    );

    if (!mounted) return;

    setState(() {
      _invitingIds.remove(friend.id);
      if (ok) _invitedIds.add(friend.id);
    });

    if (ok) {
      showSuccessMessage(context, 'Invite sent to ${friend.name}');
    } else {
      showErrorMessage(context, 'Failed to invite ${friend.name}');
    }
  }

  Widget _shareOption(
    BuildContext context, {
    required String icon,
    required Color color,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        child: Column(
          children: [
            CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.1),
              radius: AspectSize.scale(context, 25),
              child: icon.startsWith('http')
                  ? CachedCircleAvatar(
                      imageUrl: icon,
                      radius: AspectSize.scale(context, 20),
                    )
                  : ClipOval(
                      child: Image.asset(
                        icon,
                        width: AspectSize.scale(context, 40),
                        height: AspectSize.scale(context, 40),
                        fit: BoxFit.cover,
                      ),
                    ),
            ),
            AppSpacing.sizedBoxXs,
            AppText(
              label,
              style: TextStyles.caption(
                context,
              ).copyWith(color: AppColor.bottomNavDarkBg),
            ),
          ],
        ),
      ),
    );
  }

  void _shareRoomToMoments(BuildContext context, String playStoreUrl) {
    if (widget.room == null || widget.hostMember == null) {
      SocialShareHelper.shareToFacebook(
        playStoreUrl.isNotEmpty ? playStoreUrl : 'https://yourwebsite.com',
      );
      return;
    }

    context.push(
      RoutePath.createPost,
      extra: {
        'room': widget.room,
        'hostMember': widget.hostMember,
        'isRoomShare': true,
      },
    );
  }

  void _shareRoomToFacebook(BuildContext context, String playStoreUrl) {
    final url = playStoreUrl.isNotEmpty
        ? playStoreUrl
        : 'https://www.foundercodes.com/best-grandMastii-mobile-app-devlopment-company-in-Lucknow';
    if (widget.room == null || widget.hostMember == null) {
      SocialShareHelper.shareToFacebook(url);
      return;
    }

    SocialShareHelper.shareToFacebook('$url&room=${widget.room!.roomCode}');
  }

  void _shareRoomToInstagram(BuildContext context, String playStoreUrl) {
    SocialShareHelper.shareToInstagram(
      'android/app/src/main/res/mipmap-hdpi/ic_launcher.png',
    );
  }

  void _shareRoomToWhatsApp(BuildContext context, String playStoreUrl) {
    final appName = Label.appName;
    final url = playStoreUrl.isNotEmpty
        ? playStoreUrl
        : 'https://play.google.com/store/apps/details?id=com.fc.adlVoiceChat&hl=en_IN';
    if (widget.room == null || widget.hostMember == null) {
      SocialShareHelper.shareToWhatsApp(
        "Let's get connected on $appName Download the app here: $url",
      );
      return;
    }

    final roomName =
        widget.room!.title.isNotEmpty ? widget.room!.title : 'Amazing Voice Party';
    final whatsappContent =
        '''
🎉 Join this amazing voice party on $appName

🏠 Room: $roomName
🔑 Code: ${widget.room!.roomCode}
👑 Hosted by: ${widget.hostMember!.name}

The vibes are incredible! Join us for epic conversations and meet awesome people from around the world.

Download $appName: $url

#GrandMastii #VoiceParty #SocialNetworking
'''
            .trim();

    SocialShareHelper.shareToWhatsApp(whatsappContent);
  }
}

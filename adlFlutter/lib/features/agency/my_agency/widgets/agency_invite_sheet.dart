import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/agency/my_agency/models/agency.dart';
import 'package:grandMastii/features/agency/my_agency/utils/agency_invite_helper.dart';
import 'package:grandMastii/features/home/providers/home_socket_provider.dart';
import 'package:grandMastii/features/profile/models/follower_user.dart';
import 'package:grandMastii/features/profile/providers/followers_following_provider.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/bottom_sheet_layout.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';

class AgencyInviteSheet extends ConsumerStatefulWidget {
  const AgencyInviteSheet({super.key, required this.agency});

  final Agency agency;

  @override
  ConsumerState<AgencyInviteSheet> createState() => _AgencyInviteSheetState();
}

class _AgencyInviteSheetState extends ConsumerState<AgencyInviteSheet> {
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
      ref.read(homeSocketControllerProvider.notifier).refreshActiveUsers();
    });
  }

  Future<void> _inviteUser({
    required int recipientId,
    required String recipientName,
    String? recipientAvatar,
  }) async {
    final currentUser = ref.read(localUserProvider).value;
    if (currentUser == null || recipientId <= 0) return;
    if (_invitingIds.contains(recipientId) || _invitedIds.contains(recipientId)) {
      return;
    }

    setState(() => _invitingIds.add(recipientId));
    final ok = await AgencyInviteHelper.sendAgencyInvite(
      ref: ref,
      recipientId: recipientId,
      recipientName: recipientName,
      recipientAvatar: recipientAvatar,
      agency: widget.agency,
      inviterName: currentUser.name ?? currentUser.username ?? 'Host',
      currentUserId: currentUser.id,
    );
    if (!mounted) return;
    setState(() {
      _invitingIds.remove(recipientId);
      if (ok) _invitedIds.add(recipientId);
    });
    if (ok) {
      showSuccessMessage(context, 'Invite sent to $recipientName');
    } else {
      showErrorMessage(context, 'Failed to invite $recipientName');
    }
  }

  @override
  Widget build(BuildContext context) {
    final userId = ref.watch(localUserProvider).value?.id ?? 0;
    final friendsProvider = ref.watch(followersFollowingProvider);
    final friends =
        userId > 0 ? friendsProvider.getFriends(userId) : <FollowerUser>[];
    final friendsLoading = userId > 0 && friendsProvider.isLoading(userId);
    final socketState = ref.watch(homeSocketControllerProvider);
    final activeUsers = socketState.activeUsers
        .where((u) => u.id > 0 && u.id != userId)
        .toList();

    return InsetBottomSheetOverlay(
      widget: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                'Invite to ${widget.agency.agencyName.isNotEmpty ? widget.agency.agencyName : 'agency'}',
                style: TextStyles.heading4(context),
              ),
              AppSpacing.sizedBoxSm,
              AppText(
                'Active users',
                style: TextStyles.body(context).copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              AppSpacing.sizedBoxSm,
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.15,
                child: socketState.isFetchingActiveUsers && activeUsers.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : activeUsers.isEmpty
                        ? Center(
                            child: AppText(
                              'No active users right now',
                              style: TextStyles.caption(context),
                            ),
                          )
                        : ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: activeUsers.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 0),
                            itemBuilder: (context, index) {
                              print('activeUsers: ${activeUsers.length}');
                              final user = activeUsers[index];
                              return _InviteChip(
                                name: user.name,
                                avatarUrl: user.avatarUrl,
                                invited: _invitedIds.contains(user.id),
                                loading: _invitingIds.contains(user.id),
                                onInvite: () => _inviteUser(
                                  recipientId: user.id,
                                  recipientName: user.name,
                                  recipientAvatar: user.avatarUrl,
                                ),
                              );
                            },
                          ),
              ),
              AppSpacing.sizedBoxLg,
              AppText(
                'Friends in app',
                style: TextStyles.body(context).copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              AppSpacing.sizedBoxSm,
              SizedBox(
                height: 220,
                child: friendsLoading && friends.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : friends.isEmpty
                        ? Center(
                            child: AppText(
                              'No friends yet',
                              style: TextStyles.caption(context),
                            ),
                          )
                        : ListView.separated(
                            itemCount: friends.length,
                            separatorBuilder: (_, __) =>
                                const Divider(height: 1),
                            itemBuilder: (context, index) {
                              final friend = friends[index];
                              final invited = _invitedIds.contains(friend.id);
                              final loading = _invitingIds.contains(friend.id);
                              return ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: CachedCircleAvatar(
                                  imageUrl: friend.avatarUrl,
                                  radius: 22,
                                ),
                                title: AppText(
                                  friend.name,
                                  style: TextStyles.body(context),
                                ),
                                trailing: TextButton(
                                  onPressed: invited || loading
                                      ? null
                                      : () => _inviteUser(
                                            recipientId: friend.id,
                                            recipientName: friend.name,
                                            recipientAvatar: friend.avatarUrl,
                                          ),
                                  child: loading
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : Text(invited ? 'Sent' : 'Invite'),
                                ),
                              );
                            },
                          ),
              ),
              AppSpacing.sizedBoxMd,
            ],
          ),
        ),
      ],
    );
  }
}

class _InviteChip extends StatelessWidget {
  const _InviteChip({
    required this.name,
    required this.avatarUrl,
    required this.invited,
    required this.loading,
    required this.onInvite,
  });

  final String name;
  final String? avatarUrl;
  final bool invited;
  final bool loading;
  final VoidCallback onInvite;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 76,
      child: Column(
        children: [
          CachedCircleAvatar(imageUrl: avatarUrl ?? '', radius: 26),
          const SizedBox(height: 6),
          AppText(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            fontSize: 11,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 26,
            child: TextButton(
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                foregroundColor: AppColor.primary,
              ),
              onPressed: invited || loading ? null : onInvite,
              child: loading
                  ? const SizedBox(
                      width: 12,
                      height: 12,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      invited ? 'Sent' : 'Invite',
                      style: const TextStyle(fontSize: 11),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

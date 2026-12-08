import 'package:grandMastii/core/routes/route_config.dart';
import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/assets_const.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/features/applied_effect/providers/applied_effect_provider.dart';
import 'package:grandMastii/features/auth/models/user_data.dart';
import 'package:grandMastii/features/bottom_navigation/controller/bottom_nav_controller.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/social_media/providers/post_interaction_provider.dart';
import 'package:grandMastii/features/voice_party/providers/audio_sharing_provider.dart';
import 'package:grandMastii/features/vip/providers/vip_provider.dart';
import 'package:grandMastii/features/voice_party/view/user_history.dart';
import 'package:grandMastii/generated/assets.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:grandMastii/shared/widgets/confirmation_dialog.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../chat/utils/conversation_utils.dart';
import '../../profile/providers/followers_following_provider.dart';
import '../../profile/models/user_profile_response.dart';
import '../../social_media/providers/visited_user_profile_provider.dart';
import '../models/room_member.dart';
import '../providers/room_minimize_provider.dart';
import '../providers/room_socket_provider.dart';
import '../providers/voice_party_call_provider.dart';
import '../widgets/gift_sheet.dart';

class ViewVisitorProfileAndRespectiveActions extends ConsumerStatefulWidget {
  final int userId;
  final bool isFromVoiceParty;
  final UserData? user;

  const ViewVisitorProfileAndRespectiveActions({
    super.key,
    required this.userId,
    this.isFromVoiceParty = false,
    this.user,
  });

  @override
  ConsumerState<ViewVisitorProfileAndRespectiveActions> createState() =>
      _ViewVisitorProfileAndRespectiveActionsState();
}

class _ViewVisitorProfileAndRespectiveActionsState
    extends ConsumerState<ViewVisitorProfileAndRespectiveActions>
    with SingleTickerProviderStateMixin {
  @override
  void initState() {
    super.initState();
    // Fetch fresh profile so worn frame shows in room bottom sheet (own + others)
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final currentUser = await ref.read(localUserProvider.future);
      final currentUserId = currentUser?.id;
      final isOwnProfile =
          currentUserId != null && currentUserId == widget.userId;
      if (isOwnProfile) {
        try {
          final repo = ref.read(profileRepositoryProvider);
          await repo.fetchAndSaveProfile(
            widget.userId,
            widget.userId,
            forceRefresh: true,
          );
        } catch (_) {}
        if (!mounted) return;
        ref.invalidate(localUserProvider);
        ref.invalidate(appliedFrameForUserProvider);
        ref.invalidate(visitedUserProfileProvider(widget.userId));
        ref.invalidate(visitedUserProfileResponseProvider(widget.userId));
        ref.invalidate(visitedUserStatsProvider(widget.userId));
        await ref.read(localUserProvider.future);
      } else {
        ref.invalidate(visitedUserProfileProvider(widget.userId));
        ref.invalidate(visitedUserProfileResponseProvider(widget.userId));
      }
    });
  }

  void _openChat(UserData? user) {
    if (user == null) return;
    final currentUser = ref.read(localUserProvider).value;
    if (currentUser == null) {
      showErrorMessage(context, 'Please sign in to start a chat');
      return;
    }
    if (currentUser.id == user.id) {
      showErrorMessage(context, 'You cannot chat with yourself');
      return;
    }
    final conversationId = ConversationUtils.generateConversationId(
      currentUser.id,
      user.id,
    );
    context.push(
      RoutePath.chatDetail,
      extra: {
        'conversationId': conversationId,
        'otherUserId': user.id,
        'contactName': user.name ?? user.username ?? 'Unknown',
        'contactAvatarUrl': user.avatarUrl,
      },
    );
  }

  // Widget build(BuildContext context) {
  //   final userAsync = ref.watch(visitedUserProfileProvider(widget.userId));
  //   final profileResponseAsync = ref.watch(
  //     visitedUserProfileResponseProvider(widget.userId),
  //   );
  //
  //   return userAsync.when(
  //     data: (userFromApi) {
  //       // API ka user ya constructor se aaya hua user, jo available ho use lo
  //       final effectiveUser = userFromApi ?? widget.user;
  //
  //       if (effectiveUser == null) {
  //         // Dono jagah se user nahi mila – tab hi error dikhao
  //         return Container(
  //           color: AppColor.white,
  //           child: Center(
  //             child: AppText(
  //               'Unable to load profile',
  //               style: TextStyles.body(context),
  //             ),
  //           ),
  //         );
  //       }
  //
  //       return _buildLoadedView(effectiveUser, profileResponseAsync);
  //     },
  //     loading: () => const Center(child: CircularProgressIndicator()),
  //     error: (error, _) {
  //       // Error me bhi constructor se aaya user use karne ki koshish karo
  //       final effectiveUser = widget.user;
  //       if (effectiveUser != null) {
  //         return _buildLoadedView(effectiveUser, profileResponseAsync);
  //       }
  //
  //       return Container(
  //         color: AppColor.white,
  //         child: Center(
  //           child: AppText(
  //             'Unable to load profile',
  //             style: TextStyles.body(context),
  //           ),
  //         ),
  //       );
  //     },
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    final currentUserAsync = ref.watch(localUserProvider);
    final currentUserId = currentUserAsync.whenOrNull(data: (u) => u?.id);
    final isOwnProfile =
        currentUserId != null && widget.userId == currentUserId;

    // For own profile: use localUserProvider (has latest worn frame from local DB)
    // For others: use visitedUserProfileProvider (API data)
    final userAsync = isOwnProfile
        ? currentUserAsync
        : ref.watch(visitedUserProfileProvider(widget.userId));

    final profileResponseAsync = ref.watch(
      visitedUserProfileResponseProvider(widget.userId),
    );

    return userAsync.when(
      data: (user) {
        if (user == null) {
          return const Center(
            child: CircularProgressIndicator(), // ✅ instead of error
          );
        }
        return _buildLoadedView(user, profileResponseAsync);
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(
        child: AppText(
          'Failed to load profile',
          style: TextStyles.body(context),
        ),
      ),
    );
  }

  Widget _buildLoadedView(
    UserData? user,
    AsyncValue<dynamic> profileResponseAsync,
  ) {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsetsGeometry.only(bottom: AppSpacing.bottomPad(context)),
      child: Stack(
        children: [
          Container(
            alignment: Alignment.topRight,
            height: ScreenSize.height / 2,
            decoration: BoxDecoration(color: Colors.transparent),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  top: -40,
                  right: ScreenSize.width / 8,
                  child: Image.asset(_getGenderIcon(user?.gender), scale: 1.7),
                ),
              ],
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(height: ScreenSize.height / 3.5),
              _buildProfileHeader(
                theme,
                user,
                widget.userId,
                profileResponseAsync.hasValue
                    ? profileResponseAsync.value
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _navigateToProfile() {
    if (!widget.isFromVoiceParty) return;
    GoRouter.of(
      context,
    ).push(RoutePath.userProfileVisit, extra: {'userId': widget.userId});
    if (context.mounted) Navigator.pop(context);
  }

  Widget _buildProfileHeader(
    ThemeData theme,
    UserData? user,
    int userId,
    dynamic profileResponse,
  ) {
    return GestureDetector(
      onTap: widget.isFromVoiceParty ? _navigateToProfile : null,
      behavior: HitTestBehavior.opaque,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              children: [
                SizedBox(height: ScreenSize.height / 12),
                if (profileResponse != null &&
                    profileResponse.userSpecis != null &&
                    profileResponse.userSpecis!['about_me'] != null &&
                    (profileResponse.userSpecis!['about_me'] as String)
                        .isNotEmpty)
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.md,
                    ),
                    decoration: BoxDecoration(
                      color: AppColor.white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26.withValues(alpha: .05),
                          blurRadius: 10,
                          offset: Offset(0, 0),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          'About',
                          style: TextStyles.heading4(
                            context,
                          ).copyWith(color: Colors.black),
                        ),
                        AppSpacing.sizedBoxXs,
                        AppText(
                          profileResponse.userSpecis!['about_me'] as String,
                          style: TextStyles.body(context).copyWith(
                            color: Colors.grey.shade700,
                            height: 1.5,
                            fontSize: AspectSize.scale(context, 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (profileResponse != null &&
                    profileResponse.userSpecis != null &&
                    profileResponse.userSpecis!['about_me'] != null &&
                    (profileResponse.userSpecis!['about_me'] as String)
                        .isNotEmpty)
                  AppSpacing.sizedBoxSm,
                Container(
                  // padding: EdgeInsets.symmetric(
                  //   horizontal: AppSpacing.md,
                  //   vertical: AppSpacing.md,
                  // ),
                  decoration: BoxDecoration(
                    color: AppColor.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26.withValues(alpha: .05),
                        blurRadius: 10,
                        offset: Offset(0, 0),
                      ),
                    ],
                  ),
                  child: Consumer(
                    builder: (context, ref, child) {
                      final statsAsync = ref.watch(
                        visitedUserStatsProvider(userId),
                      );
                      return statsAsync.when(
                        data: (stats) => Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            infoCountTile(
                              stats['following']?.toString() ?? '0',
                              'Following',
                            ),
                            infoCountTile(
                              stats['followers']?.toString() ?? '0',
                              'Followers',
                            ),
                            infoCountTile(
                              '0',
                              'Visitors',
                            ), // Visitors not in API yet
                          ],
                        ),
                        loading: () => Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            infoCountTile('--', 'Following'),
                            infoCountTile('--', 'Followers'),
                            infoCountTile('0', 'Visitors'),
                          ],
                        ),
                        error: (_, __) => Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            infoCountTile('0', 'Following'),
                            infoCountTile('0', 'Followers'),
                            infoCountTile('0', 'Visitors'),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                AppSpacing.sizedBoxSm,
                _buildIdentityHighlights(user, profileResponse),
                AppSpacing.sizedBoxSm,
                _buildFamilyCard(profileResponse),
                AppSpacing.sizedBoxSm,
                _buildGiftAndMedalCard(profileResponse),
                AppSpacing.sizedBoxMd,
                if (widget.isFromVoiceParty)
                  _buildVoicePartyActions(userId, user),
                AppSpacing.sizedBoxMd,
              ],
            ),
          ),
          Positioned(
            top: -ScreenSize.height / 8,
            left: AppSpacing.md,
            right: AppSpacing.md,
            child: Center(
              child: GestureDetector(
                onTap: widget.isFromVoiceParty ? _navigateToProfile : null,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  width: ScreenSize.width,
                  height: ScreenSize.height / 5.2,
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: AppColor.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26.withValues(alpha: .05),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      Positioned(
                        top: -50,
                        child: Column(
                          children: [
                            _buildAvatarWithFrame(
                              user,
                              profileResponse,
                              ScreenSize.width / 4.5,
                            ),
                            AppSpacing.sizedBoxXl,
                            Column(
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    AppText(
                                      user?.name ?? user?.username ?? 'Guest',
                                      style: TextStyles.heading4(context),
                                    ),
                                    AppSpacing.sizedBoxXs,
                                    Icon(
                                      CupertinoIcons.check_mark_circled_solid,
                                      color: AppColor.activeBlue,
                                      size: AspectSize.scale(context, 18),
                                    ),
                                  ],
                                ),
                                // Center(
                                //   child: SizedBox(
                                //     width:
                                //         MediaQuery.of(context).size.width *
                                //         0.5, // 👈 width control
                                //     child: Wrap(
                                //       alignment: WrapAlignment.center,
                                //       spacing: AppSpacing.xs,
                                //       runSpacing: AppSpacing.xs,
                                //       children: (profileResponse?.tags ?? [])
                                //           .where(
                                //             (t) =>
                                //                 t.isDeleted != 1 &&
                                //                 t.icon != null &&
                                //                 t.icon!.trim().isNotEmpty,
                                //           )
                                //           .map<Widget>((t) {
                                //             return ClipRRect(
                                //               borderRadius:
                                //                   BorderRadius.circular(6),
                                //               child: SizedBox(
                                //                 height: 30,
                                //                 child: CachedImage(
                                //                   imageUrl: t.icon!.trim(),
                                //                   fit: BoxFit.cover,
                                //                 ),
                                //               ),
                                //             );
                                //           })
                                //           .toList(),
                                //     ),
                                //   ),
                                // ),
                              ],
                            ),
                            // AppSpacing.sizedBoxXs,
                            SizedBox(
                              width: ScreenSize.width / 1.2,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        padding: EdgeInsetsGeometry.only(
                                          left: 2,
                                          right: 5,
                                          top: 1,
                                          bottom: 1,
                                        ),

                                        decoration: BoxDecoration(
                                          color: AppColor.activeBlue,
                                          borderRadius: BorderRadius.circular(
                                            30,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              _getGenderIconData(user?.gender),
                                              color: AppColor.white,
                                              size: AspectSize.scale(
                                                context,
                                                14,
                                              ),
                                            ),
                                            AppSpacing.sizedBoxXs,
                                            AppText(
                                              user?.age ?? '--',
                                              style: TextStyles.caption(context)
                                                  .copyWith(
                                                    color: AppColor.white,
                                                  )
                                                  .copyWith(
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      AppSpacing.sizedBoxMd,
                                      Row(
                                        children: [
                                          AppText(
                                            'ID: ${user?.id ?? '--'}',
                                            style: TextStyles.caption(context)
                                                .copyWith(
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                          Padding(
                                            padding: EdgeInsetsGeometry.only(
                                              left: 3,
                                              right: 3,
                                              top: 5,
                                              bottom: 3,
                                            ),
                                            child: Icon(
                                              Icons.copy,
                                              color: Colors.grey,
                                              size: AspectSize.scale(
                                                context,
                                                12,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),

                                  AppSpacing.sizedBoxSm,
                                ],
                              ),
                            ),
                            AppSpacing.sizedBoxXs,
                          ],
                        ),
                      ),

                      Builder(
                        builder: (context) {
                          final currentUserAsync = ref.watch(localUserProvider);
                          final currentUserId = currentUserAsync.whenOrNull(
                            data: (u) => u?.id,
                          );
                          final isOwnProfile =
                              currentUserId != null &&
                              widget.userId == currentUserId;
                          if (!isOwnProfile) {
                            return const SizedBox.shrink();
                          }
                          return Positioned(
                            bottom: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: () {
                                Navigator.pop(context);
                                showModalBottomSheet(
                                  context: context,
                                  builder: (context) =>
                                      UserHistoryOptionsSheet(),
                                );
                              },
                              child: Container(
                                // height: 50,
                                alignment: Alignment.center,
                                // width: ScreenSize.width / 5,
                                padding: EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm,
                                  vertical: AppSpacing.sm,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: const Color.fromARGB(
                                      255,
                                      0,
                                      0,
                                      0,
                                    ).withValues(alpha: 0.5),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.history,
                                      color: AppColor.activeBlue,
                                      size: AspectSize.scale(context, 14),
                                    ),
                                    AppSpacing.sizedBoxXs,
                                    AppText(
                                      'User History',
                                      style: TextStyles.caption(
                                        context,
                                      ).copyWith(color: AppColor.activeBlue),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIdentityHighlights(UserData? user, dynamic profileResponse) {
    final giftSummaries =
        (profileResponse?.giftTransactionSummaries
            as List<GiftTransactionSummary>?) ??
        const <GiftTransactionSummary>[];
    final totalGiftDiamonds = giftSummaries.fold<int>(
      0,
      (sum, s) => sum + s.totalDiamonds,
    );
    final contribution = _extractIntMetric(profileResponse, const [
      'contribution',
      'total_contribution',
      'wealth',
      'wealth_score',
    ]);
    final charisma = _extractIntMetric(profileResponse, const [
      'chrisma_score',
      'charisma',
      'charisma_score',
      'charm',
      'total_charisma',
    ]);
    final vipLevel = user?.vipLevelId ??
        profileResponse?.profileData?.vipLevelId ??
        profileResponse?.vipLevel?.id ??
        0;
    final contributionValue = totalGiftDiamonds > 0
        ? totalGiftDiamonds
        : contribution;
    final charismaValue = charisma;
    //  totalGiftCount > 0
    //     ? totalGiftCount
    //     : (charisma + gifting);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black26.withValues(alpha: .05),
            blurRadius: 10,
            offset: const Offset(0, 0),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _metricCard(
              icon: Icons.workspace_premium_rounded,
              title: 'VIP level',
              // value: vipLevel > 0 ? 'vip.$vipLevel' : 'vip.--',
              value: vipLevel.toString(),
              bg: const Color(0xFFFFF1F1),
              valueColor: const Color(0xFFDB3A34),
              trailing: _buildVipBadge(vipLevel),
            ),
          ),
          AppSpacing.sizedBoxXs,
          Expanded(
            child: _metricCard(
              icon: Icons.emoji_events_rounded,
              title: 'Contribution',
              value: _formatCompactNumber(contributionValue),
              bg: const Color(0xFFEFFFF5),
              valueColor: const Color(0xFF048A5A),
            ),
          ),
          AppSpacing.sizedBoxXs,
          Expanded(
            child: _metricCard(
              icon: Icons.auto_awesome_rounded,
              title: 'Charisma',
              value: _formatCompactNumber(charismaValue),
              bg: const Color(0xFFFFF8E8),
              valueColor: const Color(0xFFC87400),
            ),
          ),
        ],
      ),
    );
  }

  Widget _metricCard({
    required IconData icon,
    required String title,
    required String value,
    required Color bg,
    required Color valueColor,
    Widget? trailing,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: valueColor),
              const SizedBox(width: 4),
              Expanded(
                child: AppText(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.caption(
                    context,
                  ).copyWith(color: Colors.black87, fontSize: 10),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              Expanded(
                child: AppText(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.body(
                    context,
                  ).copyWith(fontWeight: FontWeight.w700, color: valueColor),
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 4), trailing],
            ],
          ),
        ],
      ),
    );
  }

  Widget? _buildVipBadge(int vipLevelId) {
    if (vipLevelId <= 0) return null;
    final level = ref.read(vipProvider).getVIPLevelById(vipLevelId);
    final tagUrl = level?.levelImage;
    if (tagUrl == null || tagUrl.trim().isEmpty) return null;
    return CachedImage(
      imageUrl: tagUrl,
      width: 26,
      height: 18,
      fit: BoxFit.contain,
    );
  }

  Widget _buildFamilyCard(dynamic profileResponse) {
    final family = profileResponse?.familyDetails;
    final familyTag = _getFamilyTag(profileResponse);
    if (family == null && (familyTag == null || familyTag.isEmpty)) {
      return const SizedBox.shrink();
    }

    return GestureDetector(
      onTap: () {
        if (family != null) {
          context.push(
            RoutePath.familyDetailScreen,
            extra: {...family.toFamilyJson(), 'is_own_family': false},
          );
        } else {
          context.push(RoutePath.familyScreen);
        }
      },
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          image: DecorationImage(
            image: AssetImage(Assets.assets.images.userProfile.familyCon.path),
            fit: BoxFit.fill,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.25),
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
                child: ClipOval(
                  child:
                      (family?.ownerAvatar != null &&
                          family.ownerAvatar!.toString().trim().isNotEmpty)
                      ? CachedImage(
                          imageUrl: family.ownerAvatar!.toString().trim(),
                          width: 40,
                          height: 40,
                          fit: BoxFit.contain,
                        )
                      : Icon(Icons.groups, color: Colors.white, size: 22),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      family?.familyName?.toString() ??
                          familyTag ??
                          'My Family',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                    const SizedBox(height: 2),
                    AppText(
                      family?.ownerName != null
                          ? 'Owner: ${family.ownerName}'
                          : (familyTag ?? 'Family member'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  ],
                ),
              ),
              if (family?.membersCount != null && family?.maxMembers != null)
                AppText(
                  '${family.membersCount}/${family.maxMembers}',
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGiftAndMedalCard(dynamic profileResponse) {
    final gifts = profileResponse?.purchasedGifts ?? [];
    final giftSummaries =
        (profileResponse?.giftTransactionSummaries
            as List<GiftTransactionSummary>?) ??
        const <GiftTransactionSummary>[];
    final medals = profileResponse?.medals ?? [];
    final tags = profileResponse?.tags ?? [];
    final activeMedals = medals
        .where((m) => (m.icon?.toString().trim() ?? '').isNotEmpty)
        .toList();
    final activeTags = tags
        .where(
          (t) =>
              (t.isDeleted != 1) &&
              (t.icon?.toString().trim().isNotEmpty ?? false),
        )
        .toList();

    if (gifts.isEmpty && activeMedals.isEmpty && activeTags.isEmpty) {
      return const SizedBox.shrink();
    }

    final giftCountText = giftSummaries.isNotEmpty
        ? giftSummaries.fold<int>(0, (sum, s) => sum + s.totalGifts).toString()
        : gifts.length.toString();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (gifts.isNotEmpty) ...[
          _buildCompactInfoRow(
            title: 'Gift Wall',
            trailingLabel: '($giftCountText)',
            items: List<Widget>.generate(
              gifts.length > 4 ? 4 : gifts.length,
              (i) => ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: CachedImage(
                  imageUrl: gifts[i].thumbnailImage.toString(),
                  width: 24,
                  height: 24,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          AppSpacing.sizedBoxXs,
        ],
        if (activeTags.isNotEmpty) ...[
          _buildCompactInfoRow(
            title: 'Tags',
            trailingLabel: '(${activeTags.length})',
            items: List<Widget>.generate(
              activeTags.length > 4 ? 4 : activeTags.length,
              (i) => CachedImage(
                imageUrl: activeTags[i].icon.toString().trim(),
                width: 52,
                height: 22,
                fit: BoxFit.contain,
              ),
            ),
          ),
          AppSpacing.sizedBoxXs,
        ],
        if (activeMedals.isNotEmpty) ...[
          _buildCompactInfoRow(
            title: 'Medals',
            trailingLabel: '(${activeMedals.length})',
            items: List<Widget>.generate(
              activeMedals.length > 4 ? 4 : activeMedals.length,
              (i) => CachedImage(
                imageUrl: activeMedals[i].icon.toString(),
                width: 24,
                height: 24,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildCompactInfoRow({
    required String title,
    required String trailingLabel,
    required List<Widget> items,
  }) {
    return Row(
      children: [
        SizedBox(
          width: 90,
          child: AppText(
            title,
            style: TextStyles.body(
              context,
            ).copyWith(fontWeight: FontWeight.w700, color: Colors.black87),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            reverse: true,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                AppText(
                  trailingLabel,
                  style: TextStyles.caption(
                    context,
                  ).copyWith(color: Colors.grey.shade600),
                ),
                const SizedBox(width: 6),
                ...items
                    .expand<Widget>((w) => [w, const SizedBox(width: 6)])
                    .toList(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  int _extractIntMetric(dynamic profileResponse, List<String> keys) {
    int parseInt(dynamic value) {
      if (value is int) return value;
      if (value is num) return value.toInt();
      return int.tryParse(value?.toString() ?? '') ?? 0;
    }

    final specis = profileResponse?.userSpecis;
    if (specis is Map<String, dynamic>) {
      for (final key in keys) {
        if (specis.containsKey(key)) {
          return parseInt(specis[key]);
        }
      }
    }
    final raw = profileResponse?.toJson?.call();
    if (raw is Map<String, dynamic>) {
      for (final key in keys) {
        if (raw.containsKey(key)) {
          return parseInt(raw[key]);
        }
      }
    }
    return 0;
  }

  String _formatCompactNumber(int value) {
    if (value >= 1000000) {
      final inMillions = value / 1000000;
      final formatted = inMillions.toStringAsFixed(inMillions >= 10 ? 0 : 1);
      return '${_trimTrailingZero(formatted)}M';
    }
    if (value >= 1000) {
      final inThousands = value / 1000;
      final formatted = inThousands.toStringAsFixed(inThousands >= 100 ? 0 : 1);
      return '${_trimTrailingZero(formatted)}K';
    }
    return value.toString();
  }

  String _trimTrailingZero(String value) {
    return value.endsWith('.0') ? value.substring(0, value.length - 2) : value;
  }

  String? _getFamilyTag(dynamic profileResponse) {
    if (profileResponse == null) return null;
    final d = profileResponse.familyDetails?.familyTag?.toString().trim();
    if (d != null && d.isNotEmpty) return d;
    final my = profileResponse.myFamilyDetails;
    if (my is Map) {
      final str = (my['family_tag'] ?? my['familyTag'] ?? my['description'])
          ?.toString()
          .trim();
      if (str != null && str.isNotEmpty) return str;
    }
    return null;
  }

  /// Icon-based action button with label below icon
  Widget iconActionButton({
    required IconData icon,
    required String label,
    required Color color,
    VoidCallback? onTap,
    double? size,
    bool expand = true,
  }) {
    final buttonSize = size ?? AspectSize.scale(context, 48);
    final buttonWidget = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(buttonSize / 2),
            child: Container(
              width: buttonSize,
              height: buttonSize,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(icon, color: AppColor.white, size: buttonSize * 0.45),
            ),
          ),
        ),
        AppSpacing.sizedBoxXs,
        AppText(
          label,
          maxLines: 1,
          textAlign: TextAlign.center,
          style: TextStyles.caption2(
            context,
          ).copyWith(color: Colors.grey.shade700, fontWeight: FontWeight.w500),
        ),
      ],
    );

    return expand ? Expanded(child: buttonWidget) : buttonWidget;
  }

  Widget _buildFollowIconButton(int userId, dynamic profileResponse) {
    // Check if viewing own profile
    final currentUserAsync = ref.watch(localUserProvider);
    final currentUser = currentUserAsync.value;

    if (currentUser == null || currentUser.id == userId) {
      // Don't show follow button for own profile - show "You" indicator
      return iconActionButton(
        icon: Icons.person,
        label: 'You',
        color: AppColor.primary,
      );
    }

    final isFollowing = profileResponse?.isFollowing ?? false;
    return iconActionButton(
      icon: isFollowing ? Icons.person_remove : Icons.person_add,
      label: isFollowing ? 'Unfollow' : 'Follow',
      color: isFollowing ? Colors.grey.shade600 : AppColor.primary,
      onTap: () =>
          _showFollowBottomSheet(context, isCurrentlyFollowing: isFollowing),
    );
  }

  Widget _buildVoicePartyActions(int userId, UserData? user) {
    final roomSocketState = ref.watch(roomSocketProvider);
    final roomState = roomSocketState.roomState;
    final currentUserId = roomState.currentUserId;
    final isHost = roomState.room?.hostId == currentUserId;
    final isHostOrAdmin = roomState.isCurrentUserHostOrAdmin();
    final currentUserAsync = ref.watch(localUserProvider);
    final currentUser = currentUserAsync.value;
    final isOwnProfile = currentUser?.id == userId;
    final profileResponseAsync = ref.watch(
      visitedUserProfileResponseProvider(userId),
    );

    // Get current user's member info for own profile actions
    RoomMember? currentUserMember;
    try {
      currentUserMember = roomState.members.firstWhere(
        (m) => m.userId == currentUserId && m.leftAt == null,
      );
    } catch (e) {
      // Current user member not found
    }

    // Get target user's member info for other profile actions
    RoomMember? targetMember;
    try {
      targetMember = roomState.members.firstWhere(
        (m) => m.userId == userId && m.leftAt == null,
      );
    } catch (e) {
      // Member not found
    }

    final isTargetUserMuted = targetMember != null && !targetMember.isOnMic;
    final isCurrentUserMuted =
        currentUserMember != null && !currentUserMember.isOnMic;
    final hasCurrentUserMicPosition =
        currentUserMember != null && currentUserMember.micPosition != null;
    final callController = ref.read(voicePartyCallProvider.notifier);
    // Admin viewing own profile: leave mic, end party, minimize room
    if (isOwnProfile && isHost) {
      return Row(
        children: [
          if (hasCurrentUserMicPosition)
            iconActionButton(
              icon: Icons.mic_off,
              label: 'Leave Mic',
              color: Colors.orange,
              onTap: () => _handleLeaveMic(),
            ),
          iconActionButton(
            icon: isCurrentUserMuted ? Icons.mic : Icons.mic_off,
            label: isCurrentUserMuted ? 'Unmute' : 'Mute',
            color: isCurrentUserMuted ? Colors.grey : Colors.red,
            onTap: () => callController.toggleMute(),
          ),
          iconActionButton(
            icon: Icons.minimize,
            label: 'Minimize',
            color: Colors.grey.shade600,
            onTap: () => _handleMinimizeRoom(),
          ),
        ],
      );
    }

    // Participant viewing own profile: leave mic, leave room, minimize room
    if (isOwnProfile && !isHost) {
      return Row(
        children: [
          if (hasCurrentUserMicPosition)
            iconActionButton(
              icon: Icons.mic_off,
              label: 'Leave Mic',
              color: Colors.orange,
              onTap: () => _handleLeaveMic(),
            ),
          iconActionButton(
            icon: Icons.exit_to_app,
            label: 'Leave Room',
            color: Colors.red,
            onTap: () => _handleLeaveRoom(),
          ),
          iconActionButton(
            icon: Icons.minimize,
            label: 'Minimize',
            color: Colors.grey.shade600,
            onTap: () => _handleMinimizeRoom(),
          ),
          iconActionButton(
            icon: isCurrentUserMuted ? Icons.mic : Icons.mic_off,
            label: isCurrentUserMuted ? 'Unmute' : 'Mute',
            color: isCurrentUserMuted ? Colors.grey : Colors.red,
            onTap: () => callController.toggleMute(),
          ),
        ],
      );
    }

    // Admin viewing other profile: all existing actions (follow, chat, send gift, kick, mute/unmute)
    if (!isOwnProfile) {
      return Column(
        children: [
          // Social actions row - use available space
          Row(
            children: [
              _buildFollowIconButton(
                userId,
                profileResponseAsync.hasValue
                    ? profileResponseAsync.value
                    : null,
              ),
              iconActionButton(
                icon: CupertinoIcons.chat_bubble_text_fill,
                label: 'Chat',
                color: AppColor.activeBlue,
                onTap: () => _openChat(user),
              ),
              // iconActionButton(
              //   icon: isCurrentUserMuted ? Icons.mic : Icons.mic_off,
              //   label: isCurrentUserMuted ? 'Unmute' : 'Mute',
              //   color: isCurrentUserMuted ? Colors.green : Colors.orange,
              //   onTap: () => callController.toggleMute(),
              // ),
              iconActionButton(
                icon: CupertinoIcons.gift_fill,
                label: 'Gift',
                color: Colors.deepOrange,
                onTap: () {
                  // Open gift sheet with receiverId for direct sending
                  showModalBottomSheet(
                    context: context,
                    backgroundColor: Colors.transparent,
                    isScrollControlled: true,
                    constraints: BoxConstraints(
                      maxHeight: ScreenSize.height / 2,
                    ),
                    builder: (_) => GiftSheet(receiverId: userId),
                  );
                },
              ),
            ],
          ),
          // Host/admin actions row (kick, take seat, mute, remove, block)
          // Admin cannot act on the host - only host can perform these on anyone
          if (isHostOrAdmin && targetMember != null) ...[
            Builder(
              builder: (context) {
                final isTargetHost = roomState.isMemberHost(targetMember!);
                final adminCannotActOnHost = !isHost && isTargetHost;
                if (adminCannotActOnHost) {
                  return const SizedBox.shrink();
                }
                final canBlockTarget = roomState.canCurrentUserBlock(userId);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppSpacing.sizedBoxMd,
                    Row(
                      children: [
                        iconActionButton(
                            icon: Icons.person_remove_alt_1,
                            label: 'Kick',
                            color: Colors.red,
                            onTap: () => _showKickUserDialog(userId),
                          ),
                        // Show "Take Seat" if user is not on a seat, otherwise show mute/unmute
                        targetMember.micPosition == null
                            ? iconActionButton(
                                icon: Icons.mic,
                                label: 'Take Seat',
                                color: AppColor.primary,
                                onTap: () => _handleRequestMic(userId),
                              )
                            : iconActionButton(
                                icon: isTargetUserMuted
                                    ? Icons.mic
                                    : Icons.mic_off,
                                label: isTargetUserMuted ? 'Unmute' : 'Mute',
                                color: isTargetUserMuted
                                    ? Colors.green
                                    : Colors.orange,
                                onTap: () =>
                                    _handleMuteUser(userId, !isTargetUserMuted),
                              ),
                        // Show "Remove from Seat" button when user is on a seat
                        if (targetMember.micPosition != null)
                          iconActionButton(
                            icon: Icons.event_seat_outlined,
                            label: 'Remove',
                            color: Colors.orange,
                            onTap: () => _handleRemoveFromSeat(userId),
                          ),
                        if (canBlockTarget)
                          iconActionButton(
                            icon: Icons.block,
                            label: 'Block',
                            color: Colors.red.shade700,
                            onTap: () => _showBlockUserDialog(userId),
                          ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ],

          // Assign / Remove admin and host (host only)
          if (isHost && !isOwnProfile && targetMember != null) ...[
            Builder(
              builder: (context) {
                final adminButtons = _buildAssignRemoveAdminButtons(
                  roomState: roomState,
                  targetMember: targetMember!,
                  userId: userId,
                );
                final hostButtons = _buildAssignRemoveHostButtons(
                  roomState: roomState,
                  targetMember: targetMember,
                  userId: userId,
                );

                final allButtons = [...hostButtons, ...adminButtons];
                if (allButtons.isEmpty) return const SizedBox.shrink();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppSpacing.sizedBoxMd,
                    Wrap(
                      spacing: AppSpacing
                          .sm, // Increased spacing between Host and Admin buttons
                      runSpacing: AppSpacing.md, // Spacing between rows
                      children: allButtons,
                    ),
                  ],
                );
              },
            ),
          ],
        ],
      );
    }

    // Fallback: should not reach here, but return empty if needed
    return const SizedBox.shrink();
  }

  static const int _maxAdmins = 2;

  List<Widget> _buildAssignRemoveAdminButtons({
    required dynamic roomState,
    required RoomMember targetMember,
    required int userId,
  }) {
    final hostId = roomState.room?.hostId;
    final adminCount = roomState.members
        .where(
          (m) =>
              m.leftAt == null &&
              (hostId == null || m.userId != hostId) &&
              m.role.toLowerCase() == 'admin',
        )
        .length;
    final isTargetAdmin = targetMember.role.toLowerCase() == 'admin';
    final canAssignAdmin = !isTargetAdmin && adminCount < _maxAdmins;
    final canRemoveAdmin = isTargetAdmin;

    final list = <Widget>[];
    if (canAssignAdmin) {
      list.add(
        iconActionButton(
          icon: Icons.admin_panel_settings,
          label: 'Assign Admin',
          color: AppColor.primary,
          onTap: () => _handleUpdateRole(userId, 'admin'),
          expand: false,
        ),
      );
    }
    if (canRemoveAdmin) {
      list.add(
        iconActionButton(
          icon: Icons.admin_panel_settings_outlined,
          label: 'Remove Admin',
          color: Colors.orange,
          onTap: () => _handleUpdateRole(userId, 'listener'),
          expand: false,
        ),
      );
    }
    return list;
  }

  List<Widget> _buildAssignRemoveHostButtons({
    required dynamic roomState,
    required RoomMember targetMember,
    required int userId,
  }) {
    final isTargetHost = roomState.isMemberHost(targetMember);
    final canAssignHost =
        !isTargetHost; // Can assign host to anyone who isn't already host

    final list = <Widget>[];
    if (canAssignHost) {
      list.add(
        iconActionButton(
          icon: Icons.person_pin,
          label: 'Assign Host',
          color: Colors.purple,
          onTap: () => _handleAssignHost(userId),
          expand: false,
        ),
      );
    }
    if (isTargetHost) {
      list.add(
        iconActionButton(
          icon: Icons.person_pin_outlined,
          label: 'Remove Host',
          color: Colors.orange,
          onTap: () => _handleRemoveHost(userId),
          expand: false,
        ),
      );
    }
    return list;
  }

  Future<void> _handleUpdateRole(int targetUserId, String role) async {
    bool success = false;
    String successMessage = '';
    String errorMessage = 'Failed to update role';

    switch (role.toLowerCase()) {
      case 'admin':
        success = await ref
            .read(roomSocketProvider.notifier)
            .updateAdminRole(targetUserId: targetUserId, makeAdmin: true);
        successMessage = 'Admin assigned successfully';
        errorMessage = 'Failed to assign admin role';
        break;
      case 'owner':
        success = await ref
            .read(roomSocketProvider.notifier)
            .updateOwnerRole(targetUserId: targetUserId, makeOwner: true);
        successMessage = 'Owner assigned successfully';
        errorMessage = 'Failed to assign owner role';
        break;
      case 'listener':
        // For removing roles, we need to determine which role to remove
        // This is a bit complex, but for now we'll use the generic updateRole
        // TODO: Could be improved to use specific remove methods
        success = await ref
            .read(roomSocketProvider.notifier)
            .updateRole(targetUserId: targetUserId, role: role);
        successMessage = 'Role removed successfully';
        break;
      default:
        success = await ref
            .read(roomSocketProvider.notifier)
            .updateRole(targetUserId: targetUserId, role: role);
        successMessage = 'Role updated successfully';
    }

    if (mounted) {
      if (success) {
        showSuccessMessage(context, successMessage);
      } else {
        final error = ref.read(roomSocketProvider).errorMessage ?? errorMessage;
        showErrorMessage(context, error);
      }
    }
  }

  Future<void> _handleAssignHost(int targetUserId) async {
    final success = await ref
        .read(roomSocketProvider.notifier)
        .updateRole(targetUserId: targetUserId, role: 'host');
    if (mounted) {
      if (success) {
        showSuccessMessage(context, 'Host transferred successfully');
        Navigator.pop(context); // Close profile sheet
      } else {
        final error =
            ref.read(roomSocketProvider).errorMessage ??
            'Failed to transfer host';
        showErrorMessage(context, error);
      }
    }
  }

  Future<void> _handleRemoveHost(int targetUserId) async {
    final success = await ref
        .read(roomSocketProvider.notifier)
        .updateRole(targetUserId: targetUserId, role: 'listener');
    if (mounted) {
      if (success) {
        showSuccessMessage(context, 'Host removed successfully');
        Navigator.pop(context); // Close profile sheet
      } else {
        final error =
            ref.read(roomSocketProvider).errorMessage ??
            'Failed to remove host';
        showErrorMessage(context, error);
      }
    }
  }

  void _showKickUserDialog(int userId) {
    context.showIOSConfirmationDialog(
      title: 'Kick User',
      message: 'Are you sure you want to kick this user from the room?',
      confirmText: 'Kick',
      cancelText: 'Cancel',
      onCancel: () {
        Navigator.pop(context);
      },
      onConfirm: () async {
        final success = await ref
            .read(roomSocketProvider.notifier)
            .kickUser(targetUserId: userId);
        if (mounted) {
          if (success) {
            showSuccessMessage(context, 'User kicked successfully');
            Navigator.pop(context); // Close profile sheet
          } else {
            final error =
                ref.read(roomSocketProvider).errorMessage ??
                'Failed to kick user';
            showErrorMessage(context, error);
          }
        }
      },
    );
  }

  void _showBlockUserDialog(int userId) {
    context.showIOSConfirmationDialog(
      title: 'Block User',
      message:
          'Are you sure you want to block this user from the room? They will not be able to rejoin until unblocked.',
      confirmText: 'Block',
      cancelText: 'Cancel',
      onCancel: () {
        Navigator.pop(context);
      },
      onConfirm: () => _handleBlockUser(userId),
    );
  }

  Future<void> _handleBlockUser(int userId) async {
    final success = await ref
        .read(roomSocketProvider.notifier)
        .blockUnblockUser(userId: userId, status: 1);

    if (!mounted) return;

    if (success) {
      showSuccessMessage(context, 'User blocked from this room');
      Navigator.pop(context);
    } else {
      final error =
          ref.read(roomSocketProvider).errorMessage ?? 'Failed to block user';
      showErrorMessage(context, error);
    }
  }

  Future<void> _handleMuteUser(int userId, bool shouldMute) async {
    // Use the new muteUser method which handles targetUserId properly
    final success = await ref
        .read(roomSocketProvider.notifier)
        .muteUser(targetUserId: userId, shouldMute: shouldMute);

    if (mounted) {
      if (success) {
        showSuccessMessage(
          context,
          shouldMute ? 'User muted successfully' : 'User unmuted successfully',
        );
      } else {
        final error =
            ref.read(roomSocketProvider).errorMessage ??
            'Failed to ${shouldMute ? 'mute' : 'unmute'} user';
        showErrorMessage(context, error);
      }
    }
  }

  Future<void> _handleLeaveMic() async {
    // Leave mic by sending position as null in toggleMic
    final success = await ref
        .read(roomSocketProvider.notifier)
        .toggleMic(turnOn: false, position: null);

    if (mounted) {
      if (success) {
        showSuccessMessage(context, 'Left mic successfully');
        Navigator.pop(context); // Close profile sheet
      } else {
        final error =
            ref.read(roomSocketProvider).errorMessage ?? 'Failed to leave mic';
        showErrorMessage(context, error);
      }
    }
  }

  Future<void> _handleRequestMic(int userId) async {
    final success = await ref
        .read(roomSocketProvider.notifier)
        .requestMic(targetUserId: userId);

    if (mounted) {
      if (success) {
        showSuccessMessage(context, 'Mic request sent successfully');
      } else {
        final error =
            ref.read(roomSocketProvider).errorMessage ??
            'Failed to send mic request';
        showErrorMessage(context, error);
      }
    }
  }

  Future<void> _handleRemoveFromSeat(int userId) async {
    // Get target user's name for confirmation dialog
    final roomSocketState = ref.read(roomSocketProvider);
    final roomState = roomSocketState.roomState;
    RoomMember? targetMember;
    String targetUserName = 'User';

    try {
      targetMember = roomState.members.firstWhere(
        (m) => m.userId == userId && m.leftAt == null,
      );
      targetUserName = targetMember.name;
    } catch (e) {
      // Member not found, use default name
    }

    // Show confirmation dialog
    context.showIOSConfirmationDialog(
      title: 'Remove from Seat',
      message:
          'Are you sure you want to remove $targetUserName from their seat?',
      confirmText: 'Remove',
      cancelText: 'Cancel',
      onCancel: () {
        Navigator.pop(context);
      },
      onConfirm: () async {
        // Remove user from seat by setting position to null
        final success = await ref
            .read(roomSocketProvider.notifier)
            .toggleMic(
              turnOn: false,
              position: null, // null position removes user from seat
              targetUserId: userId,
            );

        if (mounted) {
          if (success) {
            showSuccessMessage(
              context,
              '$targetUserName removed from seat successfully',
            );
            Navigator.pop(context); // Close profile sheet
          } else {
            final error =
                ref.read(roomSocketProvider).errorMessage ??
                'Failed to remove user from seat';
            showErrorMessage(context, error);
          }
        }
      },
    );
  }

  // Future<void> _handleEndParty() async {
  //   // Show confirmation dialog
  //   context.showIOSConfirmationDialog(
  //     title: 'End Party',
  //     message:
  //         'Are you sure you want to end this party? All participants will be disconnected.',
  //     confirmText: 'End Party',
  //     cancelText: 'Cancel',
  //     onConfirm: () async {
  //       // Leave socket room first (leave-mic + leave-room), then LiveKit
  //       await ref.read(roomSocketProvider.notifier).leaveRoom();
  //       await ref.read(voicePartyCallProvider.notifier).leaveRoom();
  //
  //       // Stop and dispose audio to prevent leaks outside room
  //       ref.read(audioSharingProvider.notifier).stopAndDisposeAudio();
  //
  //       if (mounted) {
  //         Navigator.pop(context); // Close profile sheet
  //         Navigator.pop(context); // Close voice party screen
  //         // Navigate to home
  //         Future.microtask(() {
  //           context.go(RoutePath.home);
  //         });
  //       }
  //     },
  //   );
  // }

  Future<void> _handleMinimizeRoom() async {
    ref.read(roomMinimizeProvider.notifier).minimizeRoom();
    if (mounted) {
      Navigator.pop(context); // Close profile sheet
    }
    final router = ref.read(appRouterProvider);
    Future.microtask(() {
      router.go(RoutePath.home);
      ref.read(bottomNavControllerProvider.notifier).setIndex(0);
    });
  }

  Future<void> _handleLeaveRoom() async {
    // Show confirmation dialog
    context.showIOSConfirmationDialog(
      title: 'Leave Room',
      message: 'Are you sure you want to leave this room?',
      confirmText: 'Leave',
      cancelText: 'Cancel',
      onConfirm: () async {
        // Explicit leave: never minimize to the pill.
        ref.read(roomMinimizeProvider.notifier).exitRoom();
        // Leave socket room first (leave-mic + leave-room), then LiveKit
        await ref.read(roomSocketProvider.notifier).leaveRoom();
        await ref.read(voicePartyCallProvider.notifier).leaveRoom();

        // Stop and dispose audio to prevent leaks outside room
        ref.read(audioSharingProvider.notifier).stopAndDisposeAudio();

        if (mounted) {
          Navigator.pop(context); // Close profile sheet
          Navigator.pop(context); // Close voice party screen
          // Navigate to home
          Future.microtask(() {
            context.go(RoutePath.home);
          });
        }
      },
    );
  }

  Widget infoCountTile(String value, key) {
    return Column(
      children: [
        AppText(value, style: TextStyles.heading3(context)),
        AppText(
          key,
          style: TextStyles.caption(context).copyWith(color: Colors.grey),
        ),
      ],
    );
  }

  /// Avatar with frame - frame only covers the profile/avatar area (same size)
  Widget _buildAvatarWithFrame(
    UserData? user,
    dynamic profileResponse,
    double size,
  ) {
    final appliedFrameAsync = ref.watch(appliedFrameForUserProvider(user));
    String? frameUrl;
    if (appliedFrameAsync.hasValue &&
        appliedFrameAsync.value != null &&
        appliedFrameAsync.value!.trim().isNotEmpty) {
      frameUrl = appliedFrameAsync.value;
    } else {
      final vipLevelId = user?.vipLevelId ??
          profileResponse?.profileData?.vipLevelId ??
          profileResponse?.vipLevel?.id ??
          0;
      if (vipLevelId > 0) {
        frameUrl = ref.read(vipProvider).getVIPFrameImage(vipLevelId);
      }
    }

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              border: Border.all(color: AppColor.white, width: 2),
              shape: BoxShape.circle,
              image: DecorationImage(
                image: _avatarProvider(user),
                fit: BoxFit.cover,
              ),
            ),
          ),
          if (frameUrl != null && frameUrl.trim().isNotEmpty)
            Positioned.fill(
              child: Transform.scale(
                scale: 1.9,
                child: CachedImage(imageUrl: frameUrl, fit: BoxFit.contain),
              ),
            )
          else
            Positioned.fill(
              child: Transform.scale(
                scale: 1.3,
                child: Image.asset(
                  Assets.assets.icons.myProfile.profileCircle.path,
                  fit: BoxFit.contain,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // Widget _buildTagsHorizontalList(List<ProfileTag> tags) {
  //   final widgets = <Widget>[];
  //   for (final t in tags) {
  //     final iconStr = t.icon?.trim() ?? '';
  //     if (iconStr.isNotEmpty) {
  //       widgets.add(
  //         CachedImage(
  //           imageUrl: iconStr,
  //           width: 32,
  //           height: 32,
  //           fit: BoxFit.contain,
  //         ),
  //       );
  //     }
  //   }
  //   if (widgets.isEmpty) return const SizedBox.shrink();
  //   return SizedBox(
  //     height: 36,
  //     child: ListView.separated(
  //       scrollDirection: Axis.horizontal,
  //       itemCount: widgets.length,
  //       separatorBuilder: (_, __) => SizedBox(width: AppSpacing.sm),
  //       itemBuilder: (_, i) => widgets[i],
  //     ),
  //   );
  // }

  ImageProvider _avatarProvider(UserData? user) {
    final avatar = user?.avatarUrl;
    if (avatar != null && avatar.isNotEmpty) {
      return CachedNetworkImageProvider(avatar);
    }
    return AssetImage(_getGenderIcon(user?.gender));
  }

  /// Get gender icon asset path based on gender
  String _getGenderIcon(String? gender) {
    if (gender == null) return Graphics.maleIcon;
    final genderLower = gender.toLowerCase();
    if (genderLower == 'female' || genderLower == 'f') {
      return Graphics.femaleIcon;
    }
    return Graphics.maleIcon; // Default to male
  }

  /// Get gender icon data based on gender
  IconData _getGenderIconData(String? gender) {
    if (gender == null) return Icons.male_outlined;
    final genderLower = gender.toLowerCase();
    if (genderLower == 'female' || genderLower == 'f') {
      return Icons.female_outlined;
    }
    return Icons.male_outlined; // Default to male
  }

  void _showFollowBottomSheet(
    BuildContext context, {
    required bool isCurrentlyFollowing,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _FollowBottomSheet(
        userId: widget.userId,
        isFollowing: isCurrentlyFollowing,
        onFollowChanged: () {
          // Refresh the profile data after follow/unfollow
          ref.invalidate(visitedUserProfileResponseProvider(widget.userId));
          ref.invalidate(visitedUserStatsProvider(widget.userId));
        },
      ),
    );
  }
}

class _FollowBottomSheet extends ConsumerStatefulWidget {
  final int userId;
  final bool isFollowing;
  final VoidCallback onFollowChanged;

  const _FollowBottomSheet({
    required this.userId,
    required this.isFollowing,
    required this.onFollowChanged,
  });

  @override
  ConsumerState<_FollowBottomSheet> createState() => _FollowBottomSheetState();
}

class _FollowBottomSheetState extends ConsumerState<_FollowBottomSheet> {
  bool _isFollowing = false;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _isFollowing = widget.isFollowing;
  }

  @override
  Widget build(BuildContext context) {
    final interactionState = ref.watch(postInteractionProvider);
    _isProcessing = interactionState.isProcessing;

    return Container(
      decoration: BoxDecoration(
        color: AppColor.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
        top: AppSpacing.lg,
        bottom: AppSpacing.bottomPad(context),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          AppSpacing.sizedBoxLg,
          AppText(
            _isFollowing ? 'Unfollow User' : 'Follow User',
            style: TextStyles.heading3(context),
          ),
          AppSpacing.sizedBoxMd,
          AppText(
            _isFollowing
                ? 'Are you sure you want to unfollow this user?'
                : 'Follow this user to see their posts in your feed.',
            style: TextStyles.body(
              context,
            ).copyWith(color: Colors.grey.shade600),
            textAlign: TextAlign.center,
          ),
          AppSpacing.sizedBoxLg,
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _isProcessing
                      ? null
                      : () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                    side: BorderSide(color: Colors.grey.shade300),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: AppText(
                    'Cancel',
                    style: TextStyles.body(context).copyWith(
                      color: Colors.grey.shade700,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              AppSpacing.sizedBoxMd,
              Expanded(
                child: ElevatedButton(
                  onPressed: _isProcessing ? null : _handleFollowToggle,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isFollowing
                        ? Colors.red
                        : AppColor.activeBlue,
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isProcessing
                      ? SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColor.white,
                            ),
                          ),
                        )
                      : AppText(
                          _isFollowing ? 'Unfollow' : 'Follow',
                          style: TextStyles.body(context).copyWith(
                            color: AppColor.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ],
          ),
          AppSpacing.sizedBoxMd,
        ],
      ),
    );
  }

  Future<void> _handleFollowToggle() async {
    final success = await ref
        .read(postInteractionProvider.notifier)
        .followUser(userId: widget.userId);

    if (!mounted) return;

    if (success) {
      setState(() {
        _isFollowing = !_isFollowing;
      });

      // Call the callback to refresh profile data
      widget.onFollowChanged();

      // Close the bottom sheet
      Navigator.pop(context);

      // Show success message
      showSuccessMessage(
        context,
        _isFollowing
            ? 'You are now following this user'
            : 'You unfollowed this user',
      );
    } else {
      final error =
          ref.read(postInteractionProvider).errorMessage ??
          'Failed to ${_isFollowing ? 'unfollow' : 'follow'} user';
      showErrorMessage(context, error);
    }
  }
}

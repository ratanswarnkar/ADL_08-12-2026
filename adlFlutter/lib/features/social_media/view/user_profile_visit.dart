import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/theme/back_ground_theme.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/assets_const.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/features/applied_effect/providers/applied_effect_provider.dart';
import 'package:grandMastii/features/auth/models/user_data.dart';
import 'package:grandMastii/features/home/models/home_feed_models.dart';
import 'package:grandMastii/features/home/providers/home_posts_provider.dart';
import 'package:grandMastii/features/home/providers/home_socket_provider.dart';
import 'package:grandMastii/features/profile/models/user_profile_response.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/profile/providers/profile_background_images_provider.dart';
import 'package:grandMastii/features/profile/providers/followers_following_provider.dart';
import 'package:grandMastii/features/social_media/providers/post_interaction_provider.dart';
import 'package:grandMastii/features/social_media/providers/post_state_cache_provider.dart';
import 'package:grandMastii/features/social_media/providers/visited_user_profile_provider.dart';
import 'package:grandMastii/features/social_media/widgets/user_post_tile.dart';
import 'package:grandMastii/features/vip/providers/vip_provider.dart';
import 'package:grandMastii/generated/assets.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../chat/utils/conversation_utils.dart';

/// Dark teal background color matching the profile design
const Color _profileBgColor = Color(0xFF0D4F4F);

class UsersProfileScreen extends ConsumerStatefulWidget {
  final int userId;

  const UsersProfileScreen({super.key, required this.userId});

  @override
  ConsumerState<UsersProfileScreen> createState() => _UsersProfileScreenState();
}

class _UsersProfileScreenState extends ConsumerState<UsersProfileScreen>
    with SingleTickerProviderStateMixin {
  final List<String> _tabs = const ['About me', 'Trends'];
  int _selectedTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _trackVisitor();
    // Fetch fresh profile so worn frame shows (own + others)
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

  Future<void> _trackVisitor() async {
    try {
      final currentUser = ref.read(localUserProvider).value;
      if (currentUser != null && currentUser.id != widget.userId) {
        final repo = ref.read(profileRepositoryProvider);
        await repo.trackVisitor(
          profileUserId: currentUser.id,
          visitorUserId: widget.userId,
        );
      }
    } catch (e) {
      debugPrint('[UsersProfileScreen] Visitor track failed: $e');
    }
  }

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
          return Scaffold(
            backgroundColor: _profileBgColor,
            body: Center(
              child: AppText(
                'Unable to load profile',
                style: TextStyles.body(context).copyWith(color: Colors.black87),
              ),
            ),
          );
        }
        return _buildLoadedView(user, profileResponseAsync);
      },
      loading: () => Scaffold(
        backgroundColor: _profileBgColor,
        body: Center(
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.black87),
          ),
        ),
      ),
      error: (_, __) => Scaffold(
        backgroundColor: _profileBgColor,
        body: Center(
          child: AppText(
            'Unable to load profile',
            style: TextStyles.body(context).copyWith(color: Colors.black87),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadedView(
    UserData? user,
    AsyncValue<dynamic> profileResponseAsync,
  ) {
    final profileResponse = profileResponseAsync.hasValue
        ? profileResponseAsync.value as UserProfileResponse?
        : null;
    final isFollowing = profileResponse?.isFollowing ?? false;
    final metrics = _contributionAndCharisma(profileResponse);
    print("cddddd: $profileResponse");
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: _selectedTabIndex == 1
          ? _buildCreatePostFab()
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: AppImageBackground(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Column(
              children: [
                _buildAvatarWithEditButton(user, profileResponse),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      ref.invalidate(visitedUserProfileProvider(widget.userId));
                      ref.invalidate(
                        visitedUserProfileResponseProvider(widget.userId),
                      );
                      ref.invalidate(visitedUserStatsProvider(widget.userId));
                      final currentUserId = ref
                          .read(localUserProvider)
                          .whenOrNull(data: (u) => u?.id);
                      if (currentUserId == widget.userId) {
                        ref.invalidate(localUserProvider);
                        ref.invalidate(appliedFrameForUserProvider);
                      }
                      await ref.read(
                        visitedUserProfileResponseProvider(
                          widget.userId,
                        ).future,
                      );
                    },
                    color: AppColor.gold,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      child: Column(
                        children: [
                          _buildProfileHeader(user, profileResponse),
                          _buildStatsSection(
                            following:
                                profileResponse?.following ??
                                user?.following ??
                                0,
                            followers:
                                profileResponse?.followers ??
                                user?.followers ??
                                0,
                            contribution: metrics.contribution,
                            charisma: metrics.charisma,
                          ),
                          AppSpacing.sizedBoxXl,
                          _buildTabs(),
                          _buildScrollableContent(user, profileResponse),
                          SizedBox(height: AppSpacing.bottomPad(context) + 80),
                        ],
                      ),
                    ),
                  ),
                ),
                _buildBottomActions(user, isFollowing, profileResponseAsync),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(
    UserData? user,
    UserProfileResponse? profileResponse,
  ) {
    final aboutMe = _getAboutMe(profileResponse);
    final avatarSize = ScreenSize.width / 5;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: AppSpacing.md),
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: 20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Row: Avatar+Frame | Space | VIP (double size)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppSpacing.sizedBoxXl,
                  _buildHeaderAvatarWithFrame(
                    user,
                    profileResponse,
                    avatarSize,
                  ),
                  Spacer(),
                  // SizedBox(width: AppSpacing.md),
                  if ((profileResponse?.vipLevel?.id ??
                          user?.vipLevelId ??
                          0) !=
                      0)
                    _buildVipBadgeWidgetLarge(profileResponse, user),
                ],
              ),
              AppSpacing.sizedBoxXl,
              AppSpacing.sizedBoxXl,
              // Name (left)
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: (user?.onlineStatus ?? 0) == 1
                          ? Colors.green
                          : Colors.grey,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: Colors.black26, blurRadius: 4),
                      ],
                    ),
                  ),
                  AppSpacing.sizedBoxXs,
                  AppText(
                    user?.name ?? user?.username ?? 'Guest',
                    style: TextStyles.heading4(context).copyWith(
                      color: AppColor.gold,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  AppSpacing.sizedBoxSm,
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColor.activeBlue,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _getGenderIconData(user?.gender),
                          color: Colors.white,
                          size: 14,
                        ),
                        AppSpacing.sizedBoxXs,
                        AppText(
                          user?.age ?? '--',
                          style: TextStyles.caption(context).copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              AppSpacing.sizedBoxMd,
              // Box: Room ID + copy
              Container(
                width: ScreenSize.width * 0.4,
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColor.gold.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    AppText(
                      'User ID: ${user?.userid ?? '--'}',
                      style: TextStyles.caption(context).copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    AppSpacing.sizedBoxSm,
                    GestureDetector(
                      onTap: () {
                        final id = (user?.userid ?? '--').toString();
                        print('id: $id');
                        Clipboard.setData(ClipboardData(text: id));
                        // ignore: unnecessary_brace_in_string_interps
                        showSuccessMessage(context, 'ID copied to clipboard');
                      },
                      child: Icon(
                        Icons.copy,
                        color: Colors.grey.shade400,
                        size: 18,
                      ),
                    ),
                  ],
                ),
              ),
              AppSpacing.sizedBoxMd,

              // Tags: family tag (1st) + profile tags
              if (_hasAnyTags(profileResponse)) ...[
                AppSpacing.sizedBoxSm,
                SizedBox(
                  width: ScreenSize.width * 0.7,
                  child: _buildHeaderTags(profileResponse),
                ),
              ],
              AppSpacing.sizedBoxSm,
              // Medals list (compact)
              _buildHeaderMedals(profileResponse),
            ],
          ),
        ),
        if (aboutMe != null && aboutMe.isNotEmpty) ...[
          AppSpacing.sizedBoxMd,
          _buildSectionHeader('About me'),
          Container(
            width: double.infinity,
            margin: EdgeInsets.symmetric(horizontal: AppSpacing.md),
            padding: EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColor.gold.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: AppText(
              aboutMe,
              style: TextStyles.body(context).copyWith(
                color: Colors.white70,
                height: 1.5,
                fontSize: AspectSize.scale(context, 13),
              ),
            ),
          ),
        ],
        AppSpacing.sizedBoxMd,
      ],
    );
  }

  /// URLs for profile background carousel. Prefers API profileBackgrounds; fallback to local provider.
  List<String> _getProfileBackgroundUrls(UserProfileResponse? profileResponse) {
    final apiBackgrounds = profileResponse?.profileBackgrounds;
    if (apiBackgrounds != null && apiBackgrounds.isNotEmpty) {
      final baseUrl = ApiConfig.profileBackgroundStorageUrl;
      final sorted = List.of(apiBackgrounds)
        ..sort((a, b) => (b.isActive).compareTo(a.isActive));
      return sorted
          .map((e) => e.getDisplayUrl(baseUrl))
          .where((s) => s.isNotEmpty)
          .toList();
    }
    final bgSlots = ref.watch(profileBackgroundImagesProvider(widget.userId));
    return profileBackgroundUrlsForCarousel(bgSlots);
  }

  /// Background/cover area - shows gallery/camera images (NOT DP).
  /// Multiple images = status-style PageView carousel.
  /// Uses profileBackgrounds from API when available; fallback to profileBackgroundImagesProvider.
  Widget _buildAvatarWithEditButton(
    UserData? user,
    UserProfileResponse? profileResponse,
  ) {
    final currentUser = ref.watch(localUserProvider).value;
    final isOwnProfile = currentUser != null && currentUser.id == widget.userId;
    final bgUrls = _getProfileBackgroundUrls(profileResponse);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        SizedBox(
          height: ScreenSize.width / 1.3,
          width: ScreenSize.width,
          child: bgUrls.isEmpty
              ? Container(
                  color: Colors.purple.shade900, // 👈 background color
                  alignment: Alignment.center,
                  child: Text(
                    (user?.name?.isNotEmpty == true
                            ? user!.name![0]
                            : user?.username?.isNotEmpty == true
                            ? user!.username![0]
                            : 'G')
                        .toUpperCase(),
                    style: TextStyle(
                      fontSize: 80, // 👈 bada letter
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                )
              // bgUrls.isEmpty
              //     ? Container(
              //         decoration: BoxDecoration(
              //           image: DecorationImage(
              //             image: AssetImage(Assets.userProfileProfileBackground),
              //             fit: BoxFit.cover,
              //           ),
              //         ),
              //       )
              : PageView.builder(
                  itemCount: bgUrls.length,
                  itemBuilder: (context, index) {
                    return Container(
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image: CachedNetworkImageProvider(bgUrls[index]),
                          fit: BoxFit.cover,
                        ),
                      ),
                    );
                  },
                ),
        ),
        if (isOwnProfile)
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            right: AppSpacing.md,
            child: GestureDetector(
              onTap: () {
                context.push(
                  RoutePath.personalInformationScreen,
                  extra: {'user': user},
                );
              },
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white54, width: 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.edit, color: Colors.white, size: 16),
                    // SizedBox(width: 4),
                    // AppText(
                    //   'Edit',
                    //   style: TextStyles.caption(context).copyWith(
                    //     color: Colors.white,
                    //     fontWeight: FontWeight.w600,
                    //     fontSize: 13,
                    //   ),
                    // ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// Small avatar with frame for header row
  Widget _buildHeaderAvatarWithFrame(
    UserData? user,
    UserProfileResponse? profileResponse,
    double size,
  ) {
    // For own profile: always use localUser for frame (has latest worn from local DB)
    final currentUser = ref.watch(localUserProvider).whenOrNull(data: (u) => u);
    final isOwnProfile =
        user != null && currentUser != null && user.id == currentUser.id;
    final userForFrame = isOwnProfile ? currentUser : user;

    String? frameUrl;
    final appliedFrameAsync = ref.watch(
      appliedFrameForUserProvider(userForFrame),
    );
    if (appliedFrameAsync.hasValue &&
        appliedFrameAsync.value != null &&
        appliedFrameAsync.value!.trim().isNotEmpty) {
      frameUrl = appliedFrameAsync.value;
    } else {
      final vipLevelId = profileResponse?.vipLevel?.id ?? user?.vipLevelId ?? 0;
      if (vipLevelId > 0) {
        frameUrl = ref.read(vipProvider).getVIPFrameImage(vipLevelId);
      }
    }
    if (frameUrl == null || frameUrl.isEmpty) {
      for (final v in profileResponse?.vipLevelIdentification ?? []) {
        if (v.identificationName.toLowerCase().contains('frame') &&
            v.identificationImage != null &&
            v.identificationImage!.isNotEmpty) {
          frameUrl = v.identificationImage;
          break;
        }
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
              shape: BoxShape.circle,
              border: Border.all(color: AppColor.white, width: 2),
              image: DecorationImage(
                image: _avatarProvider(user),
                fit: BoxFit.contain,
              ),
            ),
          ),
          if (frameUrl != null && frameUrl.isNotEmpty)
            Positioned.fill(
              child: Transform.scale(
                scale: 2,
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

  Widget _buildVipBadgeWidgetLarge(
    UserProfileResponse? profileResponse,
    UserData? user,
  ) {
    final vipLevelId = profileResponse?.vipLevel?.id ?? user?.vipLevelId ?? 0;
    final levelImageUrl = profileResponse?.vipLevel?.levelImage;
    if (levelImageUrl != null && levelImageUrl.isNotEmpty) {
      return CachedImage(
        imageUrl: levelImageUrl,
        width: ScreenSize.width * 0.3,
        height: 80,
        fit: BoxFit.contain,
      );
    }
    return _buildVipBadgeLarge(vipLevelId);
  }

  Widget _buildVipBadgeLarge(int vipLevelId) {
    final level = ref.read(vipProvider).getVIPLevelById(vipLevelId);
    final levelImageUrl = level?.levelImage;
    if (levelImageUrl == null || levelImageUrl.trim().isEmpty) {
      return Container(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColor.gold, Colors.orange.shade700],
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: AppColor.gold.withValues(alpha: 0.5),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: AppText(
          'VIP$vipLevelId',
          style: TextStyles.caption(context).copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      );
    }
    return CachedImage(
      imageUrl: levelImageUrl,
      width: ScreenSize.width * 0.3,
      height: ScreenSize.height * 0.1,
      fit: BoxFit.contain,
    );
  }

  // static const double _medalMinSize = 24;
  // static const double _medalMaxSize = 44;

  Widget _buildMedalImage(String imageUrl, {ProfileMedal? medal}) {
    final child = SizedBox(
      width: 70,
      child: ClipRRect(
        child: CachedImage(imageUrl: imageUrl, fit: BoxFit.contain),
      ),
    );
    if (medal == null) return child;
    return GestureDetector(
      onTap: () => _showMedalDetailPopup(medal),
      child: child,
    );
  }

  void _showMedalDetailPopup(ProfileMedal medal) {
    final iconStr = medal.icon?.trim() ?? '';
    if (iconStr.isEmpty) return;

    final title = medal.name.isNotEmpty
        ? medal.name
        : (medal.level > 0 ? 'LV.${medal.level} Medal' : 'Medal');
    final unlockText = medal.description?.trim().isNotEmpty == true
        ? medal.description!
        : (medal.level > 0 ? 'Unlock when reach LV.${medal.level}' : '');

    showDialog(
      context: context,
      barrierColor: Colors.transparent,
      builder: (ctx) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: () => Navigator.of(ctx).pop(),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                child: Container(color: Colors.black.withValues(alpha: 0.3)),
              ),
            ),
          ),
          Center(
            child: GestureDetector(
              onTap: () {}, // Prevent tap from closing when tapping content
              child: Container(
                margin: EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.xl * 2,
                ),
                padding: EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 140,
                      width: 140,
                      child: CachedImage(
                        imageUrl: iconStr,
                        fit: BoxFit.contain,
                      ),
                    ),
                    AppSpacing.sizedBoxMd,
                    AppText(
                      title,
                      style: TextStyles.heading3(ctx).copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: AspectSize.scale(ctx, 18),
                      ),
                    ),
                    if (unlockText.isNotEmpty) ...[
                      AppSpacing.sizedBoxSm,
                      AppText(
                        unlockText,
                        style: TextStyles.body(ctx).copyWith(
                          color: Colors.white70,
                          fontSize: AspectSize.scale(ctx, 13),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                    AppSpacing.sizedBoxLg,
                    GestureDetector(
                      onTap: () => Navigator.of(ctx).pop(),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white54, width: 1),
                        ),
                        child: Icon(Icons.close, color: Colors.white, size: 20),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String? _getFamilyTag(UserProfileResponse? profileResponse) {
    if (profileResponse == null || !_hasFamily(profileResponse)) return null;
    final d = profileResponse.familyDetails?.familyTag;
    if (d != null && d.trim().isNotEmpty) return d.trim();
    final my = profileResponse.myFamilyDetails;
    if (my != null) {
      final str = (my['family_tag'] ?? my['familyTag'] ?? my['description'])
          ?.toString()
          .trim();
      if (str != null && str.isNotEmpty) return str;
    }
    // final root = profileResponse.familyTag;
    // if (root != null && root.trim().isNotEmpty) return root.trim();
    return null;
  }

  bool _hasFamily(UserProfileResponse? profileResponse) {
    if (profileResponse == null) return false;
    final familyId = profileResponse.familyDetails?.familyId;
    if (familyId != null && familyId > 0) return true;

    final my = profileResponse.myFamilyDetails;
    if (my == null) return false;
    final rawId = my['family_id'] ?? my['id'];
    if (rawId is int) return rawId > 0;
    if (rawId is String) return (int.tryParse(rawId) ?? 0) > 0;
    return false;
  }

  bool _hasAnyTags(UserProfileResponse? profileResponse) {
    if (_getFamilyTag(profileResponse) != null) return true;
    return (profileResponse?.tags ?? []).isNotEmpty;
  }

  Widget _buildHeaderMedals(UserProfileResponse? profileResponse) {
    final medals = profileResponse?.medals ?? [];
    final validMedals = medals
        .where((m) => (m.icon?.trim() ?? '').isNotEmpty)
        .toList();
    if (validMedals.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 60,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: validMedals.length,
        separatorBuilder: (_, __) => SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          final medal = validMedals[index];
          return _buildMedalImage(medal.icon!, medal: medal);
        },
      ),
    );
  }

  Widget _buildHeaderTags(UserProfileResponse? profileResponse) {
    final tagWidgets = <Widget>[];
    final familyTag = _getFamilyTag(profileResponse);
    if (familyTag != null && familyTag.isNotEmpty) {
      tagWidgets.add(_buildFamilyTagWidget(familyTag));
    }
    for (final t in profileResponse?.tags ?? []) {
      final iconStr = t.icon?.trim() ?? '';
      if (iconStr.isNotEmpty) {
        tagWidgets.add(
          CachedImage(
            height: 60,
            width: 120,
            imageUrl: iconStr,
            fit: BoxFit.contain,
          ),
        );
      }
    }
    if (tagWidgets.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: tagWidgets,
    );
  }

  Widget _buildFamilyTagWidget(String tagText) {
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        Image.asset(
          Assets.assets.icons.levels.lavelOne.path,
          height: 25,
          width: 80,
          fit: BoxFit.cover,
        ),
        Padding(
          padding: EdgeInsets.only(left: 14),
          child: AppText(
            tagText,
            style: TextStyles.caption(context).copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 10,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  Widget _buildStatsSection({
    required int following,
    required int followers,
    required int contribution,
    required int charisma,
  }) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: AppSpacing.md),
      padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
      decoration: BoxDecoration(
        gradient: AppColor.goldGradient,
        // color: AppColor.gold.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColor.gold.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _statTile('$following', 'Follow'),
          _statTile('$followers', 'Fans'),
          _statTile(_formatCompactNumber(contribution), 'Contribution'),
          _statTile(_formatCompactNumber(charisma), 'Charisma'),
        ],
      ),
    );
  }

  ({int contribution, int charisma}) _contributionAndCharisma(
    UserProfileResponse? profileResponse,
  ) {
    final giftSummaries =
        profileResponse?.giftTransactionSummaries ??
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
    final contributionValue =
        totalGiftDiamonds > 0 ? totalGiftDiamonds : contribution;
    return (contribution: contributionValue, charisma: charisma);
  }

  int _extractIntMetric(dynamic profileResponse, List<String> keys) {
    print("cddddd: $profileResponse");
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

  Widget _statTile(String value, String label) {
    return Column(
      children: [
        AppText(
          value,
          style: TextStyles.heading3(
            context,
          ).copyWith(color: AppColor.primary, fontWeight: FontWeight.w700),
        ),
        AppSpacing.sizedBoxXs,
        AppText(
          label,
          style: TextStyles.caption(context).copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: AspectSize.scale(context, 11),
          ),
        ),
      ],
    );
  }

  Widget _buildTabs() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Row(
        children: List.generate(_tabs.length, (index) {
          final isSelected = _selectedTabIndex == index;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedTabIndex = index),
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                    child: AppText(
                      _tabs[index],
                      style: TextStyles.body(context).copyWith(
                        color: isSelected ? AppColor.gold : Colors.white,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                  Container(
                    height: 3,
                    decoration: BoxDecoration(
                      color: isSelected ? AppColor.gold : Colors.transparent,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildScrollableContent(
    UserData? user,
    UserProfileResponse? profileResponse,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_selectedTabIndex == 0) ...[
          if (profileResponse?.familyDetails != null)
            _buildMyFamilySection(profileResponse),
          _buildMedalSection(profileResponse),
          // _buildTagsSection(profileResponse),
          // _buildCarSection(profileResponse),
          _buildAvatarFrameSection(profileResponse),
          _buildGiftGuideSection(profileResponse),
        ] else ...[
          _buildTrendsContent(user, profileResponse),
        ],
      ],
    );
  }

  Widget _buildSectionHeader(String title, {VoidCallback? onTap}) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Row(
        children: [
          AppText(
            title,
            style: TextStyles.heading4(
              context,
            ).copyWith(color: AppColor.gold, fontWeight: FontWeight.bold),
          ),
          if (onTap != null) ...[
            Spacer(),
            GestureDetector(
              onTap: onTap,
              child: Icon(
                Icons.arrow_forward_ios,
                color: Colors.black87,
                size: 14,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMyFamilySection(UserProfileResponse? profileResponse) {
    final family = profileResponse?.familyDetails;

    void navigateToFamily() {
      if (family != null) {
        context.push(
          RoutePath.familyDetailScreen,
          extra: {...family.toFamilyJson(), 'is_own_family': true},
        );
      } else {
        context.push(RoutePath.familyScreen);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// 🔥 Header (Clickable)
        GestureDetector(
          onTap: navigateToFamily,
          child: _buildSectionHeader(
            'My family',
            onTap: () {}, // 👈 empty rakho (double tap avoid)
          ),
        ),

        /// 🔥 Family Card (Fully Clickable)
        Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: navigateToFamily,
              child: Container(
                height: 130,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  image: DecorationImage(
                    image: AssetImage(
                      Assets.assets.images.userProfile.familyCon.path,
                    ),
                    fit: BoxFit.fill,
                  ),
                ),
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                child: Row(
                  children: [
                    /// 👤 Avatar
                    if (family?.ownerAvatar != null &&
                        family!.ownerAvatar!.isNotEmpty)
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColor.white, width: 2),
                        ),
                        child: ClipOval(
                          child: CachedImage(
                            imageUrl: family.ownerAvatar!,
                            width: 48,
                            height: 48,
                            fit: BoxFit.cover,
                          ),
                        ),
                      )
                    else
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColor.gold.withValues(alpha: 0.3),
                          border: Border.all(color: AppColor.white, width: 2),
                        ),
                        child: Icon(
                          Icons.group,
                          color: AppColor.gold,
                          size: 28,
                        ),
                      ),

                    SizedBox(width: 12),

                    /// 📄 Info
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          family?.familyName ?? '--',
                          style: TextStyles.body(context).copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        if (family?.membersCount != null &&
                            family?.maxMembers != null) ...[
                          SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                Icons.person_outline,
                                size: 14,
                                color: Colors.white70,
                              ),
                              SizedBox(width: 4),
                              AppText(
                                '${family!.membersCount}/${family.maxMembers}',
                                style: TextStyles.caption(
                                  context,
                                ).copyWith(color: Colors.white70, fontSize: 12),
                              ),
                            ],
                          ),
                        ],

                        if (family?.ownerName != null) ...[
                          SizedBox(height: 4),
                          AppText(
                            'Owner: ${family!.ownerName}',
                            style: TextStyles.caption(
                              context,
                            ).copyWith(color: Colors.white70, fontSize: 11),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Medal with gold background - only for Medal section below family (not header)
  // Widget _buildMedalWithBackground(Widget medalIcon) {
  //   return Container(
  //     // width: 72,
  //     // height: 72,
  //     decoration: BoxDecoration(
  //       // color: Colors.red,
  //       image: DecorationImage(
  //         image: AssetImage(Assets.userProfileMedelBackground),
  //         fit: BoxFit.contain,
  //       ),
  //     ),
  //     padding: EdgeInsets.all(5),
  //     child: Center(child: medalIcon),
  //   );
  // }
  Widget _buildMedalWithBackground(Widget medalIcon) {
    return AspectRatio(
      aspectRatio: 1, // ✅ perfect square
      child: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(
              Assets.assets.images.userProfile.medelBackground.path,
            ),
            fit: BoxFit.fill, // 🔥 IMPORTANT (contain hatao)
          ),
        ),
        padding: EdgeInsets.all(5), // 🔥 reduce padding
        child: Center(child: medalIcon),
      ),
    );
  }

  /// Avatar frame with ornate background
  Widget _buildAvatarFrameWithBackground(Widget frameIcon) {
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(Assets.assets.images.userProfile.avtarfram.path),
            fit: BoxFit.fill,
          ),
        ),
        padding: EdgeInsets.all(5),
        child: Center(child: frameIcon),
      ),
    );
  }

  /// Gift with ornate background
  Widget _buildGiftWithBackground(Widget giftContent) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        image: DecorationImage(
          image: AssetImage(Assets.assets.images.userProfile.giftGuid.path),
          fit: BoxFit.contain,
        ),
      ),
      padding: EdgeInsets.all(2),
      child: giftContent,
    );
  }

  Widget _buildMedalSection(UserProfileResponse? profileResponse) {
    final medals = <Widget>[];
    if (profileResponse != null && profileResponse.medals.isNotEmpty) {
      for (final m in profileResponse.medals) {
        if (m.icon != null && m.icon!.isNotEmpty) {
          medals.add(
            Container(
              child: _buildMedalWithBackground(
                CachedImage(imageUrl: m.icon!, fit: BoxFit.contain),
              ),
            ),
          );
        }
      }
    }
    if (medals.isEmpty) return const SizedBox.shrink();
    return Column(
      // crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Medal (${medals.length})', onTap: () {}),

        Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 2,
              crossAxisSpacing: 2,
              childAspectRatio: 1, // keep square
            ),
            itemCount: medals.length,
            itemBuilder: (context, index) => medals[index],
          ),
        ),
      ],
    );
  }

  // Widget _buildTagsSection(UserProfileResponse? profileResponse) {
  //   final tags = profileResponse?.tags ?? [];
  //   if (tags.isEmpty) return const SizedBox.shrink();
  //   final tagWidgets = <Widget>[];
  //   for (final t in tags) {
  //     final iconStr = t.icon?.trim() ?? '';
  //     if (iconStr.isNotEmpty) {
  //       tagWidgets.add(
  //         CachedImage(
  //           imageUrl: iconStr,
  //           width: 44,
  //           height: 44,
  //           fit: BoxFit.contain,
  //         ),
  //       );
  //     }
  //   }
  //   if (tagWidgets.isEmpty) return const SizedBox.shrink();
  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       _buildSectionHeader('Tags (${tagWidgets.length})', onTap: () {}),
  //       Padding(
  //         padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
  //         child: SizedBox(
  //           height: 48,
  //           child: ListView.separated(
  //             scrollDirection: Axis.horizontal,
  //             itemCount: tagWidgets.length,
  //             separatorBuilder: (_, __) => SizedBox(width: AppSpacing.sm),
  //             itemBuilder: (context, index) => tagWidgets[index],
  //           ),
  //         ),
  //       ),
  //       AppSpacing.sizedBoxMd,
  //     ],
  //   );
  // }
  //
  // Widget _buildCarSection(UserProfileResponse? profileResponse) {
  //   final gifts = profileResponse?.purchasedGifts ?? [];
  //   if (gifts.isEmpty) return const SizedBox.shrink();
  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       Padding(
  //         padding: EdgeInsets.fromLTRB(
  //           AppSpacing.md,
  //           AppSpacing.lg,
  //           AppSpacing.md,
  //           AppSpacing.sm,
  //         ),
  //         child: Row(
  //           children: [
  //             AppText(
  //               'car',
  //               style: TextStyles.heading4(
  //                 context,
  //               ).copyWith(color: AppColor.gold, fontWeight: FontWeight.bold),
  //             ),
  //             Spacer(),
  //             Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 14),
  //             AppSpacing.sizedBoxXs,
  //             AppText(
  //               '${gifts.length}',
  //               style: TextStyles.caption(
  //                 context,
  //               ).copyWith(color: Colors.white70),
  //             ),
  //           ],
  //         ),
  //       ),
  //       SizedBox(
  //         height: 80,
  //         child: ListView.builder(
  //           scrollDirection: Axis.horizontal,
  //           padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
  //           itemCount: gifts.length,
  //           itemBuilder: (context, index) {
  //             final g = gifts[index];
  //             return Container(
  //               width: 100,
  //               margin: EdgeInsets.only(right: AppSpacing.sm),
  //               decoration: BoxDecoration(
  //                 color: Colors.white.withValues(alpha:0.08),
  //                 borderRadius: BorderRadius.circular(8),
  //                 border: Border.all(
  //                   color: AppColor.gold.withValues(alpha:0.2),
  //                   width: 1,
  //                 ),
  //               ),
  //               child: ClipRRect(
  //                 borderRadius: BorderRadius.circular(8),
  //                 child: CachedImage(
  //                   imageUrl: g.thumbnailImage,
  //                   fit: BoxFit.cover,
  //                 ),
  //               ),
  //             );
  //           },
  //         ),
  //       ),
  //       AppSpacing.sizedBoxLg,
  //     ],
  //   );
  // }

  Widget _buildAvatarFrameSection(UserProfileResponse? profileResponse) {
    final avatarFrames = profileResponse?.avatarFrames ?? [];
    final purchasedGifts = profileResponse?.purchasedGifts ?? [];

    if (avatarFrames.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Avatar frame', onTap: () {}),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 2,
              crossAxisSpacing: 2,
              childAspectRatio: 1,
            ),
            itemCount: avatarFrames.length,
            itemBuilder: (context, index) {
              final frame = avatarFrames[index];
              final matching = purchasedGifts
                  .where((g) => g.id == frame.id)
                  .toList();
              final gift = matching.isNotEmpty ? matching.first : null;
              final imageUrl = gift?.thumbnailImage;
              if (imageUrl == null || imageUrl.isEmpty) {
                return _buildAvatarFrameWithBackground(
                  Center(
                    // child: AppText(
                    //   frame.avatarFrameName,
                    //   maxLines: 2,
                    //   overflow: TextOverflow.ellipsis,
                    //   textAlign: TextAlign.center,
                    //   style: TextStyles.caption2(
                    //     context,
                    //   ).copyWith(color: Colors.white70, fontSize: 10),
                    // ),
                  ),
                );
              }
              return _buildAvatarFrameWithBackground(
                CachedImage(imageUrl: imageUrl, fit: BoxFit.contain),
              );
            },
          ),
        ),
        // AppSpacing.sizedBoxMd,
      ],
    );
  }

  Widget _buildGiftGuideSection(UserProfileResponse? profileResponse) {
    final gifts = profileResponse?.purchasedGifts ?? [];
    if (gifts.isEmpty) return const SizedBox.shrink();
    final diamondsByGiftId = <int, int>{};
    for (final s in profileResponse?.giftTransactionSummaries ?? const []) {
      diamondsByGiftId[s.giftId] = s.totalDiamonds;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Gift Guide', onTap: () {}),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 0,
              crossAxisSpacing: 0,
              childAspectRatio: 1,
            ),
            itemCount: gifts.length,
            itemBuilder: (context, index) {
              final g = gifts[index];
              final totalDiamonds = diamondsByGiftId[g.id];
              return _buildGiftWithBackground(
                Column(
                  children: [
                    AppSpacing.sizedBoxSm,
                    // AppSpacing.sizedBoxXl,
                    Center(
                      child: SizedBox(
                        width: 60,
                        height: 60,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: CachedImage(
                            imageUrl: g.thumbnailImage,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                    AppSpacing.sizedBoxSm,
                    // AppSpacing.sizedBoxMd,
                    SizedBox(
                      width: ScreenSize.width * 0.24,
                      child: AppText(
                        g.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        fontWeight: FontWeight.w800,
                        fontSize: 10,
                        color: Colors.black,
                        //   style: TextStyles.viewAllBtn(
                        //     context,
                        //   ).copyWith(color: Colors.black, fontSize: 12),
                      ),
                    ),
                    if (totalDiamonds != null) ...[
                      const SizedBox(height: 2),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            Graphics.goldCoinIcon,
                            width: 12,
                            height: 12,
                            fit: BoxFit.contain,
                          ),
                          const SizedBox(width: 4),
                          AppText(
                            '$totalDiamonds',
                            style: TextStyles.caption(context).copyWith(
                              color: Colors.black87,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
        AppSpacing.sizedBoxLg,
      ],
    );
  }

  Widget _buildTrendsContent(UserData? user, dynamic profileResponse) {
    return Padding(
      padding: EdgeInsets.all(AppSpacing.md),
      child: ProfileTrendsPostsContent(
        profileUserId: widget.userId,
        user: user,
        profileResponse: profileResponse is UserProfileResponse
            ? profileResponse
            : null,
      ),
    );
  }

  /// FAB same as For You section – tap navigates to create post screen
  Widget _buildCreatePostFab() {
    return GestureDetector(
      onTap: () => context.push(RoutePath.createPost),
      child: Container(
        padding: EdgeInsets.all(AppSpacing.sm),
        margin: EdgeInsets.only(bottom: AppSpacing.bottomPad(context) + 60),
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
    );
  }

  Widget _buildBottomActions(
    UserData? user,
    bool isFollowing,
    AsyncValue<dynamic> profileResponseAsync,
  ) {
    final currentUser = ref.watch(localUserProvider).value;
    if (currentUser == null || currentUser.id == widget.userId) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.bottomPad(context) + AppSpacing.md,
      ),
      decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.9)),
      child: Row(
        children: [
          Expanded(
            child: _actionButton(
              label: isFollowing ? 'Following' : 'Follow',
              icon: Icons.add,
              gradient: isFollowing
                  ? [Colors.grey.shade600, Colors.grey.shade700]
                  : [Color(0xFF00D4AA), Color(0xFF00B894)],
              onTap: () => _handleDirectFollowToggle(isFollowing),
            ),
          ),
          AppSpacing.sizedBoxMd,
          Expanded(
            child: _actionButton(
              label: 'Chat',
              icon: Icons.chat_bubble_outline,
              gradient: [Color(0xFFFFD93D), Color(0xFFFFB800)],
              onTap: () => _openChat(user),
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionButton({
    required String label,
    required IconData icon,
    required List<Color> gradient,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(25),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: gradient),
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(
                color: gradient.first.withValues(alpha: 0.4),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 20),
              AppSpacing.sizedBoxSm,
              AppText(
                label,
                style: TextStyles.body(
                  context,
                ).copyWith(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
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

  String? _getAboutMe(dynamic profileResponse) {
    if (profileResponse == null) return null;
    final userSpecis = profileResponse.userSpecis;
    if (userSpecis == null || userSpecis is! Map) return null;
    final about = userSpecis['about_me'];
    if (about == null || (about as String).isEmpty) return null;
    return about;
  }

  ImageProvider _avatarProvider(UserData? user) {
    final avatar = user?.avatarUrl;
    if (avatar != null && avatar.isNotEmpty) {
      return CachedNetworkImageProvider(avatar);
    }
    return AssetImage(_getGenderIcon(user?.gender));
  }

  String _getGenderIcon(String? gender) {
    if (gender == null) return Graphics.maleIcon;
    if (gender.toLowerCase() == 'female' || gender.toLowerCase() == 'f') {
      return Graphics.femaleIcon;
    }
    return Graphics.maleIcon;
  }

  IconData _getGenderIconData(String? gender) {
    if (gender == null) return Icons.male_outlined;
    if (gender.toLowerCase() == 'female' || gender.toLowerCase() == 'f') {
      return Icons.female_outlined;
    }
    return Icons.male_outlined;
  }

  Future<void> _handleDirectFollowToggle(bool isCurrentlyFollowing) async {
    final success = isCurrentlyFollowing
        ? await ref
              .read(postInteractionProvider.notifier)
              .unfollowUser(userId: widget.userId)
        : await ref
              .read(postInteractionProvider.notifier)
              .followUser(userId: widget.userId);

    if (!mounted) return;

    if (success) {
      ref.invalidate(visitedUserProfileResponseProvider(widget.userId));
      ref.invalidate(visitedUserStatsProvider(widget.userId));
      showSuccessMessage(
        context,
        isCurrentlyFollowing
            ? 'You unfollowed this user'
            : 'You are now following this user',
      );
    } else {
      final error =
          ref.read(postInteractionProvider).errorMessage ??
          'Failed to ${isCurrentlyFollowing ? 'unfollow' : 'follow'} user';
      showErrorMessage(context, error);
    }
  }
}

/// Profile Trends tab – posts from profile API, same style as Discover "For You"
class ProfileTrendsPostsContent extends ConsumerWidget {
  final int profileUserId;
  final UserData? user;
  final UserProfileResponse? profileResponse;

  const ProfileTrendsPostsContent({
    super.key,
    required this.profileUserId,
    required this.user,
    this.profileResponse,
  });

  static List<HomePost> _parseProfilePosts(
    List<Map<String, dynamic>>? rawPosts,
  ) {
    if (rawPosts == null || rawPosts.isEmpty) return [];
    final List<HomePost> result = [];
    for (final map in rawPosts) {
      try {
        final normalized = Map<String, dynamic>.from(map);
        if (normalized.containsKey('userDetail') &&
            !normalized.containsKey('user')) {
          normalized['user'] = normalized['userDetail'];
          normalized.remove('userDetail');
        }
        // Support 'position' as location if API uses it
        if (normalized['location'] == null && normalized['position'] != null) {
          normalized['location'] = normalized['position'];
        }
        // Support 'visibility' (API) -> 'visibity' (HomePost model typo)
        if (normalized['visibity'] == null &&
            normalized['visibility'] != null) {
          normalized['visibity'] = normalized['visibility'];
        }
        result.add(HomePost.fromJson(normalized));
      } catch (_) {}
    }
    return result;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deletedPostIds = ref.watch(deletedPostIdsProvider);
    final posts = _parseProfilePosts(profileResponse?.posts)
        .where((post) => !deletedPostIds.contains(post.id))
        .toList();

    if (posts.isEmpty) {
      return Container(
        padding: EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: AppText(
            'No posts yet',
            style: TextStyles.body(
              context,
            ).copyWith(color: Colors.white70, fontSize: 14),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: posts
          .map(
            (post) => Padding(
              padding: EdgeInsets.only(bottom: AppSpacing.md),
              child: _ProfilePostTile(post: post, profileUserId: profileUserId),
            ),
          )
          .toList(),
    );
  }
}

class _ProfilePostTile extends ConsumerWidget {
  final HomePost post;
  final int profileUserId;

  const _ProfilePostTile({required this.post, required this.profileUserId});

  static String _formatPostTime(DateTime? date) {
    if (date == null) return 'Just now';
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${date.day}/${date.month}/${date.year}';
  }

  static String _initialsAvatar(String name) {
    final encoded = Uri.encodeComponent(name.isNotEmpty ? name : 'User');
    return 'https://ui-avatars.com/api/?name=$encoded&background=3F51B5&color=fff';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final username = post.user?.name ?? 'Unknown User';
    final profilePic = post.user?.avatarUrl ?? _initialsAvatar(username);
    final postTime = _formatPostTime(post.createdAt);
    final text = post.description ?? '';
    final images = post.images.map((img) => img.mediaUrl).toList();

    final postState = ref.watch(postStateProvider(post.id));
    final effectiveLiked = postState?.isLiked ?? post.isLiked;
    final effectiveLikes = postState?.likeCount ?? post.likeCount;
    final effectiveComments = postState?.commentCount ?? post.commentCount;

    final currentUserId = ref.read(localUserProvider).value?.id;
    final isCurrentUserPost = currentUserId == post.userId;

    final homeSocketState = ref.watch(homeSocketControllerProvider);
    final activeUserIds = homeSocketState.activeUsers.map((u) => u.id).toSet();
    final isUserActive = activeUserIds.contains(post.userId);

    return UserPostTile(
      username: username,
      profilePic: profilePic,
      isFollowed: post.isFollowing,
      postTime: postTime,
      text: text,
      images: images,
      likes: effectiveLikes,
      comments: effectiveComments,
      hasLiked: effectiveLiked,
      userId: post.userId,
      tags: post.tags,
      location: post.location,
      visibility: post.visibility,
      isCurrentUserPost: isCurrentUserPost,
      isUserActive: isUserActive,
      postId: post.id,
      onTap: () {
        context.push(RoutePath.postDetails, extra: {'postId': post.id});
      },
      onImageTap: (index) {
        context.push(
          RoutePath.postDetails,
          extra: {'postId': post.id, 'image_index': index},
        );
      },
      onLikeTap: () => ref
          .read(postInteractionProvider.notifier)
          .toggleLike(
            post.id,
            currentIsLiked: effectiveLiked,
            currentLikeCountParam: effectiveLikes,
          ),
      onDoubleTap: () => ref
          .read(postInteractionProvider.notifier)
          .toggleLike(
            post.id,
            currentIsLiked: effectiveLiked,
            currentLikeCountParam: effectiveLikes,
          ),
      onFollowTap: () async {
        final success = await ref
            .read(postInteractionProvider.notifier)
            .followUser(userId: post.userId, postId: post.id);
        if (success && context.mounted) {
          ref.invalidate(visitedUserProfileResponseProvider(profileUserId));
          ref.invalidate(visitedUserStatsProvider(profileUserId));
        }
      },
      onChatTap: () {
        final currentUser = ref.read(localUserProvider).value;
        if (currentUser == null) return;
        final conversationId = ConversationUtils.generateConversationId(
          currentUser.id,
          post.userId,
        );
        context.push(
          RoutePath.chatDetail,
          extra: {
            'conversationId': conversationId,
            'otherUserId': post.userId,
            'contactName': username,
            'contactAvatarUrl': profilePic,
          },
        );
      },
    );
  }
}

/// Profile tab content for visited user (uses user + profileResponse) – About-style info
class ProfileTabContentForVisitor extends StatelessWidget {
  final UserData? user;
  final UserProfileResponse? profileResponse;

  const ProfileTabContentForVisitor({
    super.key,
    required this.user,
    this.profileResponse,
  });

  @override
  Widget build(BuildContext context) {
    final userSpecis = profileResponse?.userSpecis;
    Map<String, dynamic>? specisMap;
    if (userSpecis != null) {
      specisMap = Map<String, dynamic>.from(userSpecis);
    }

    return Container(
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (user?.name != null || user?.username != null)
            _infoRow('Name', user?.name ?? user?.username ?? '--'),
          if (user?.gender != null) _infoRow('Gender', user!.gender!),
          if (user?.age != null) _infoRow('Age', user!.age!),
          if (specisMap != null && specisMap.isNotEmpty)
            ...specisMap.entries.map(
              (e) => _infoRow(
                e.key.toString().replaceAll('_', ' '),
                e.value?.toString() ?? '--',
              ),
            ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: Colors.white, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

/// Reusable tappable widget - tap to open user profile
class UserProfileNameTile extends StatelessWidget {
  final int userId;
  final String name;
  final String? avatarUrl;
  final double? avatarSize;
  final bool showAvatar;

  const UserProfileNameTile({
    super.key,
    required this.userId,
    required this.name,
    this.avatarUrl,
    this.avatarSize = 36,
    this.showAvatar = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.push(RoutePath.userProfileVisit, extra: {'userId': userId});
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showAvatar) ...[
            CircleAvatar(
              radius: (avatarSize ?? 36) / 2,
              backgroundImage: avatarUrl != null && avatarUrl!.isNotEmpty
                  ? CachedNetworkImageProvider(avatarUrl!)
                  : null,
              child: avatarUrl == null || avatarUrl!.isEmpty
                  ? Icon(Icons.person, size: avatarSize! / 2)
                  : null,
            ),
            SizedBox(width: AppSpacing.sm),
          ],
          Flexible(
            child: Text(
              name,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

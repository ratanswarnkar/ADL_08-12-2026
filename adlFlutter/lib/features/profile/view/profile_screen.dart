import 'package:grandMastii/core/localization/extensions/translation_extension.dart';
import 'package:grandMastii/core/localization/models/translation_keys.dart';
import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/theme/back_ground_theme.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/assets_const.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/auth/models/user_data.dart';
import 'package:grandMastii/core/api/services/token_service.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:just_audio/just_audio.dart';
import 'package:grandMastii/core/utils/audio_playback_coordinator.dart';
import '../../../core/utils/app_messaging.dart';
import '../../../generated/assets.dart';
import '../../agency/my_agency/models/agency.dart';
import '../../agency/my_agency/providers/agency_dashboard_provider.dart';
import '../../agency/my_agency/providers/agency_details_provider.dart';
import '../../agency/my_agency/utils/agency_navigation.dart';
import '../../auth/models/my_room.dart';
import '../../applied_effect/providers/applied_effect_provider.dart';
import '../../voice_party/providers/room_socket_provider.dart';
import '../../vip/providers/vip_provider.dart';
import '../../social_media/providers/visited_user_profile_provider.dart';
import '../models/user_profile_response.dart';
import '../repository/profile_repository.dart';
import '../widgets/profile_banner_slider.dart';
import '../../../shared/widgets/cached_image.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen>
    with SingleTickerProviderStateMixin {
  @override
  void initState() {
    super.initState();
    // Fetch profile from API + refresh local user so worn frame shows when returning
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final user = ref.read(localUserProvider).value;
      final tokenUserId = int.tryParse(await TokenService().getUserId() ?? '');
      final profileUserId = tokenUserId ?? user?.id;
      if (profileUserId != null) {
        try {
          final repo = ProfileRepository();
          await repo.fetchAndSaveProfile(
            profileUserId,
            profileUserId,
            forceRefresh: true,
          );
        } catch (_) {}
        if (!mounted) return;
        ref.invalidate(localUserProvider);
        ref.invalidate(appliedFrameForUserProvider);
        await ref.read(localUserProvider.future);
      } else {
        ref.invalidate(localUserProvider);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(localUserProvider);

    return userAsync.when(
      data: (user) {
        final profileResponseAsync = user != null
            ? ref.watch(visitedUserProfileResponseProvider(user.id))
            : const AsyncValue.data(null);
        final profileResponse = profileResponseAsync.hasValue
            ? profileResponseAsync.value
            : null;
        return _buildLoadedView(user, profileResponse);
      },
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, _) => Scaffold(
        body: Center(
          child: AppText(
            TranslationKeys.profileError.tr(ref),
            style: TextStyles.body(context),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadedView(
    UserData? user,
    UserProfileResponse? profileResponse,
  ) {
    if (user != null) {}

    return Scaffold(
      backgroundColor: Colors.white,
      body: RefreshIndicator(
        onRefresh: () async {
          if (user == null) return;
          try {
            final repo = ProfileRepository();
            await repo.fetchAndSaveProfile(
              user.id,
              user.id,
              forceRefresh: true,
            );
          } catch (_) {}

          if (mounted) {
            ref.invalidate(localUserProvider);
            ref.invalidate(visitedUserProfileResponseProvider(user.id));
            await ref.read(localUserProvider.future);
          }
        },
        child: SingleChildScrollView(
          padding: EdgeInsetsGeometry.only(
            bottom: AppSpacing.bottomPad(context),
            // top: AppSpacing.xl,
          ),
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.only(top: AppSpacing.xl),
                color: AppColor.primary.withValues(alpha: 0.2),
                child: _buildWinterBackgroundSection(user, profileResponse),
              ),
              _buildMembershipBanners(user),
              _buildMenuList(user),
              AppSpacing.sizedBoxLg,
              _otherBuildMenuList(user),
              AppSpacing.sizedBoxLg,
            ],
          ),
        ),
      ),
    );
  }

  int _getTotalGiftCount(UserProfileResponse? profileResponse) {
    if (profileResponse == null) return 0;
    final summaries = profileResponse.giftTransactionSummaries;
    if (summaries.isNotEmpty) {
      return summaries.fold<int>(0, (sum, s) => sum + s.totalGifts);
    }
    return profileResponse.giftTransactions.length;
  }

  Widget _buildWinterBackgroundSection(
    UserData? user,
    UserProfileResponse? profileResponse,
  ) {
    return Stack(
      children: [
        Positioned(
          top: ScreenSize.height * 0.04,
          right: -ScreenSize.width * 0.003,
          child: Opacity(
            opacity: 0.5,
            child: SizedBox(
              width: 200,
              height: 200,
              child: Image.asset(
                Assets.assets.icons.castle.path,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
        Container(
          padding: EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              GestureDetector(
                onTap: () {
                  GoRouter.of(context).push(
                    RoutePath.userProfileVisit,
                    extra: {'userId': user?.id ?? ""},
                  );
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        // 1. Avatar first (bottom) - like VIP/default frames
                        // Container(
                        //   width: ScreenSize.width / 5.5,
                        //   height: ScreenSize.width / 5.5,
                        //   decoration: BoxDecoration(
                        //     shape: BoxShape.circle,
                        //     image: DecorationImage(
                        //       image: _avatarProvider(user),
                        //       fit: BoxFit.cover,
                        //     ),
                        //   ),
                        // ),
                        CachedImage(
                          imageUrl: user?.avatarUrl ?? '',
                          // width: ScreenSize.width / 5.5,
                          height: ScreenSize.width / 5.5,
                          fit: BoxFit.fitHeight,
                        ),
                        // 2. Frame on top - transparent center shows avatar through
                        Builder(
                          builder: (context) {
                            // Purchased frame (allAppliedEffect) overrides VIP frame
                            final appliedFrameAsync = ref.watch(
                              appliedFrameForUserProvider(user),
                            );
                            String? frameUrl;
                            if (appliedFrameAsync.hasValue &&
                                appliedFrameAsync.value != null &&
                                appliedFrameAsync.value!.trim().isNotEmpty) {
                              frameUrl = appliedFrameAsync.value;
                            } else {
                              final vipLevelId = user?.vipLevelId ?? 0;
                              if (vipLevelId > 0) {
                                frameUrl = ref
                                    .read(vipProvider)
                                    .getVIPFrameImage(vipLevelId);
                              }
                            }
                            if(frameUrl != null && frameUrl.trim().isNotEmpty){
                              return CachedImage(imageUrl: frameUrl,width: ScreenSize.width / 2.8,
                                height: ScreenSize.width / 2.8,
                                fit: BoxFit.contain,
                              );
                            }

                            final ImageProvider frameImage =
                                (frameUrl != null && frameUrl.trim().isNotEmpty)
                                ? CachedNetworkImageProvider(frameUrl)
                                : AssetImage(
                                    Assets
                                        .assets
                                        .icons
                                        .myProfile
                                        .profileCircle
                                        .path,
                                  );

                            return Container(
                              width: ScreenSize.width / 2.8,
                              height: ScreenSize.width / 2.8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.transparent,
                                image: DecorationImage(
                                  image: frameImage,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    AppSpacing.sizedBoxMd,
                    // User info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Name with flag icon
                          AppText(
                            user?.name ?? user?.username ?? 'Guest',
                            style: TextStyles.heading3(context).copyWith(
                              color: AppColor.gold,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          AppSpacing.sizedBoxXs,
                          // ID and Gender
                          Builder(
                            builder: (context) {
                              return AppText(
                                'UID: ${user?.userid.toString() ?? '--'}',
                                style: TextStyles.caption(context).copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              );
                            },
                          ),
                          Builder(
                            builder: (context) {
                              final familyTagText = _getFamilyDescription(
                                profileResponse,
                              );
                              if (familyTagText == null ||
                                  familyTagText.isEmpty) {
                                return const SizedBox.shrink();
                              }
                              return SizedBox(
                                height: 30,
                                width: 80,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Image.asset(
                                      Assets.assets.icons.levels.lavelOne.path,
                                      height: 25,
                                      width: 80,
                                      fit: BoxFit.cover,
                                    ),
                                    Padding(
                                      padding: EdgeInsets.only(left: 15),
                                      child: Center(
                                        child: AppText(
                                          familyTagText,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          textAlign: TextAlign.center,
                                          style: TextStyles.caption(context)
                                              .copyWith(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w700,
                                                fontSize: 10,
                                              ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                          if (_hasAnyTags(profileResponse)) ...[
                            AppSpacing.sizedBoxSm,
                            _buildTagsRow(profileResponse),
                          ],
                        ],
                      ),
                    ),
                    Builder(
                      builder: (context) {
                        final vipLevelId = user?.vipLevelId ?? 0;
                        return Row(
                          children: [
                            if (vipLevelId > 0) ...[
                              AppSpacing.sizedBoxXs,
                              _buildVipTag(vipLevelId),
                            ],
                          ],
                        );
                      },
                    ),
                    Center(
                      child: IconButton(
                        onPressed: () {
                          context.push(RoutePath.accountScreen);
                        },
                        icon: Icon(Icons.edit, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
              AppSpacing.sizedBoxMd,
              Container(
                width: ScreenSize.width * 0.8,
                height: ScreenSize.height * 0.06,
                decoration: BoxDecoration(
                  // gradient: AppColor.whiteGrayGradient,
                  color: AppColor.primary.withValues(alpha: .4),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.3),
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildCounterTile(
                      'Following',
                      user?.following?.toString() ?? '0',
                      () => context.push(
                        RoutePath.followersFollowingScreen,
                        extra: {
                          'userId': user?.id ?? 0,
                          'displayMode': 'following',
                        },
                      ),
                    ),
                    Container(
                      height: ScreenSize.height * 0.04,
                      width: 1,
                      color: Colors.white.withValues(alpha: 0.3),
                    ),
                    _buildCounterTile(
                      'Visitor',
                      user?.visitors?.toString() ?? '0',
                      () => context.push(
                        RoutePath.followersFollowingScreen,
                        extra: {
                          'userId': user?.id ?? 0,
                          'displayMode': 'visitors',
                        },
                      ),
                    ),
                    Container(
                      height: ScreenSize.height * 0.04,
                      width: 1,
                      color: Colors.white.withValues(alpha: 0.3),
                    ),
                    _buildCounterTile(
                      'Gift Counting',
                      _getTotalGiftCount(profileResponse).toString(),
                      () {}, // No navigation on tap
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCounterTile(String label, String value, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          AppText(
            value,
            style: TextStyles.heading4(
              context,
            ).copyWith(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          AppSpacing.sizedBoxXs,
          AppText(
            label,
            style: TextStyles.caption(context).copyWith(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: AspectSize.scale(context, 10),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMembershipBanners(UserData? user) {
    final vipLevelId = user?.vipLevelId ?? 0;
    final hasVip = vipLevelId > 0;
    final vipLevel = hasVip
        ? ref.read(vipProvider).getVIPLevelById(vipLevelId)
        : null;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: () {
              context.push(RoutePath.diamondGoldScreen, extra: 0);
            },
            child: Container(
              height: ScreenSize.height * 0.14,
              width: ScreenSize.width,
              // padding: EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(
                    Assets.assets.icons.myProfile.walletBanner.path,
                  ),
                  fit: BoxFit.fill,
                ),
                // color: Colors.black,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          AppSpacing.sizedBoxSm,
          // Profile type banner - between wallet and VIP/User level
          ProfileBannerSlider(),
          AppSpacing.sizedBoxSm,
          // VIP Banner: vip null -> myProfileVipBanner; vip active -> myProfileImg with VIP name + logo row on top
          SizedBox(
            height: 70,
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      context.push(RoutePath.activateVipScreen);
                    },
                    child: Container(
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image: AssetImage(
                            hasVip
                                ? Assets
                                      .assets
                                      .icons
                                      .myProfile
                                      .vipBackground
                                      .path
                                : Assets.assets.icons.myProfile.vipBanner.path,
                          ),
                          fit: BoxFit.fill,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: hasVip && vipLevel != null
                          ? Stack(
                              alignment: Alignment.topCenter,
                              children: [
                                // VIP level logo + name row on top
                                Positioned(
                                  top: 0,
                                  left: 0,
                                  right: 0,
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: AppSpacing.sm,
                                      vertical: AppSpacing.xs,
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (vipLevel.levelImage != null &&
                                            vipLevel.levelImage!
                                                .trim()
                                                .isNotEmpty)
                                          CachedNetworkImage(
                                            imageUrl: vipLevel.levelImage!,
                                            width: 55,
                                            height: 55,
                                            fit: BoxFit.contain,
                                            placeholder: (_, __) => SizedBox(
                                              width: 44,
                                              height: 44,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 1,
                                              ),
                                            ),
                                            errorWidget: (_, __, ___) =>
                                                const SizedBox.shrink(),
                                          ),
                                        if (vipLevel.levelImage != null &&
                                            vipLevel.levelImage!
                                                .trim()
                                                .isNotEmpty &&
                                            (vipLevel.levelName != null &&
                                                vipLevel.levelName!
                                                    .trim()
                                                    .isNotEmpty))
                                          SizedBox(width: AppSpacing.xs),
                                        Column(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            AppText(
                                              "VIP",
                                              style:
                                                  TextStyles.heading3(
                                                    context,
                                                  ).copyWith(
                                                    color: Colors.yellow,
                                                    fontWeight: FontWeight.w900,
                                                    fontSize: 16,
                                                  ),
                                            ),
                                            if (vipLevel.levelName != null &&
                                                vipLevel.levelName!
                                                    .trim()
                                                    .isNotEmpty) ...[
                                              SizedBox(height: AppSpacing.xs),
                                              AppText(
                                                vipLevel.levelName!,
                                                style: TextStyles.body1(context)
                                                    .copyWith(
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      fontSize: 15,
                                                    ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                textAlign: TextAlign.center,
                                              ),
                                            ],
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : null,
                    ),
                  ),
                ),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      context.push(RoutePath.userLevelScreen);
                    },

                    child: Container(
                      height: 80,
                      alignment: Alignment.bottomLeft,
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image: AssetImage(
                            Assets.assets.icons.myProfile.userLavelBanner.path,
                          ),
                          fit: BoxFit.fill,
                        ),
                        // borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: EdgeInsets.only(
                          bottom: 15,
                          left: AppSpacing.md,
                        ),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: AppSpacing.xs,
                            vertical: 2,
                          ),
                          height: ScreenSize.height * 0.03,
                          width: ScreenSize.width * 0.15,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.white, width: 1),
                            borderRadius: BorderRadius.circular(5),
                            color: const Color.fromARGB(255, 51, 0, 255),
                          ),
                          child: AppText(
                            'LV. ${user?.level ?? 1}',
                            color: Colors.white,
                            style: TextStyles.heading3(context).copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),

                      // Container(
                      //   margin: EdgeInsets.only(
                      //     bottom: AppSpacing.xs,
                      //     left: AppSpacing.md,
                      //   ),
                      //   decoration: BoxDecoration(
                      //     color: const Color.fromARGB(255, 51, 0, 255),
                      //   ),
                      //   child: AppText(
                      //     'LV. ${user?.level ?? 1}',
                      //     style: TextStyles.heading3(context).copyWith(
                      //       color: Colors.white,
                      //       fontWeight: FontWeight.w900,
                      //       fontSize: 16,
                      //     ),
                      //   ),
                      // ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuList(UserData? user) {
    // final canShowCoinsAgency = (user?.isAllowCoinSeller ?? 0) == 1;

    final menuItems = [
      {
        'name': 'Invite new users to earn coins',
        'icon': Assets.assets.icons.myProfile.inviteUser.path,
        'route': RoutePath.inviteFriendScreen,
        'extra': 0,
      },
      // if (canShowCoinsAgency)
      //   {
      //     'name': 'Coins Agency',
      //     'icon': Assets.myProfileProps,
      //     'route': RoutePath.agencyRegistration,
      //     'extra': null,
      //   },
      {
        'name': 'Shop',
        'icon': Assets.assets.icons.myProfile.shop.path,
        'route': RoutePath.storeScreen,

        'extra': 0,
      },

      {
        'name': 'My Agency',
        'icon': Assets.assets.icons.myProfile.agency.path,
        'route': RoutePath.agencySection,
        'extra': null,
      },
      {
        'name': 'Family',
        'icon': Assets.assets.icons.myProfile.family.path,
        'route': RoutePath.familyScreen,
        'extra': 0,
      },
      {
        'name': 'CP Nest',
        'icon': Assets
            .assets
            .icons
            .myProfile
            .cpNest
            .path, // Using help icon as placeholder for settings
        'route': null,
        'extra': null,
      },
    ];

    return Container(
      margin: EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.3),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                  spreadRadius: 0,
                ),
              ],
            ),
            child: Column(
              children: menuItems.map((item) {
                return InkWell(
                  onTap: () {
                    if (item['name'] == 'My room') {
                      _handleMyRoom(user);
                      return;
                    }

                    if (item['name'] == 'My Agency') {
                      _handleMyAgency(user);
                      return;
                    }

                    if (item['name'] == 'Coins Agency') {
                      final status = (user?.sellerProfile?.requestStatus ?? '')
                          .toLowerCase();

                      print("Seller Status: $status");

                      if (status == 'approved') {
                        context.push(RoutePath.agencyTopup);
                      } else if (status == 'pending') {
                        _showPendingDialog(context);
                      } else if (status == 'rejected') {
                        context.push(RoutePath.agencyRegistration);
                      } else {
                        context.push(RoutePath.agencyRegistration);
                      }

                      return;
                    }

                    if (item['name'] == 'Family') {
                      context.push(RoutePath.familyScreen);
                      return;
                    }

                    if (item['route'] != null) {
                      if (item['extra'] != null) {
                        context.push(
                          item['route'] as String,
                          extra: item['extra'],
                        );
                      } else {
                        context.push(item['route'] as String);
                      }
                    }
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.md,
                    ),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: Colors.black.withValues(alpha: 0.3),
                          width: menuItems.indexOf(item) < menuItems.length - 1
                              ? 1
                              : 0,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            gradient: LinearGradient(
                              colors: [
                                Colors.purpleAccent.withValues(alpha: .1),
                                AppColor.primary.withValues(alpha: .1),
                              ],
                            ),
                          ),
                          child: Image.asset(
                            item['icon'] as String,
                            scale: 2.5,
                          ),
                        ),
                        AppSpacing.sizedBoxMd,
                        Expanded(
                          child: AppText(
                            item['name'] as String,
                            style: TextStyles.body(context).copyWith(
                              fontWeight: FontWeight.w900,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_ios,
                          size: 12,
                          color: AppColor.bottomNavDarkBg,
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }

  void _showPendingDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 70,
                width: 70,
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.hourglass_top_rounded,
                  color: Colors.orange,
                  size: 40,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "Request Pending",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              const Text(
                "Your agency request is under review.\nPlease wait for admin approval.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: Colors.grey),
              ),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text("OK"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _otherBuildMenuList(UserData? user) {
    final menuItems = [
      {
        'name': 'Reward Records',
        'icon': Assets.assets.icons.myProfile.reward.path,
        'route': RoutePath.rewardRecordsScreen,
        'extra': user?.myRoom?.id,
      },
      {
        // 'name': 'Mall',
        'name': 'Feedback',
        'icon': Assets.assets.icons.myProfile.feedBack.path,
        'route': RoutePath.feedback,
        'extra': null,
      },
      {
        // 'name': 'Settings',
        'name': 'Settings',
        'icon': Assets
            .assets
            .icons
            .myProfile
            .settiing
            .path, // Using help icon as placeholder for settings
        'route': RoutePath.settingScreen,
        'extra': null,
      },
    ];

    return Container(
      margin: EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              // gradient: LinearGradient(
              //   begin: Alignment.topLeft,
              //   end: Alignment.bottomRight,
              //   colors: [
              //     Colors.white.withValues(alpha:0.8),
              //     Colors.white.withValues(alpha: 0.3),
              //   ],
              // ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.3),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                  spreadRadius: 0,
                ),
              ],
            ),
            child: Column(
              children: menuItems.map((item) {
                return InkWell(
                  onTap: () {
                    if (item['route'] != null) {
                      if (item['extra'] != null) {
                        context.push(
                          item['route'] as String,
                          extra: item['extra'],
                        );
                      } else {
                        context.push(item['route'] as String);
                      }
                    }
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.md,
                    ),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: Colors.black.withValues(alpha: 0.3),
                          width: menuItems.indexOf(item) < menuItems.length - 1
                              ? 1
                              : 0,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            gradient: LinearGradient(
                              colors: [
                                Colors.purpleAccent.withValues(alpha: .1),
                                AppColor.primary.withValues(alpha: .1),
                              ],
                            ),
                          ),
                          child: Image.asset(
                            item['icon'] as String,
                            scale: 2.5,
                          ),
                        ),
                        AppSpacing.sizedBoxMd,
                        Expanded(
                          child: AppText(
                            item['name'] as String,
                            style: TextStyles.body(context).copyWith(
                              fontWeight: FontWeight.w900,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_ios,
                          size: 12,
                          color: AppColor.bottomNavDarkBg,
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }

  Widget infoCountTile(String value, key, {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        child: Column(
          children: [
            AppText(value, style: TextStyles.heading3(context)),
            AppText(
              key,
              style: TextStyles.caption(context).copyWith(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  void _handleMyRoom(UserData? user) {
    if (!mounted) return;

    if (user != null) {
      if (user.myRoom != null) {
      } else {
        print("❌ user.myRoom is null");
      }
    }

    // Check if user has a room
    final myRoom = user?.myRoom;

    if (myRoom != null && myRoom.roomCode.isNotEmpty) {
      _joinRoom(myRoom);
    } else {
      if (myRoom == null) {
      } else {}
      // No room found - navigate to create room screen
      context.push(RoutePath.createRoom);
    }
  }

  /// Handle "My Agency" menu item tap.
  /// Refresh profile (agency membership) and agency details, then route by live status.
  Future<void> _handleMyAgency(UserData? user) async {
    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    UserData? freshUser = user;
    Agency? agency;
    try {
      final userId = user?.id;
      if (userId != null) {
        try {
          await ProfileRepository().fetchAndSaveProfile(
            userId,
            userId,
            forceRefresh: true,
          );
        } catch (_) {}
      }

      try {
        ref.invalidate(localUserProvider);
        freshUser = await ref.read(localUserProvider.future) ?? user;
      } catch (_) {}

      if (userHasAgency(freshUser)) {
        agency = await ref
            .read(agencyDetailsProvider.notifier)
            .refresh(agencyId: freshUser?.agencyId ?? freshUser?.myAgency?.id);
        // Details refresh clears local agency when it was rejected.
        try {
          freshUser = await ref.read(localUserProvider.future) ?? freshUser;
        } catch (_) {}
      } else {
        ref.invalidate(agencyDetailsProvider);
        ref.invalidate(agencyDashboardProvider);
      }
    } finally {
      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop(); // loading dialog
      }
    }

    if (!mounted) return;
    if (!userHasAgency(freshUser)) {
      context.push(RoutePath.allAgencies);
      return;
    }
    context.push(resolveAgencyRoute(freshUser, agency));
  }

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

  /// Family tag - from familyDetails or myFamilyDetails
  String? _getFamilyDescription(UserProfileResponse? profileResponse) {
    if (profileResponse == null) return null;
    final d = profileResponse.familyDetails?.familyTag;
    if (d != null && d.trim().isNotEmpty) return d.trim();
    final str =
        (profileResponse.myFamilyDetails?['family_tag'] ??
                profileResponse.myFamilyDetails?['familyTag'] ??
                profileResponse.myFamilyDetails?['description'])
            ?.toString()
            .trim();
    if (str != null && str.isNotEmpty) return str;
    return null;
  }

  // bool _hasFamily(UserProfileResponse? profileResponse) {
  //   if (profileResponse == null) return false;
  //   final familyId = profileResponse.familyDetails?.familyId;
  //   if (familyId != null && familyId > 0) return true;
  //
  //   final my = profileResponse.myFamilyDetails;
  //   if (my == null) return false;
  //   final rawId = my['family_id'] ?? my['id'];
  //   if (rawId is int) return rawId > 0;
  //   if (rawId is String) return (int.tryParse(rawId) ?? 0) > 0;
  //   return false;
  // }

  bool _hasAnyTags(UserProfileResponse? profileResponse) {
    if (_getFamilyDescription(profileResponse) != null) return true;
    return (profileResponse?.tags ?? []).isNotEmpty;
  }

  Widget _buildTagsRow(UserProfileResponse? profileResponse) {
    final tagWidgets = <Widget>[];
    // final desc = _getFamilyDescription(profileResponse);
    // if (desc != null && desc.isNotEmpty) {
    //   tagWidgets.add(_buildDescAsTag(desc));
    // }
    for (final t in profileResponse?.tags ?? []) {
      final iconStr = t.icon?.trim() ?? '';
      if (iconStr.isNotEmpty) {
        tagWidgets.add(
          CachedImage(imageUrl: iconStr, height: 30, fit: BoxFit.contain),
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

  // Widget _buildDescAsTag(String desc) {
  //   return Stack(
  //     alignment: Alignment.center,
  //     clipBehavior: Clip.none,
  //     children: [
  //       // Image.asset(Assets.familyFamilyFrame, height: 30, fit: BoxFit.contain),
  //       Padding(
  //         padding: const EdgeInsets.symmetric(horizontal: 6),
  //         child: AppText(
  //           desc,
  //           style: TextStyles.caption(context).copyWith(
  //             color: Colors.white,
  //             fontWeight: FontWeight.w600,
  //             fontSize: 10,
  //           ),
  //           maxLines: 1,
  //           overflow: TextOverflow.ellipsis,
  //           textAlign: TextAlign.center,
  //         ),
  //       ),
  //     ],
  //   );
  // }

  /// Build VIP tag widget - shows current VIP level's badge (levelImage)
  Widget _buildVipTag(int vipLevelId) {
    final level = ref.read(vipProvider).getVIPLevelById(vipLevelId);
    final tagUrl = level?.levelImage;
    if (tagUrl == null || tagUrl.trim().isEmpty) return const SizedBox.shrink();
    return CachedNetworkImage(
      imageUrl: tagUrl,
      width: AspectSize.scale(context, 80),
      height: AspectSize.scale(context, 70),
      fit: BoxFit.contain,
      placeholder: (_, __) => SizedBox(
        width: AspectSize.scale(context, 30),
        height: AspectSize.scale(context, 30),
        child: const CircularProgressIndicator(strokeWidth: 1),
      ),
      errorWidget: (_, __, ___) => const SizedBox.shrink(),
    );
  }
}

class _VerifiedVoicePlayer extends StatefulWidget {
  const _VerifiedVoicePlayer({required this.audioUrl});

  final String audioUrl;

  @override
  State<_VerifiedVoicePlayer> createState() => _VerifiedVoicePlayerState();
}

class _VerifiedVoicePlayerState extends State<_VerifiedVoicePlayer> {
  late final AudioPlayer _player;
  bool _isPlaying = false;
  StreamSubscription<PlayerState>? _playerStateSub;
  final AudioPlaybackCoordinator _playbackCoordinator =
      AudioPlaybackCoordinator.instance;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    await _player.setUrl(widget.audioUrl);
    _playerStateSub = _player.playerStateStream.listen((playerState) {
      if (!mounted) return;

      // Check if playback has completed
      final isCompleted =
          playerState.processingState == ProcessingState.completed;
      final isPlaying = playerState.playing && !isCompleted;

      setState(() => _isPlaying = isPlaying);

      // If playback completed, seek back to start
      if (isCompleted) {
        _player.seek(Duration.zero);
      }
    });
  }

  Future<void> _togglePlayback() async {
    if (_player.playerState.playing) {
      await _player.pause();
      _playbackCoordinator.release(_player);
    } else {
      await _playbackCoordinator.activate(_player);
      await _player.play();
    }
  }

  @override
  void dispose() {
    _playerStateSub?.cancel();
    _playbackCoordinator.release(_player);
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: _togglePlayback,
      borderRadius: BorderRadius.only(
        topRight: Radius.circular(50),
        bottomRight: Radius.circular(50),
      ),
      child: Container(
        padding: EdgeInsetsGeometry.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(50),
            bottomRight: Radius.circular(50),
          ),
          gradient: LinearGradient(
            colors: [AppColor.primary, AppColor.activeBlue],
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _isPlaying ? Icons.pause_circle : CupertinoIcons.play_circle,
              color: AppColor.white,
              size: 24,
            ),
            AppSpacing.sizedBoxXs,
            _SimpleFrequencyVisualizer(isActive: _isPlaying),
            AppSpacing.sizedBoxXs,
            InkWell(
              onTap: () {
                context.push(RoutePath.voiceVerification);
              },
              borderRadius: BorderRadius.circular(25),
              child: Container(
                padding: EdgeInsets.all(AppSpacing.xs),
                decoration: BoxDecoration(
                  color: AppColor.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: AppColor.white.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Icon(
                  Icons.edit,
                  color: AppColor.white,
                  size: AspectSize.scale(context, 10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SimpleFrequencyVisualizer extends StatefulWidget {
  const _SimpleFrequencyVisualizer({required this.isActive});

  final bool isActive;

  @override
  State<_SimpleFrequencyVisualizer> createState() =>
      _SimpleFrequencyVisualizerState();
}

class _SimpleFrequencyVisualizerState extends State<_SimpleFrequencyVisualizer>
    with SingleTickerProviderStateMixin {
  static const _barCount = 8;
  late final AnimationController _controller;
  late List<double> _phaseOffsets;
  final math.Random _random = math.Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..addListener(() => setState(() {}));
    _phaseOffsets = List<double>.generate(
      _barCount,
      (_) => _random.nextDouble() * math.pi * 2,
    );
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant _SimpleFrequencyVisualizer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isActive != widget.isActive) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    if (widget.isActive) {
      if (!_controller.isAnimating) {
        _controller.repeat();
      }
    } else {
      if (_controller.isAnimating) {
        _controller.stop();
        _controller.value = 0;
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 8,
      width: 32,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(_barCount, (index) {
          final phase = _phaseOffsets[index];
          final baseWave = math.sin((_controller.value * math.pi * 2) + phase);
          final normalizedWave = (baseWave + 1) / 2;
          final activeWave = widget.isActive ? normalizedWave : 0.1;
          final height = lerpDouble(2, 8, activeWave.clamp(0.1, 1.0))!;
          return Expanded(
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 0.5),
              height: height,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    AppColor.white.withValues(alpha: 0.8),
                    AppColor.activeBlue,
                  ],
                ),
                borderRadius: BorderRadius.circular(0.5),
              ),
            ),
          );
        }),
      ),
    );
  }
}

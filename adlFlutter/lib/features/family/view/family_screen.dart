import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:go_router/go_router.dart';
import 'package:grandMastii/features/family/models/family.dart';
import 'package:grandMastii/features/family/models/family_member.dart';
import 'package:grandMastii/features/family/providers/add_family_member_provider.dart';
import 'package:grandMastii/features/family/providers/family_list_provider.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/profile/models/user_profile_response.dart';
import 'package:grandMastii/features/social_media/providers/visited_user_profile_provider.dart';
import 'package:grandMastii/generated/assets.dart';
import 'package:grandMastii/shared/widgets/app_app_bar.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:grandMastii/shared/widgets/no_data_widget.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/features/auth/data_source/auth_local_data_source.dart';
import 'package:grandMastii/features/auth/models/user_data.dart';
import 'package:grandMastii/features/family/models/quit_family_request.dart';
import 'package:grandMastii/features/family/models/family_details.dart';
import 'package:grandMastii/features/family/repository/quit_family_repository.dart';
import 'package:grandMastii/features/profile/repository/profile_repository.dart';
import 'package:grandMastii/features/bottom_navigation/controller/bottom_nav_controller.dart';

void _showFamilyMenuPopup(
  BuildContext context,
  WidgetRef ref, {
  required UserData? user,
  required FamilyDetails? family,
}) {
  final joinedFamilyId = user?.familyId;
  final hasJoinedFamily = joinedFamilyId != null;

  debugPrint(
    '[QuitFamily][MenuPopup] userId=${user?.id}, '
    'joinedFamilyId=$joinedFamilyId, '
    'hasJoinedFamily=$hasJoinedFamily',
  );

  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      title: null,
      content: AppText(
        hasJoinedFamily
            ? 'Are you sure you want to quit the family? Your EXP will be cleared.'
            : 'Create a new family or join an existing one.',
        fontSize: 14,
        color: Colors.black,
        fontWeight: FontWeight.w600,
        textAlign: TextAlign.center,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: AppText(
            'Cancel',
            fontSize: 14,
            color: const Color(0xFF2DD4BF),
            fontWeight: FontWeight.w600,
          ),
        ),
        ElevatedButton(
          onPressed: () async {
            Navigator.of(ctx).pop();
            if (hasJoinedFamily && user != null) {
              await _callQuitApiAndNavigate(
                context,
                ref,
                user: user,
                familyId: joinedFamilyId,
              );
            } else {
              context.push(RoutePath.joinFamilyScreen);
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: AppText(
            'Confirm',
            fontSize: 14,
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

Future<void> _callQuitApiAndNavigate(
  BuildContext context,
  WidgetRef ref, {
  required UserData user,
  required int familyId,
}) async {
  if (context.mounted) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          Center(child: CircularProgressIndicator(color: Colors.white)),
    );
  }

  debugPrint(
    '[QuitFamily][Menu] Confirm tapped - calling quit API '
    'for familyId: $familyId, userId: ${user.id}',
  );
  final response = await QuitFamilyRepository().quitFamily(
    QuitFamilyRequest(familyId: familyId, userId: user.id),
  );

  if (context.mounted) Navigator.of(context).pop();

  if (!context.mounted) return;

  debugPrint(
    '[QuitFamily][Menu] API response - success: ${response.isSuccess}',
  );
  if (response.isSuccess) {
    final updatedUser = user.copyWith(familyId: null);
    await AuthLocalDataSource().saveUser(updatedUser);

    ref.read(addFamilyMemberControllerProvider.notifier).reset();
    ref.invalidate(localUserProvider);
    ref.invalidate(visitedUserProfileResponseProvider(user.id));
    ref.invalidate(familyListRefreshProvider);

    await ProfileRepository().fetchAndSaveProfile(
      user.id,
      user.id,
      forceRefresh: true,
    );
    if (context.mounted) ref.invalidate(localUserProvider);

    if (context.mounted) {
      debugPrint('[QuitFamily] Navigating to ProfileScreen (bottom nav)');
      // Switch bottom navigation to Profile tab and go to home
      ref.read(bottomNavControllerProvider.notifier).setIndex(3);
      context.go(RoutePath.home);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            response.data?.message ?? 'Successfully left the family',
          ),
          backgroundColor: Colors.green,
        ),
      );
    }
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(response.error?.message ?? 'Failed to leave family'),
        backgroundColor: Colors.red,
      ),
    );
  }
}

/// Refreshes family list and current user profile so bottom section shows up-to-date (e.g. FamilyDetails).
Future<void> _refreshFamilyScreenData(WidgetRef ref) async {
  final user = ref.read(localUserProvider).value;
  if (user == null) return;
  ref.read(familyListRefreshProvider.notifier).update((s) => s + 1);
  await ref.read(familyListWithRefreshProvider.future);
  await ProfileRepository().fetchAndSaveProfile(
    user.id,
    user.id,
    forceRefresh: true,
  );
  ref.invalidate(localUserProvider);
  final profileFuture = ref.refresh(
    visitedUserProfileResponseProvider(user.id),
  );
  await profileFuture;
}

class FamilyScreen extends ConsumerStatefulWidget {
  const FamilyScreen({super.key});

  @override
  ConsumerState<FamilyScreen> createState() => _FamilyScreenState();
}

class _FamilyScreenState extends ConsumerState<FamilyScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _fetchProfileOnOpen(ref),
    );
  }

  Future<void> _fetchProfileOnOpen(WidgetRef r) async {
    final user = r.read(localUserProvider).value;
    if (user == null) return;
    await ProfileRepository().fetchAndSaveProfile(
      user.id,
      user.id,
      forceRefresh: true,
    );
    if (!mounted) return;
    r.invalidate(localUserProvider);
    final profileFuture = r.refresh(
      visitedUserProfileResponseProvider(user.id),
    );
    await profileFuture;
  }

  @override
  Widget build(BuildContext context) {
    final ref = this.ref;
    final familyListAsync = ref.watch(familyListWithRefreshProvider);
    final user = ref.watch(localUserProvider).value;
    final profileAsync = user != null
        ? ref.watch(visitedUserProfileResponseProvider(user.id))
        : const AsyncValue<UserProfileResponse?>.data(null);
    FamilyDetails? family = profileAsync.hasValue
        ? profileAsync.value?.familyDetails
        : null;

    // Fallback: if profile familyDetails is null but user has a familyId,
    // try to resolve the family from the loaded family list.
    final effectiveFamilyId = user?.familyId;
    if (family == null &&
        effectiveFamilyId != null &&
        familyListAsync.hasValue &&
        familyListAsync.value != null) {
      final matched = familyListAsync.value!.families
          .where((f) => f.id == effectiveFamilyId)
          .cast<Family?>()
          .firstWhere((f) => f != null, orElse: () => null);

      if (matched != null) {
        family = FamilyDetails(
          familyId: matched.id,
          familyName: matched.name,
          level: matched.level,
          expPoints: matched.expPoints,
          ownerName: matched.ownerName,
          ownerAvatar: matched.logo,
          membersCount: matched.membersCount,
          maxMembers: matched.maxMembers,
        );
      }
    }

    // For Create Family pre-fill: use Family from family-list (create data),
    // NOT FamilyDetails (join/profile data with ownerAvatar).
    Family? createFamilyData;
    if (effectiveFamilyId != null &&
        familyListAsync.hasValue &&
        familyListAsync.value != null) {
      final matched = familyListAsync.value!.families
          .where((f) => f.id == effectiveFamilyId)
          .toList();
      createFamilyData = matched.isEmpty ? null : matched.first;
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppAppBar(
        title: "Top Family of the Month",
        backgroundColor: Colors.transparent,
        textColor: AppColor.white,
        actions: [
          if (family != null)
            PopupMenuButton<String>(
              icon: Icon(Icons.menu, color: AppColor.white, size: 26),
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              onSelected: (value) {
                if (value == 'settings') {
                  // Only pass create-room data (Family from family list).
                  // Do NOT use FamilyDetails/join data.
                  final extra = createFamilyData?.toJson();
                  context.push(
                    RoutePath.createFamilyScreen,
                    extra: extra != null && extra.isNotEmpty ? extra : null,
                  );
                } else if (value == 'quit_family') {
                  _showFamilyMenuPopup(
                    context,
                    ref,
                    user: user,
                    family: family,
                  );
                }
              },
              itemBuilder: (context) {
                final isOwner =
                    user != null &&
                    family?.ownerId != null &&
                    user.id == family!.ownerId;
                return [
                  PopupMenuItem<String>(
                    value: 'settings',
                    child: Row(
                      children: [
                        Icon(Icons.settings, color: Colors.black87, size: 20),
                        SizedBox(width: 12),
                        AppText(
                          'Settings',
                          fontSize: 14,
                          color: Colors.black87,
                          fontWeight: FontWeight.w500,
                        ),
                      ],
                    ),
                  ),
                  if (!isOwner)
                    PopupMenuItem<String>(
                      value: 'quit_family',
                      child: Row(
                        children: [
                          Icon(
                            Icons.exit_to_app,
                            color: Colors.black87,
                            size: 20,
                          ),
                          SizedBox(width: 12),
                          AppText(
                            'Quit Family',
                            fontSize: 14,
                            color: Colors.black87,
                            fontWeight: FontWeight.w500,
                          ),
                        ],
                      ),
                    ),
                ];
              },
            ),
        ],
      ),
      body: Container(
        height: ScreenSize.height,
        width: ScreenSize.width,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(
              Assets.assets.images.family.familyBackgrounf.path,
            ),
            fit: BoxFit.fill,
            alignment: Alignment.center,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: Container(
                margin: EdgeInsets.only(top: kToolbarHeight * 1.7),
                child: familyListAsync.when(
                  loading: () => const Center(
                    child: CircularProgressIndicator(color: AppColor.primary),
                  ),
                  error: (err, _) => _FamilyEmptyState(
                    onRefresh: () => _refreshFamilyScreenData(ref),
                    message: 'Failed to load families',
                    content: err.toString(),
                  ),
                  data: (result) {
                    final familyMembers = result.families
                        .asMap()
                        .entries
                        .map((e) => FamilyMember.fromFamily(e.value, e.key + 1))
                        .toList();
                    final topThree = familyMembers.take(3).toList();
                    final restOfFamilies = familyMembers.skip(3).toList();

                    if (familyMembers.isEmpty) {
                      return _FamilyEmptyState(
                        onRefresh: () => _refreshFamilyScreenData(ref),
                        message: result.errorMessage != null
                            ? 'Unable to load families'
                            : null,
                        content:
                            result.errorMessage ??
                            'Start building your family by inviting friends and connecting with others.',
                      );
                    }

                    return _FamilyContent(
                      families: result.families,
                      topThree: topThree,
                      restOfFamilies: restOfFamilies,
                      ref: ref,
                      onRefresh: () => _refreshFamilyScreenData(ref),
                    );
                  },
                ),
              ),
            ),
            _FamilyBottomSection(),
          ],
        ),
      ),
    );
  }
}

class _FamilyEmptyState extends StatelessWidget {
  final Future<void> Function() onRefresh;
  final String? message;
  final String? content;

  const _FamilyEmptyState({
    required this.onRefresh,
    this.message,
    this.content,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: AppColor.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.7,
          child: Center(
            child: NoDataWidget(
              message: message ?? 'No Family Members',
              content:
                  content ??
                  'Start building your family by inviting friends and connecting with others.',
              textColor: AppColor.white,
            ),
          ),
        ),
      ),
    );
  }
}

class _FamilyContent extends ConsumerWidget {
  final List<Family> families;
  final List<FamilyMember> topThree;
  final List<FamilyMember> restOfFamilies;
  final WidgetRef ref;
  final Future<void> Function() onRefresh;

  const _FamilyContent({
    required this.families,
    required this.topThree,
    required this.restOfFamilies,
    required this.ref,
    required this.onRefresh,
  });

  // Image dimensions
  static const double firstPlaceWidth = 0.57;
  static const double firstPlaceHeight = 0.52;
  static const double secondPlaceWidth = 0.27;
  static const double secondPlaceHeight = 0.4;
  static const double thirdPlaceWidth = 0.3;
  static const double thirdPlaceHeight = 0.37;
  static const double lowerOffset = 0.0;

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final user = widgetRef.watch(localUserProvider).value;
    final addMemberState = widgetRef.watch(addFamilyMemberControllerProvider);
    final profileAsync = user != null
        ? widgetRef.watch(visitedUserProfileResponseProvider(user.id))
        : const AsyncValue<UserProfileResponse?>.data(null);
    final profileFamilyId = profileAsync.hasValue
        ? profileAsync.value?.familyDetails?.familyId
        : null;
    final effectiveJoinedFamilyId =
        addMemberState.joinedFamilyId ?? user?.familyId ?? profileFamilyId;

    return RefreshIndicator(
      onRefresh: onRefresh,
      color: AppColor.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          children: [
            GestureDetector(
              onTap: () => context.push(RoutePath.topFamiliesOfMonthScreen),
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AppText(
                      'Top Families of the Month',
                      fontSize: 14,
                      color: AppColor.white,
                      fontWeight: FontWeight.w600,
                    ),
                    SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward_ios,
                      color: AppColor.white.withValues(alpha: 0.8),
                      size: 12,
                    ),
                  ],
                ),
              ),
            ),
            if (topThree.isNotEmpty)
              _buildTopThreeSection(context, effectiveJoinedFamilyId),
            if (restOfFamilies.isNotEmpty) ...[
              Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: restOfFamilies.length,
                  itemBuilder: (context, index) {
                    final familyMember = restOfFamilies[index];
                    final family = families.length > index + 3
                        ? families[index + 3]
                        : null;
                    return _buildFamilyListItem(
                      context,
                      familyMember,
                      family,
                      index + 4,
                      effectiveJoinedFamilyId,
                    );
                  },
                ),
              ),
              SizedBox(height: AppSpacing.bottomPad(context)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTopThreeSection(
    BuildContext context,
    int? effectiveJoinedFamilyId,
  ) {
    final double screenWidth = ScreenSize.width;
    return SizedBox(
      height: screenWidth * 0.65,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (topThree.length > 1 && families.length > 1)
            Positioned(
              left: screenWidth * 0.01,
              bottom: 0,
              child: GestureDetector(
                onTap: () => context.push(
                  RoutePath.familyDetailScreen,
                  extra: {
                    ...families[1].toJson(),
                    'is_own_family': effectiveJoinedFamilyId == families[1].id,
                  },
                ),
                child: _buildPodiumItem(
                  context,
                  topThree[1],
                  2,
                  Assets.assets.images.family.purplePank.path,
                  screenWidth * secondPlaceWidth + 10,
                  screenWidth * secondPlaceHeight,
                ),
              ),
            ),
          if (topThree.length > 2 && families.length > 2)
            Positioned(
              right: screenWidth * 0.01,
              bottom: 0,
              child: GestureDetector(
                onTap: () => context.push(
                  RoutePath.familyDetailScreen,
                  extra: {
                    ...families[2].toJson(),
                    'is_own_family': effectiveJoinedFamilyId == families[2].id,
                  },
                ),
                child: _buildPodiumItem(
                  context,
                  topThree[2],
                  3,
                  Assets.assets.images.family.redPank.path,
                  screenWidth * thirdPlaceWidth + 10,
                  screenWidth * thirdPlaceHeight,
                ),
              ),
            ),
          if (topThree.isNotEmpty && families.isNotEmpty)
            Positioned(
              bottom: screenWidth * lowerOffset,
              child: GestureDetector(
                onTap: () => context.push(
                  RoutePath.familyDetailScreen,
                  extra: {
                    ...families[0].toJson(),
                    'is_own_family': effectiveJoinedFamilyId == families[0].id,
                  },
                ),
                child: _buildPodiumItem(
                  context,
                  topThree[0],
                  1,
                  Assets.assets.images.family.goldPank.path,
                  screenWidth * firstPlaceWidth + 50,
                  screenWidth * firstPlaceHeight + 40,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPodiumItem(
    BuildContext context,
    FamilyMember family,
    int rank,
    String medalImage,
    double imageWidth,
    double imageHeight,
  ) {
    return SizedBox(
      width: imageWidth,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Medal/Badge Image with text overlay
          Stack(
            alignment: Alignment.center,
            children: [
              // Image
              Container(
                width: imageWidth,
                height: imageHeight,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(medalImage),
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              Positioned(
                bottom: imageHeight * 0.64,
                child: Column(
                  children: [
                    Container(
                      width: 60,
                      height: 45,
                      decoration: BoxDecoration(),
                      child: family.avatarUrl != null
                          ? CachedImage(
                              imageUrl: family.avatarUrl!,
                              fit: BoxFit.cover,
                            )
                          : Image.asset(
                              Assets.assets.icons.gender.female.path,
                              fit: BoxFit.cover,
                            ),
                    ),
                  ],
                ),
              ),
              // Text overlay on image
              Positioned(
                bottom: imageHeight * 0.4,
                child: Column(
                  children: [
                    AppGradientText(
                      family.name,
                      gradientType: AppGradientType.whiteGray,
                      // style: TextStyles.body(context).copyWith(
                      //   color: AppColor.white,
                      //   fontWeight: FontWeight.w600,
                      fontSize: 12,
                      // ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              // EXP at bottom of image
              Positioned(
                bottom: imageHeight * 0.3,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.star, color: Colors.yellow, size: 12),
                    SizedBox(width: 4),
                    AppGradientText(
                      '${_formatExp(family.exp)} M',
                      gradientType: AppGradientType.whiteSoftGold,
                      // style: TextStyles.caption(context).copyWith(
                      //   color: Colors.yellow,
                      //   fontWeight: FontWeight.w900,
                      fontSize: 12,
                      // ),
                    ),
                  ],
                ),
              ),
              Positioned(
                bottom: imageHeight * 0.2,
                child: Container(
                  // height: ScreenSize.height*0.015,
                  width: ScreenSize.width * 0.15,
                  decoration: BoxDecoration(
                    gradient: AppColor.goldGradient,
                    border: Border.symmetric(
                      horizontal: BorderSide(color: Colors.white, width: 1),
                    ),
                  ),
                  child: Center(
                    child: AppText(
                      family.familyTag ?? '',
                      style: TextStyles.caption(
                        context,
                      ).copyWith(color: AppColor.white, fontSize: 10),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFamilyListItem(
    BuildContext context,
    FamilyMember familyMember,
    Family? family,
    int rank,
    int? effectiveJoinedFamilyId,
  ) {
    return GestureDetector(
      onTap: family != null
          ? () => context.push(
              RoutePath.familyDetailScreen,
              extra: {
                ...family.toJson(),
                'is_own_family': effectiveJoinedFamilyId == family.id,
              },
            )
          : null,
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: EdgeInsets.only(bottom: AppSpacing.md),
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: AppColor.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColor.white.withValues(alpha: 0.15),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColor.white.withValues(alpha: 0.3),
                  width: 2,
                ),
              ),
              child: ClipOval(
                child: familyMember.avatarUrl != null
                    ? CachedImage(
                        imageUrl: familyMember.avatarUrl!,
                        fit: BoxFit.cover,
                      )
                    : Container(
                        color: AppColor.white.withValues(alpha: 0.2),
                        child: Icon(
                          CupertinoIcons.person_fill,
                          color: AppColor.white,
                          size: 30,
                        ),
                      ),
              ),
            ),

            SizedBox(width: AppSpacing.md),

            // Family Info
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppGradientText(
                        familyMember.name,
                        gradientType: AppGradientType.whiteGray,
                        fontSize: 16,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (familyMember.countryFlag != null) ...[
                        SizedBox(width: AppSpacing.xs),
                        Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColor.white.withValues(alpha: 0.3),
                              width: 1,
                            ),
                          ),
                          child: ClipOval(
                            child: CachedImage(
                              imageUrl: familyMember.countryFlag!,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ],
                      SizedBox(height: AppSpacing.xs),

                      // Family Tag Badge
                      Row(
                        children: [
                          if (familyMember.familyTag != null) ...[
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColor.activeBlue.withValues(
                                  alpha: 0.25,
                                ),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: AppColor.activeBlue.withValues(
                                    alpha: 0.5,
                                  ),
                                  width: 1,
                                ),
                              ),
                              child: AppText(
                                familyMember.familyTag ?? '',
                                style: TextStyles.caption(context).copyWith(
                                  color: AppColor.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                          SizedBox(width: AppSpacing.xl),
                          Row(
                            children: [
                              Icon(Icons.star, color: Colors.yellow, size: 16),
                              SizedBox(width: 6),
                              AppGradientText(
                                "EXP ${_formatExp(familyMember.exp)} M",
                                gradientType: AppGradientType.gold,
                              ),
                            ],
                          ),

                          SizedBox(height: AppSpacing.xs / 2),
                        ],
                      ),
                    ],
                  ),

                  // Row(
                  //   children: [
                  //     Icon(Icons.star, color: Colors.yellow, size: 16),
                  //     SizedBox(width: 6),
                  //     AppGradientText(
                  //       "EXP ${_formatExp(familyMember.exp)} M",
                  //       gradientType: AppGradientType.gold,
                  //     ),
                  //   ],
                  // ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatExp(double exp) {
    if (exp >= 1000) {
      return (exp / 1000).toStringAsFixed(2);
    }
    return exp.toStringAsFixed(2);
  }
}

class _FamilyBottomSection extends ConsumerWidget {
  const _FamilyBottomSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(localUserProvider).value;

    // Bottom section strictly follows profile API:
    // - If profileResponse.familyDetails == null  -> show Create / Join buttons
    // - If profileResponse.familyDetails != null  -> show joined family box
    final profileAsync = user != null
        ? ref.watch(visitedUserProfileResponseProvider(user.id))
        : const AsyncValue<UserProfileResponse?>.data(null);
    final displayFamily = profileAsync.hasValue
        ? profileAsync.value?.familyDetails
        : null;
    final hasJoinedFamily = displayFamily != null;

    return _buildBottomSectionLayout(
      context,
      displayFamily: displayFamily,
      hasJoinedFamily: hasJoinedFamily,
    );
  }

  Widget _buildBottomSectionLayout(
    BuildContext context, {
    required FamilyDetails? displayFamily,
    required bool hasJoinedFamily,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 25),
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: AppColor.white.withValues(alpha: 0.1),
        border: Border(
          top: BorderSide(
            color: AppColor.white.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          if (displayFamily != null) ...[
            GestureDetector(
              onTap: () {
                context.push(
                  RoutePath.familyDetailScreen,
                  extra: {
                    ...displayFamily.toFamilyJson(),
                    'is_own_family': true,
                  },
                );
              },
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColor.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColor.white.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  children: [
                    if (displayFamily.ownerAvatar != null &&
                        displayFamily.ownerAvatar!.isNotEmpty)
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColor.white, width: 2),
                        ),
                        child: ClipOval(
                          child: CachedImage(
                            imageUrl: displayFamily.ownerAvatar!,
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
                    SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText(
                            'Your family',
                            style: TextStyles.caption(
                              context,
                            ).copyWith(color: Colors.white70, fontSize: 10),
                          ),
                          AppText(
                            displayFamily.familyName,
                            style: TextStyles.body(context).copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (displayFamily.membersCount != null &&
                              displayFamily.maxMembers != null)
                            Row(
                              children: [
                                Icon(
                                  Icons.person_outline,
                                  size: 12,
                                  color: Colors.white70,
                                ),
                                SizedBox(width: 4),
                                AppText(
                                  '${displayFamily.membersCount}/${displayFamily.maxMembers}',
                                  style: TextStyles.caption(context).copyWith(
                                    color: Colors.white70,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          if (displayFamily.ownerName != null)
                            AppText(
                              'Owner: ${displayFamily.ownerName}',
                              style: TextStyles.caption(
                                context,
                              ).copyWith(color: Colors.white70, fontSize: 10),
                            ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios,
                      color: Colors.white70,
                      size: 14,
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (!hasJoinedFamily) ...[
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    text: 'Create',
                    onPressed: () {
                      context.push(RoutePath.createFamilyScreen);
                    },
                    isEnabled: true,
                    gradientColors: [
                      Color(0xFFFFFFFF),
                      Color(0xFFF5F6F8),
                      Color(0xFFE9EDF2),
                    ],
                    textColor: Colors.black,
                    height: 40,
                    borderRadius: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: AppButton(
                    text: 'Join',
                    onPressed: () {
                      context.push(RoutePath.joinFamilyScreen);
                    },
                    isEnabled: true,
                    gradientColors: [
                      Color(0xFFFFE7A3),
                      Color(0xFFFFC857),
                      Color(0xFFFFA000),
                    ],
                    textColor: Colors.black,
                    height: 40,
                    borderRadius: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.md),
            AppGradientText(
              'You have not joined the family yet. Please create or join it first',
              gradientType: AppGradientType.gold,
              fontSize: 10,
              textAlign: TextAlign.center,
            ),
          ] else ...[
            SizedBox(height: AppSpacing.sm),
            AppGradientText(
              'Tap family box to view details',
              gradientType: AppGradientType.gold,
              fontSize: 10,
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

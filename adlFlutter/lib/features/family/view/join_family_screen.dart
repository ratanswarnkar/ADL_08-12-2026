import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/family/models/add_family_member_request.dart';
import 'package:grandMastii/features/family/models/family.dart';
import 'package:grandMastii/features/auth/data_source/auth_local_data_source.dart';
import 'package:grandMastii/features/family/providers/add_family_member_provider.dart';
import 'package:go_router/go_router.dart';
import 'package:grandMastii/features/family/providers/family_list_provider.dart';
import 'package:grandMastii/features/profile/models/user_profile_response.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/profile/repository/profile_repository.dart';
import 'package:grandMastii/features/social_media/providers/visited_user_profile_provider.dart';
import 'package:grandMastii/generated/assets.dart';
import 'package:grandMastii/shared/widgets/app_app_bar.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:grandMastii/shared/widgets/no_data_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class JoinFamilyScreen extends ConsumerWidget {
  const JoinFamilyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final familyListAsync = ref.watch(familyListWithRefreshProvider);
    final addMemberState = ref.watch(addFamilyMemberControllerProvider);
    final user = ref.watch(localUserProvider).value;
    final profileAsync = user != null
        ? ref.watch(visitedUserProfileResponseProvider(user.id))
        : const AsyncValue<UserProfileResponse?>.data(null);
    // When profile has loaded and FamilyDetails is null (e.g. after quit), show "join us" everywhere.
    final int? effectiveJoinedFamilyId = profileAsync.hasValue
        ? (profileAsync.value?.familyDetails?.familyId ??
              addMemberState.joinedFamilyId)
        : (addMemberState.joinedFamilyId ?? user?.familyId);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppAppBar(
        title: 'join the family',
        backgroundColor: Colors.transparent,
        textColor: AppColor.white,
        actions: [
          IconButton(
            onPressed: () {},
            icon: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColor.white, width: 1.5),
              ),
              child: Center(
                child: AppText(
                  '?',
                  color: AppColor.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Container(
        height: ScreenSize.height,
        width: ScreenSize.width,
        decoration: BoxDecoration(
          color: Colors.black,
          image: DecorationImage(
            image: AssetImage(Assets.assets.images.family.familySecBack.path),
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),
        ),
        child: Column(
          children: [
            // SizedBox(height: kToolbarHeight * 1.5),
            _buildTopBanner(),
            SizedBox(height: kToolbarHeight * 0.4),
            Expanded(
              child: familyListAsync.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(color: AppColor.primary),
                ),
                error: (_, __) => _buildEmptyState(
                  context,
                  onRefresh: () async {
                    ref
                        .read(familyListRefreshProvider.notifier)
                        .update((s) => s + 1);
                    await ref.read(familyListWithRefreshProvider.future);
                  },
                  message: 'Unable to load families',
                ),
                data: (result) {
                  if (result.families.isEmpty) {
                    return _buildEmptyState(
                      context,
                      onRefresh: () async {
                        ref
                            .read(familyListRefreshProvider.notifier)
                            .update((s) => s + 1);
                        await ref.read(familyListWithRefreshProvider.future);
                      },
                      message: result.errorMessage ?? 'No families available',
                    );
                  }
                  return RefreshIndicator(
                    onRefresh: () async {
                      ref
                          .read(familyListRefreshProvider.notifier)
                          .update((s) => s + 1);
                      await ref.read(familyListWithRefreshProvider.future);
                    },
                    color: AppColor.primary,
                    child: ListView.builder(
                      padding: EdgeInsets.only(
                        left: AppSpacing.md,
                        right: AppSpacing.md,
                        bottom: AppSpacing.bottomPad(context) + AppSpacing.lg,
                      ),
                      itemCount: result.families.length,
                      itemExtent: 120,
                      itemBuilder: (context, index) {
                        final family = result.families[index];
                        return _FamilyCard(
                          family: family,
                          joinedFamilyId: effectiveJoinedFamilyId,
                          joiningFamilyId: addMemberState.joiningFamilyId,
                          onCardTap: () {
                            context.push(
                              RoutePath.familyDetailScreen,
                              extra: {
                                ...family.toJson(),
                                'is_own_family':
                                    effectiveJoinedFamilyId == family.id,
                              },
                            );
                          },
                          onJoin: () => _onJoinFamily(context, ref, family),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBanner() {
    return SizedBox(
      width: double.infinity,
      height: ScreenSize.width * 0.5,
      child: Image.asset(
        'assets/images/family/join_family_banner.png',
        fit: BoxFit.cover,
      ),
    );
  }

  Widget _buildEmptyState(
    BuildContext context, {
    required Future<void> Function() onRefresh,
    required String message,
  }) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: AppColor.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.5,
          child: Center(
            child: NoDataWidget(
              message: message,
              content: 'Pull down to refresh',
              textColor: AppColor.white,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _onJoinFamily(
    BuildContext context,
    WidgetRef ref,
    Family family,
  ) async {
    debugPrint('[JoinFamily] _onJoinFamily called for family ${family.id}');
    final user = ref.read(localUserProvider).value;
    if (user == null) {
      debugPrint('[JoinFamily] User is null, cannot join');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please login to join a family'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    debugPrint(
      '[JoinFamily] Calling addFamilyMember API: familyId=${family.id}, userId=${user.id}',
    );
    final controller = ref.read(addFamilyMemberControllerProvider.notifier);
    final success = await controller.addFamilyMember(
      AddFamilyMemberRequest(familyId: family.id, userId: user.id),
    );
    debugPrint('[JoinFamily] API result: success=$success');

    if (!context.mounted) return;
    if (success) {
      // Persist familyId to local DB immediately so it survives app refresh
      final updatedUser = user.copyWith(familyId: family.id);
      await AuthLocalDataSource().saveUser(updatedUser);
      // Refresh profile so full profile (familyDetails etc) is in sync
      final profileRepo = ProfileRepository();
      await profileRepo.fetchAndSaveProfile(
        user.id,
        user.id,
        forceRefresh: true,
      );
      if (context.mounted) {
        ref.invalidate(localUserProvider);
        ref.read(familyListRefreshProvider.notifier).update((s) => s + 1);
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Joined ${family.name}!'),
            backgroundColor: Colors.green,
          ),
        );
        // Navigate to family screen after successful join
        context.go(RoutePath.familyScreen);
      }
    } else {
      final errState = ref.read(addFamilyMemberControllerProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errState.errorMessage ?? 'Failed to join family'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

class _FamilyCard extends StatelessWidget {
  final Family family;
  final int? joinedFamilyId;
  final int? joiningFamilyId;
  final VoidCallback onCardTap;
  final VoidCallback onJoin;

  const _FamilyCard({
    required this.family,
    required this.joinedFamilyId,
    required this.joiningFamilyId,
    required this.onCardTap,
    required this.onJoin,
  });

  @override
  Widget build(BuildContext context) {
    final hasJoined = joinedFamilyId == family.id;
    final isJoining = joiningFamilyId == family.id;
    final alreadyInSomeFamily = joinedFamilyId != null && !hasJoined;

    return Container(
      margin: EdgeInsets.only(bottom: AppSpacing.sm),
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColor.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColor.white.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: onCardTap,
              behavior: HitTestBehavior.opaque,
              child: Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColor.gold.withValues(alpha: 0.5),
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(11),
                      child: family.logo != null
                          ? CachedImage(
                              imageUrl: family.logo!,
                              fit: BoxFit.cover,
                            )
                          : Container(
                              color: AppColor.white.withValues(alpha: 0.2),
                              child: Icon(
                                Icons.group,
                                color: AppColor.white,
                                size: 32,
                              ),
                            ),
                    ),
                  ),
                  SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: AppGradientText(
                                family.name,
                                gradientType: AppGradientType.whiteGray,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            SizedBox(width: AppSpacing.xs),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColor.activeBlue.withValues(
                                  alpha: 0.4,
                                ),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: AppColor.gold.withValues(alpha: 0.5),
                                ),
                              ),
                              child: AppText(
                                'Lvl ${family.level}',
                                fontSize: 10,
                                color: AppColor.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: AppSpacing.xs),
                        AppText(
                          'Owner: ${family.ownerName}',
                          fontSize: 12,
                          color: AppColor.white.withValues(alpha: 0.8),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: AppSpacing.sm),
                        Row(
                          children: [
                            Icon(
                              Icons.people,
                              size: 14,
                              color: AppColor.white.withValues(alpha: 0.8),
                            ),
                            SizedBox(width: 4),
                            AppText(
                              '${family.membersCount}/${family.maxMembers}',
                              fontSize: 12,
                              color: AppColor.white.withValues(alpha: 0.9),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: AppSpacing.sm),
          GestureDetector(
            onTap: () {
              if (!hasJoined && !isJoining && !alreadyInSomeFamily) {
                onJoin();
              }
            },
            behavior: HitTestBehavior.opaque,
            child: AppButton(
              text: hasJoined
                  ? 'Applied'
                  : (isJoining ? 'joining...' : 'join us'),
              onPressed: hasJoined || isJoining || alreadyInSomeFamily
                  ? () {}
                  : onJoin,
              isEnabled: !hasJoined && !isJoining && !alreadyInSomeFamily,
              color: hasJoined ? Colors.grey : const Color(0xFF2DD4BF),
              disableColor: alreadyInSomeFamily
                  ? const Color(0xFF2DD4BF)
                  : null,
              textColor: Colors.white,
              height: 36,
              borderRadius: 18,
              fontWeight: FontWeight.w600,
              icon: (hasJoined || isJoining) ? null : Icons.add,
              iconAlign: 'left',
            ),
          ),
        ],
      ),
    );
  }
}

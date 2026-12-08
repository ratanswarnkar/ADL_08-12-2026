import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/app_sizing.dart';
import '../../../../core/utils/app_spacing.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/color_const.dart';
import '../../../../shared/widgets/app_text.dart';
import '../../../../shared/widgets/cached_image.dart';
import '../../../profile/providers/local_user_provider.dart';
import '../providers/agency_details_provider.dart';

class AgencyTabContent extends ConsumerWidget {
  const AgencyTabContent({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(localUserProvider);
    final agencyDetails = ref.watch(agencyDetailsProvider).asData?.value;

    return userAsync.when(
      data: (user) {
        // Prefer freshly fetched agency details over stale local cache.
        final displayUser = agencyDetails != null
            ? user?.copyWith(myAgency: agencyDetails)
            : user;

        return SingleChildScrollView(
          padding: EdgeInsets.only(
            left: AppSpacing.md,
            right: AppSpacing.md,
            top: AppSpacing.sm,
            bottom: AppSpacing.bottomPad(context),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (displayUser?.myAgency?.isPending == true) ...[
                _PendingAgencyBanner(user: displayUser),
                AppSpacing.sizedBoxMd,
              ],
              // Agency Header Card
              _AgencyHeaderCard(user: displayUser),
              AppSpacing.sizedBoxLg,

              // Agent and Admin Sections
              Row(
                children: [
                  Expanded(child: _AgentSection(user: displayUser)),
                  AppSpacing.sizedBoxMd,
                  Expanded(child: _AdminSection()),
                ],
              ),
              AppSpacing.sizedBoxLg,

              // Ranking Section
              _RankingSection(),
              AppSpacing.sizedBoxLg,

              // SS Agency Data Section
              _AgencyDataSection(),
              AppSpacing.sizedBoxLg,

              // Personal Section
              _PersonalSection(user: displayUser),
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => Center(
        child: AppText('Error loading data', style: TextStyles.body(context)),
      ),
    );
  }
}

class _PendingAgencyBanner extends StatelessWidget {
  final dynamic user;

  const _PendingAgencyBanner({this.user});

  @override
  Widget build(BuildContext context) {
    final agency = user?.myAgency;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.hourglass_top, color: Colors.orange.shade700),
              AppSpacing.sizedBoxSm,
              Expanded(
                child: AppText(
                  'Agency pending approval',
                  style: TextStyles.body1(context).copyWith(
                    color: Colors.orange.shade800,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          AppSpacing.sizedBoxSm,
          AppText(
            agency?.agencyName ?? 'Your agency',
            style: TextStyles.body(context).copyWith(fontWeight: FontWeight.w500),
          ),
          if ((agency?.agencyCode ?? '').toString().isNotEmpty)
            AppText(
              'Code: ${agency.agencyCode}',
              style: TextStyles.caption(context).copyWith(color: Colors.grey.shade700),
            ),
          if ((agency?.email ?? '').toString().isNotEmpty)
            AppText(
              'Email: ${agency.email}',
              style: TextStyles.caption(context).copyWith(color: Colors.grey.shade700),
            ),
          if ((agency?.agencyContactWhatsapp ?? '').toString().isNotEmpty)
            AppText(
              'WhatsApp: ${agency.agencyContactWhatsapp}',
              style: TextStyles.caption(context).copyWith(color: Colors.grey.shade700),
            ),
          AppText(
            'Pay mode: ${agency?.payMode ?? 'bank'}',
            style: TextStyles.caption(context).copyWith(color: Colors.grey.shade700),
          ),
        ],
      ),
    );
  }
}

class _AgencyHeaderCard extends StatelessWidget {
  final dynamic user;

  const _AgencyHeaderCard({this.user});

  @override
  Widget build(BuildContext context) {
    ScreenSize.init(context);
    final iconSize = ScreenSize.width / 4.5;
    final agency = user?.myAgency;
    final memberCount = agency?.approvedMembers ?? 0;

    return Container(
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF8B6914), // Dark brown/gold
            Color(0xFFD4AF37), // Gold
            Color(0xFF8B6914), // Dark brown/gold
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // SSS Icon with gradient
          Container(
            width: iconSize,
            height: iconSize,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [
                      Colors.pink,
                      Colors.purple,
                      Colors.yellow,
                      Colors.green,
                    ],
                  ).createShader(bounds),
                  blendMode: BlendMode.srcATop,
                  child: Text(
                    'SSS',
                    style: TextStyles.heading2(context).copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: AspectSize.scale(context, 24),
                    ),
                  ),
                ),
                AppSpacing.sizedBoxXs,
                AppText(
                  (agency?.agencyName ?? 'AGENCY').toString().toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.caption(context).copyWith(
                    color: Colors.white,
                    fontSize: AspectSize.scale(context, 10),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          AppSpacing.sizedBoxMd,
          // Agency Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  agency?.agencyName ?? 'My Agency',
                  style: TextStyles.heading2(
                    context,
                  ).copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                ),
                AppSpacing.sizedBoxXs,
                AppText(
                  'Agency ID: ${agency?.id ?? '--'}',
                  style: TextStyles.body(context).copyWith(color: Colors.white),
                ),
                if ((agency?.agencyCode ?? '').toString().isNotEmpty) ...[
                  AppSpacing.sizedBoxXs,
                  AppText(
                    'Code: ${agency.agencyCode}',
                    style: TextStyles.body(context).copyWith(color: Colors.white),
                  ),
                ],
                AppSpacing.sizedBoxXs,
                Row(
                  children: [
                    Icon(
                      Icons.person,
                      size: AspectSize.scale(context, 16),
                      color: Colors.white,
                    ),
                    AppSpacing.sizedBoxXs,
                    AppText(
                      '$memberCount',
                      style: TextStyles.body(
                        context,
                      ).copyWith(color: Colors.white),
                    ),
                    if (agency?.isPending == true) ...[
                      AppSpacing.sizedBoxSm,
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade600,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: AppText(
                          'PENDING',
                          style: TextStyles.caption(context).copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          // Large SS letters
          AppText(
            'SS',
            style: TextStyles.heading1(context).copyWith(
              color: Color(0xFFD4AF37),
              fontWeight: FontWeight.bold,
              fontSize: AspectSize.scale(context, 48),
            ),
          ),
        ],
      ),
    );
  }
}

class _AgentSection extends StatelessWidget {
  final dynamic user;

  const _AgentSection({this.user});

  @override
  Widget build(BuildContext context) {
    ScreenSize.init(context);
    final avatarSize = ScreenSize.width / 10;

    return Container(
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColor.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            'Agent',
            style: TextStyles.heading4(
              context,
            ).copyWith(fontWeight: FontWeight.bold),
          ),
          AppSpacing.sizedBoxMd,
          Row(
            children: [
              // Profile picture with MR logo
              Container(
                width: avatarSize,
                height: avatarSize,
                decoration: BoxDecoration(
                  color: Colors.black,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: AppText(
                    'MR',
                    style: TextStyles.body(context).copyWith(
                      color: Color(0xFFD4AF37),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              AppSpacing.sizedBoxMd,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      user?.myAgency?.agencyName ?? 'MIR БЕУ',
                      style: TextStyles.viewAllBtn(context).copyWith(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    AppSpacing.sizedBoxXs,
                    AppText(
                      'ID:${user?.myAgency?.id ?? '149149'}',
                      style: TextStyles.body1(
                        context,
                      ).copyWith(color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AdminSection extends StatelessWidget {
  const _AdminSection();

  @override
  Widget build(BuildContext context) {
    ScreenSize.init(context);
    final avatarSize = ScreenSize.width / 10;
    final avatarRadius = avatarSize / 2;

    return Container(
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColor.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            'Admin',
            style: TextStyles.heading4(
              context,
            ).copyWith(fontWeight: FontWeight.bold),
          ),
          AppSpacing.sizedBoxMd,
          Row(
            children: [
              // First admin - MR logo
              Container(
                width: avatarSize,
                height: avatarSize,
                decoration: BoxDecoration(
                  color: Colors.black,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: AppText(
                    'MR',
                    style: TextStyles.body(context).copyWith(
                      color: Color(0xFFD4AF37),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              AppSpacing.sizedBoxSm,
              // Second admin - placeholder avatar
              CircleAvatar(
                radius: avatarRadius,
                backgroundColor: Colors.grey.shade300,
                child: Icon(
                  Icons.person,
                  size: AspectSize.scale(context, 20),
                  color: Colors.grey.shade600,
                ),
              ),
              AppSpacing.sizedBoxSm,
              // Third admin - placeholder avatar
              CircleAvatar(
                radius: avatarRadius,
                backgroundColor: Colors.grey.shade300,
                child: Icon(
                  Icons.person,
                  size: AspectSize.scale(context, 20),
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RankingSection extends StatelessWidget {
  const _RankingSection();

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        // Navigate to ranking page
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          vertical: AppSpacing.md,
          horizontal: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: AppColor.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            AppText(
              'Ranking',
              style: TextStyles.heading4(
                context,
              ).copyWith(fontWeight: FontWeight.bold),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: AspectSize.scale(context, 16),
              color: Colors.grey.shade600,
            ),
          ],
        ),
      ),
    );
  }
}

class _AgencyDataSection extends StatelessWidget {
  const _AgencyDataSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header with green bar
        Row(
          children: [
            Container(
              width: AspectSize.scale(context, 4),
              height: AspectSize.scale(context, 20),
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            AppSpacing.sizedBoxSm,
            AppText(
              'SS Agency Data',
              style: TextStyles.heading4(
                context,
              ).copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        AppSpacing.sizedBoxMd,
        Container(
          padding: EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColor.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                'Current Agency Lv:SS',
                style: TextStyles.body(
                  context,
                ).copyWith(fontWeight: FontWeight.bold),
              ),
              AppSpacing.sizedBoxMd,
              Row(
                children: [
                  Icon(
                    Icons.help_outline,
                    size: AspectSize.scale(context, 16),
                    color: Colors.grey.shade600,
                  ),
                  AppSpacing.sizedBoxXs,
                  Expanded(
                    child: AppText(
                      'Agency total energy point',
                      style: TextStyles.body(context),
                    ),
                  ),
                ],
              ),
              AppSpacing.sizedBoxSm,
              // Progress bar
              Container(
                height: AspectSize.scale(context, 8),
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(
                    AspectSize.scale(context, 4),
                  ),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: 1.0, // Full progress (exceeded target)
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.blue,
                      borderRadius: BorderRadius.circular(
                        AspectSize.scale(context, 4),
                      ),
                    ),
                  ),
                ),
              ),
              AppSpacing.sizedBoxSm,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AppText(
                    'SS(1,80,00,000)',
                    style: TextStyles.body1(
                      context,
                    ).copyWith(color: Colors.grey.shade600),
                  ),
                  AppText(
                    'SS(3,96,60,210)',
                    style: TextStyles.body1(
                      context,
                    ).copyWith(color: Colors.grey.shade600),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PersonalSection extends StatelessWidget {
  final dynamic user;

  const _PersonalSection({this.user});

  @override
  Widget build(BuildContext context) {
    ScreenSize.init(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header with green bar
        Row(
          children: [
            Container(
              width: AspectSize.scale(context, 4),
              height: AspectSize.scale(context, 20),
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            AppSpacing.sizedBoxSm,
            AppText(
              'Personal',
              style: TextStyles.heading4(
                context,
              ).copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        AppSpacing.sizedBoxMd,
        // User profile card
        Container(
          padding: EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColor.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              // Profile picture
              (user?.avatarUrl != null && user!.avatarUrl!.isNotEmpty)
                  ? CachedCircleAvatar(
                      imageUrl: user.avatarUrl!,
                      radius: ScreenSize.width / 10,
                    )
                  : CircleAvatar(
                      radius: ScreenSize.width / 10,
                      backgroundColor: Colors.grey.shade300,
                      child: Icon(
                        Icons.person,
                        size: AspectSize.scale(context, 35),
                        color: Colors.grey.shade600,
                      ),
                    ),
              AppSpacing.sizedBoxMd,
              // User info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: AppText(
                            user?.myAgency?.agencyName ??
                                user?.name ??
                                user?.username ??
                                'Guest',
                            style: TextStyles.heading3(
                              context,
                            ).copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                        // Badge icons
                        Container(
                          width: AspectSize.scale(context, 24),
                          height: AspectSize.scale(context, 24),
                          decoration: BoxDecoration(
                            color: Colors.purple.shade300,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.star,
                            size: AspectSize.scale(context, 14),
                            color: Colors.white,
                          ),
                        ),
                        AppSpacing.sizedBoxXs,
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: AspectSize.scale(context, 6),
                            vertical: AspectSize.scale(context, 2),
                          ),
                          decoration: BoxDecoration(
                            color: Color(0xFFD4AF37), // Gold
                            borderRadius: BorderRadius.circular(
                              AspectSize.scale(context, 8),
                            ),
                          ),
                          child: AppText(
                            '10',
                            style: TextStyles.caption(context).copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: AspectSize.scale(context, 10),
                            ),
                          ),
                        ),
                      ],
                    ),
                    AppSpacing.sizedBoxXs,
                    AppText(
                      'ID:${user?.id ?? '--'}',
                      style: TextStyles.body(
                        context,
                      ).copyWith(color: Colors.grey.shade600),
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
}

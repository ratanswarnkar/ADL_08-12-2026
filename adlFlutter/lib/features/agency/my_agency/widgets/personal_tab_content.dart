import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';

import '../../../../core/utils/app_spacing.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/color_const.dart';
import '../../../../shared/widgets/app_text.dart';
import '../../../../shared/widgets/cached_image.dart';
import '../../../profile/providers/local_user_provider.dart';
import '../providers/quit_agency_provider.dart';
import '../utils/agency_navigation.dart';
import '../utils/agency_ownership.dart';

class PersonalTabContent extends ConsumerWidget {
  const PersonalTabContent({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(localUserProvider);
    final quitState = ref.watch(quitAgencyProvider);

    ref.listen<QuitAgencyState>(quitAgencyProvider, (previous, next) {
      if (next.error != null && next.error != previous?.error) {
        showErrorMessage(context, next.error!);
      }
      if (next.isSuccess && !(previous?.isSuccess ?? false)) {
        showSuccessMessage(context, next.message ?? 'Left agency');
        navigateBackToProfile(context, ref);
        ref.read(quitAgencyProvider.notifier).reset();
      }
    });

    return userAsync.when(
      data: (user) {
        final agency = user?.myAgency;
        final agencyId = user?.agencyId ?? agency?.id ?? 0;
        final showQuit =
            user != null &&
            agencyId > 0 &&
            !isAgencyOwner(userId: user.id, myAgency: agency);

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
            // Personal data section header
            _SectionHeader(title: 'Personal data'),
            AppSpacing.sizedBoxMd,

            // User profile card
            _UserProfileCard(user: user),
            AppSpacing.sizedBoxLg,

            // Today's Data
            _SectionHeader(title: "Today's Data"),
            AppSpacing.sizedBoxMd,
            Row(
              children: [
                Expanded(
                  child: _DataCard(
                    value: '0',
                    label: 'normal energy point',
                    backgroundColor: Colors.purple.shade100,
                  ),
                ),
                AppSpacing.sizedBoxSm,
                Expanded(
                  child: _DataCard(
                    value: '0h0min',
                    label: 'Working time',
                    backgroundColor: Colors.grey.shade200,
                  ),
                ),
              ],
            ),
            AppSpacing.sizedBoxLg,

            // This week's data
            _SectionHeader(title: "This week's data"),
            AppSpacing.sizedBoxMd,
            Row(
              children: [
                Expanded(
                  child: _DataCard(
                    value: '0',
                    label: 'normal energy point',
                    backgroundColor: Colors.purple.shade100,
                  ),
                ),
                AppSpacing.sizedBoxSm,
                Expanded(
                  child: _DataCard(
                    value: '0h0min',
                    label: 'Working time',
                    backgroundColor: Colors.grey.shade200,
                  ),
                ),
                AppSpacing.sizedBoxSm,
                Expanded(
                  child: _DataCard(
                    value: '0',
                    label: 'Validity Days',
                    backgroundColor: Colors.grey.shade200,
                    icon: Icons.calendar_today,
                  ),
                ),
              ],
            ),
            AppSpacing.sizedBoxLg,

            // This month's data
            _MonthDataSection(),
            if (showQuit) ...[
              AppSpacing.sizedBoxLg,
              AppButton(
                isEnabled: !quitState.isLoading,
                isLoading: quitState.isLoading,
                text: 'Quit Agency',
                color: Colors.red.shade600,
                onPressed: () {
                  showDialog<void>(
                    context: context,
                    builder: (dialogContext) {
                      return AlertDialog(
                        title: const Text('Quit Agency'),
                        content: const Text(
                          'Are you sure you want to quit this agency?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(dialogContext).pop(),
                            child: const Text('Cancel'),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              Navigator.of(dialogContext).pop();
                              ref.read(quitAgencyProvider.notifier).quitAgency(
                                    userId: user.id,
                                    agencyId: agencyId,
                                  );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red.shade600,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Quit'),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ],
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

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: Colors.green,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        AppSpacing.sizedBoxSm,
        AppText(
          title,
          style: TextStyles.heading4(
            context,
          ).copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

class _UserProfileCard extends StatelessWidget {
  final dynamic user;

  const _UserProfileCard({this.user});

  @override
  Widget build(BuildContext context) {
    final userName = user?.name ?? user?.username ?? 'Guest';
    final userId = user?.id ?? '--';
    final avatarUrl = user?.avatarUrl ?? '';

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
      child: Row(
        children: [
          // Profile picture
          avatarUrl.isNotEmpty
              ? CachedCircleAvatar(imageUrl: avatarUrl, radius: 35)
              : CircleAvatar(
                  radius: 35,
                  backgroundColor: Colors.grey.shade300,
                  child: Icon(
                    Icons.person,
                    size: 35,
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
                        userName,
                        style: TextStyles.heading3(
                          context,
                        ).copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                    // Badge icons
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: Colors.purple.shade300,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.star, size: 14, color: Colors.white),
                    ),
                    AppSpacing.sizedBoxXs,
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.cyan.shade400,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: AppText(
                        '10',
                        style: TextStyles.caption(context).copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
                AppSpacing.sizedBoxXs,
                AppText(
                  'ID:$userId',
                  style: TextStyles.body(
                    context,
                  ).copyWith(color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DataCard extends StatelessWidget {
  final String value;
  final String label;
  final Color backgroundColor;
  final IconData? icon;

  const _DataCard({
    required this.value,
    required this.label,
    required this.backgroundColor,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null)
            Row(
              children: [
                Icon(icon, size: 20, color: Colors.grey.shade700),
                AppSpacing.sizedBoxXs,
                AppText(
                  value,
                  style: TextStyles.heading3(
                    context,
                  ).copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            )
          else
            AppText(
              value,
              style: TextStyles.heading3(
                context,
              ).copyWith(fontWeight: FontWeight.bold),
            ),
          AppSpacing.sizedBoxXs,
          AppText(
            label,
            style: TextStyles.body1(
              context,
            ).copyWith(color: Colors.grey.shade700),
          ),
        ],
      ),
    );
  }
}

class _MonthDataSection extends StatelessWidget {
  const _MonthDataSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(title: "This month's data"),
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
                '01-01-01-15',
                style: TextStyles.body(
                  context,
                ).copyWith(color: Colors.grey.shade600),
              ),
              AppSpacing.sizedBoxSm,
              AppText('Normal salary:0', style: TextStyles.body(context)),
              AppSpacing.sizedBoxSm,
              Row(
                children: [
                  AppText(
                    'Normal energy point Lv.0',
                    style: TextStyles.body(context),
                  ),
                  AppSpacing.sizedBoxXs,
                  Icon(
                    Icons.help_outline,
                    size: 16,
                    color: Colors.grey.shade600,
                  ),
                ],
              ),
              AppSpacing.sizedBoxSm,
              // Progress bar
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: 0.01, // Very small progress
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.blue,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
              AppSpacing.sizedBoxSm,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AppText(
                    'Next level need 23,839.5',
                    style: TextStyles.body1(
                      context,
                    ).copyWith(color: Colors.grey.shade600),
                  ),
                  AppText(
                    'Next:4',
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

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';

import '../../../../core/utils/color_const.dart';
import '../../../profile/providers/local_user_provider.dart';
import '../providers/agency_dashboard_provider.dart';
import '../providers/agency_members_provider.dart';
import '../providers/quit_agency_provider.dart';
import '../utils/agency_navigation.dart';
import '../utils/agency_ownership.dart';

class PersonalTab extends ConsumerWidget {
  const PersonalTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardAsync = ref.watch(agencyDashboardProvider);
    final membersState = ref.watch(agencyMembersProvider);
    final quitState = ref.watch(quitAgencyProvider);
    final currentUser = ref.watch(localUserProvider).asData?.value;

    ref.listen<QuitAgencyState>(quitAgencyProvider, (previous, next) {
      if (next.error != null && next.error != previous?.error) {
        showErrorMessage(context, next.error!);
      }

      if (next.isSuccess && next.isSuccess != (previous?.isSuccess ?? false)) {
        showSuccessMessage(context, next.message ?? 'Agency quit successfully');
        navigateBackToProfile(context, ref);
        ref.read(quitAgencyProvider.notifier).reset();
      }
    });

    return RefreshIndicator(
      onRefresh: () => ref.read(agencyDashboardProvider.notifier).refresh(),
      child: dashboardAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 40),
            Icon(Icons.error_outline, color: Colors.red.shade300, size: 42),
            const SizedBox(height: 10),
            AppText(
              error.toString(),
              textAlign: TextAlign.center,
              color: Colors.grey.shade700,
            ),
            const SizedBox(height: 14),
            OutlinedButton(
              onPressed: () =>
                  ref.read(agencyDashboardProvider.notifier).refresh(),
              child: const Text('Retry'),
            ),
          ],
        ),
        data: (dashboard) {
          final agencyId = dashboard.agency.agencyId;
          if (agencyId > 0 &&
              (membersState.agencyId != agencyId ||
                  (membersState.members.isEmpty && !membersState.isLoading))) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ref.read(agencyMembersProvider.notifier).loadMembers(agencyId);
            });
          }

          final myAgency = currentUser?.myAgency;
          final isOwner = isAgencyOwner(
            userId: currentUser?.id,
            dashboard: dashboard,
            membersState: membersState,
            myAgency: myAgency,
          );
          final canViewAdminFinancials =
              isOwner ||
              membersState.canViewAdminFinancials(currentUser?.id);
          // Owners cannot quit their own agency.
          final showQuitButton = currentUser != null && !isOwner;

          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: AppText(
                  _dateTimeStamp(),
                  fontSize: 11,
                  color: Colors.grey.shade500,
                ),
              ),
              const SizedBox(height: 8),

              // ---- Shared agency overview (everyone) ----
              _sectionHeading('Agency overview'),
              const SizedBox(height: 10),
              _whiteCard(
                child: Column(
                  children: [
                    _salaryRow(
                      'Agency',
                      dashboard.agency.agencyName.isNotEmpty
                          ? dashboard.agency.agencyName
                          : '—',
                    ),
                    _salaryRow(
                      'Code',
                      dashboard.agency.agencyCode.isNotEmpty
                          ? dashboard.agency.agencyCode
                          : '—',
                    ),
                    _salaryRow(
                      'Status',
                      dashboard.agencyStatus.isNotEmpty
                          ? dashboard.agencyStatus
                          : dashboard.agency.status,
                    ),
                    _salaryRow('Members', '${dashboard.agency.totalAnchors}'),
                    _salaryRow(
                      'Ranking',
                      dashboard.ranking != null
                          ? '#${dashboard.ranking}'
                          : '—',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _whiteCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppText(
                      'This month',
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _statBox(
                          value: dashboard.monthlyEarnings.hostIncome,
                          label: 'Host income',
                          icon: Icons.person_outline,
                        ),
                        if (canViewAdminFinancials) ...[
                          const SizedBox(width: 10),
                          _statBox(
                            value: dashboard.monthlyEarnings.agencyIncome,
                            label: 'Agency income',
                            icon: Icons.account_balance_wallet_outlined,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    _salaryRow(
                      'Host Superbeans',
                      dashboard.monthlyEarnings.hostIncomeSuperbeans,
                    ),
                    _salaryRow(
                      'Host USD',
                      '\$${dashboard.monthlyEarnings.hostIncomeDollar}',
                    ),
                    if (canViewAdminFinancials) ...[
                      _salaryRow(
                        'Agency Superbeans',
                        dashboard.monthlyEarnings.agencyIncomeSuperbeans,
                      ),
                      _salaryRow(
                        'Agency USD',
                        '\$${dashboard.monthlyEarnings.agencyIncomeDollar}',
                      ),
                      _salaryRow(
                        'Superbeans rate',
                        dashboard.monthlyEarnings.superbeansRate,
                      ),
                    ],
                  ],
                ),
              ),

              // ---- Owner/admin only financials ----
              if (canViewAdminFinancials) ...[
                const SizedBox(height: 18),
                _sectionHeading('Wallet (Admin)'),
                const SizedBox(height: 10),
                _whiteCard(
                  child: Column(
                    children: [
                      _salaryRow(
                        'Available balance',
                        dashboard.wallet.availableBalance,
                      ),
                      _salaryRow(
                        'Hold balance',
                        dashboard.wallet.holdBalance,
                      ),
                      _salaryRow(
                        'Total income',
                        dashboard.wallet.totalIncome,
                      ),
                      _salaryRow(
                        'Total withdraw',
                        dashboard.wallet.totalWithdraw,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _whiteCard(
                  child: Column(
                    children: [
                      _salaryRow(
                        'Commission',
                        '${dashboard.agency.commissionPercentage}%',
                      ),
                      _salaryRow('Rewards', '${dashboard.rewards}'),
                      _salaryRow(
                        'Pending withdrawals',
                        '${dashboard.pendingWithdrawals}',
                      ),
                      if (dashboard.currentTarget != null)
                        _salaryRow(
                          'Current target',
                          _mapSummary(dashboard.currentTarget!),
                        ),
                      if (dashboard.latestTargetProgress != null)
                        _salaryRow(
                          'Target progress',
                          _mapSummary(dashboard.latestTargetProgress!),
                        ),
                      if (dashboard.currentTarget == null &&
                          dashboard.latestTargetProgress == null)
                        _salaryRow('Target', 'No active target'),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 18),
              _sectionHeading(isOwner ? 'Owner profile' : 'Agency president'),
              const SizedBox(height: 10),
              _whiteCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: Colors.grey.shade200,
                          backgroundImage:
                              dashboard.agency.owner.image.isNotEmpty
                              ? NetworkImage(dashboard.agency.owner.image)
                              : null,
                          child: dashboard.agency.owner.image.isEmpty
                              ? const Icon(Icons.person, color: Colors.grey)
                              : null,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppText(
                                dashboard.agency.owner.name.isNotEmpty
                                    ? dashboard.agency.owner.name
                                    : 'Agency Owner',
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                              const SizedBox(height: 4),
                              AppText(
                                'Agency ID: ${dashboard.agency.agencyId}',
                                color: Colors.grey.shade600,
                                fontSize: 12,
                              ),
                              if ((dashboard.agency.owner.username ?? '')
                                  .isNotEmpty)
                                AppText(
                                  '@${dashboard.agency.owner.username}',
                                  color: Colors.grey.shade600,
                                  fontSize: 12,
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const AppText(
                      "Today's data",
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _statBox(
                          value: '${dashboard.personal.today.energyPoints}',
                          label: 'Normal energy point',
                          icon: Icons.local_fire_department_outlined,
                        ),
                        const SizedBox(width: 10),
                        _statBox(
                          value: _minutesToLabel(
                            dashboard.personal.today.workingMinutes,
                          ),
                          label: 'Working time',
                          icon: Icons.timelapse,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _whiteCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppText(
                      "This week's data",
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _statBox(
                          value: '${dashboard.personal.week.energy}',
                          label: 'Normal energy point',
                          icon: Icons.auto_graph,
                        ),
                        const SizedBox(width: 10),
                        _statBox(
                          value: _minutesToLabel(
                            dashboard.personal.week.minutes,
                          ),
                          label: 'Working time',
                          icon: Icons.schedule,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // if (showQuitButton) ...[
              //   const SizedBox(height: 18),
              //   AppButton(
              //     isEnabled: !quitState.isLoading,
              //     isLoading: quitState.isLoading,
              //     text: 'Quit Agency',
              //     color: Colors.red.shade600,
              //     onPressed: () {
              //       _showQuitAgencyConfirmation(
              //         context,
              //         onConfirm: () {
              //           ref
              //               .read(quitAgencyProvider.notifier)
              //               .quitAgency(
              //                 userId: currentUser.id,
              //                 agencyId: dashboard.agency.agencyId,
              //               );
              //         },
              //       );
              //     },
              //   ),
              // ],
              
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () {
                  final agencyId = dashboard.agency.agencyId;
                  if (agencyId <= 0) return;
                  context.push(
                    RoutePath.agencyLevelScreen,
                    extra: agencyId,
                  );
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    'assets/images/audio_policy.jpeg',
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }

  Widget _sectionHeading(String text) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: AppColor.primary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        AppText(text, fontWeight: FontWeight.bold, fontSize: 16),
      ],
    );
  }

  Widget _whiteCard({required Widget child, EdgeInsets? padding}) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: child,
    );
  }

  Widget _statBox({
    required String value,
    required String label,
    IconData? icon,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: AppColor.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 16, color: Colors.grey.shade500),
                  const SizedBox(width: 4),
                  Flexible(
                    child: AppText(
                      value,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              )
            else
              AppText(value, fontWeight: FontWeight.bold, fontSize: 18),
            const SizedBox(height: 6),
            AppText(
              label,
              textAlign: TextAlign.center,
              color: Colors.grey.shade500,
              fontSize: 10,
            ),
          ],
        ),
      ),
    );
  }

  Widget _salaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: AppText(
              label,
              color: Colors.black87,
              fontSize: 13,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 5,
            child: AppText(
              value,
              fontWeight: FontWeight.w700,
              fontSize: 13,
              color: AppColor.primary,
              textAlign: TextAlign.right,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  static String _mapSummary(Map<String, dynamic> map) {
    if (map.isEmpty) return '—';
    final title =
        map['title'] ??
        map['name'] ??
        map['target'] ??
        map['progress'] ??
        map['value'];
    if (title != null) return title.toString();
    return map.entries
        .take(2)
        .map((e) => '${e.key}: ${e.value}')
        .join(' · ');
  }

  static String _minutesToLabel(int minutes) {
    if (minutes <= 0) return '0m';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (h == 0) return '${m}m';
    if (m == 0) return '${h}h';
    return '${h}h ${m}m';
  }

  static String _dateTimeStamp() {
    final now = DateTime.now();
    String two(int value) => value.toString().padLeft(2, '0');
    return '${now.year}/${two(now.month)}/${two(now.day)}  ${two(now.hour)}:${two(now.minute)}:${two(now.second)}';
  }

  static void _showQuitAgencyConfirmation(
    BuildContext context, {
    required VoidCallback onConfirm,
  }) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Quit Agency'),
          content: const Text(
            'Are you sure you want to quit this agency? '
            'After quitting, you will return to All Agencies.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                onConfirm();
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
  }
}

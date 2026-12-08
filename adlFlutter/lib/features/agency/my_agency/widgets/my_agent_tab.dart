import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';

import '../../../profile/providers/local_user_provider.dart';
import '../models/agency.dart';
import '../providers/agency_dashboard_provider.dart';
import '../providers/agency_leaderboard_provider.dart';
import '../providers/agency_members_provider.dart';
import '../utils/agency_ownership.dart';
import 'agency_invite_sheet.dart';

class AgencyTab extends ConsumerStatefulWidget {
  const AgencyTab({super.key});

  @override
  ConsumerState<AgencyTab> createState() => _AgencyTabState();
}

class _AgencyTabState extends ConsumerState<AgencyTab> {
  int? _loadedAgencyId;
  int? _resolvedRank;
  bool _resolvingRank = false;

  Future<void> _resolveRank(int agencyId) async {
    if (agencyId <= 0 || _resolvingRank) return;
    setState(() => _resolvingRank = true);
    try {
      final rank = await ref
          .read(agencyLeaderboardProvider.notifier)
          .resolveAgencyRank(agencyId);
      if (!mounted) return;
      setState(() => _resolvedRank = rank);
    } finally {
      if (mounted) {
        setState(() => _resolvingRank = false);
      } else {
        _resolvingRank = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dashboardAsync = ref.watch(agencyDashboardProvider);
    final membersState = ref.watch(agencyMembersProvider);
    final leaderboardState = ref.watch(agencyLeaderboardProvider);
    final currentUser = ref.watch(localUserProvider).asData?.value;

    ref.listen(agencyDashboardProvider, (previous, next) {
      next.whenData((dashboard) {
        final agencyId = dashboard.agency.agencyId;
        if (agencyId > 0 && agencyId != _loadedAgencyId) {
          _loadedAgencyId = agencyId;
          ref.read(agencyMembersProvider.notifier).loadMembers(agencyId);
          _resolveRank(agencyId);
        }
      });
    });

    // Keep local rank in sync if leaderboard already contains our agency.
    ref.listen(agencyLeaderboardProvider, (previous, next) {
      final agencyId =
          _loadedAgencyId ??
          ref.read(agencyDashboardProvider).asData?.value.agency.agencyId;
      if (agencyId == null || agencyId <= 0) return;
      for (final entry in next.entries) {
        if (entry.agencyId == agencyId) {
          if (_resolvedRank != entry.rank) {
            setState(() => _resolvedRank = entry.rank);
          }
          break;
        }
      }
    });

    return RefreshIndicator(
      onRefresh: () async {
        await Future.wait([
          ref.read(agencyDashboardProvider.notifier).refresh(),
          ref.read(agencyLeaderboardProvider.notifier).refresh(),
        ]);
        final agencyId =
            ref.read(agencyDashboardProvider).asData?.value.agency.agencyId ??
            _loadedAgencyId;
        if (agencyId != null && agencyId > 0) {
          await ref.read(agencyMembersProvider.notifier).loadMembers(agencyId);
          await _resolveRank(agencyId);
        }
      },
      child: dashboardAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 40),
            Icon(Icons.error_outline, color: Colors.red.shade300, size: 42),
            const SizedBox(height: 10),
            AppText(error.toString(), textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () =>
                  ref.read(agencyDashboardProvider.notifier).refresh(),
              child: const Text('Retry'),
            ),
          ],
        ),
        data: (dashboard) {
          final agencyId = dashboard.agency.agencyId;
          if (agencyId > 0 && _loadedAgencyId == null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              _loadedAgencyId = agencyId;
              ref.read(agencyMembersProvider.notifier).loadMembers(agencyId);
              _resolveRank(agencyId);
            });
          }

          // Prefer freshly watched leaderboard match if available.
          int? rank = _resolvedRank;
          for (final entry in leaderboardState.entries) {
            if (entry.agencyId == agencyId) {
              rank = entry.rank;
              break;
            }
          }

          final hosts = membersState.previewHosts;
          final pendingCount = membersState.pending.length;
          final canViewAdminFinancials =
              dashboard.isOwnedBy(currentUser?.id) ||
              membersState.canViewAdminFinancials(currentUser?.id);
          final canInvite = canInviteToAgency(
            userId: currentUser?.id,
            dashboard: dashboard,
            membersState: membersState,
            myAgency: currentUser?.myAgency,
          );
          final displayRank = dashboard.ranking ?? rank;

          void openInviteSheet() {
            if (!canInvite || agencyId <= 0) return;
            final inviteAgency =
                Agency.minimalStub(
                  agencyId,
                  status: dashboard.agencyStatus.isNotEmpty
                      ? dashboard.agencyStatus
                      : 'active',
                ).copyWith(
                  agencyName: dashboard.agency.agencyName,
                  agencyCode: dashboard.agency.agencyCode,
                  ownerUserId: dashboard.agency.owner.id,
                );
            showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (_) => AgencyInviteSheet(agency: inviteAgency),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(14),
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF5C3D00),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: dashboard.agency.owner.image.isNotEmpty
                            ? Image.network(
                                dashboard.agency.owner.image,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.person,
                                  color: Colors.white54,
                                  size: 40,
                                ),
                              )
                            : const Icon(
                                Icons.person,
                                color: Colors.white54,
                                size: 40,
                              ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText(
                            dashboard.agency.agencyName.isNotEmpty
                                ? dashboard.agency.agencyName
                                : (dashboard.agency.owner.name.isNotEmpty
                                      ? dashboard.agency.owner.name
                                      : 'Agency'),
                            color: AppColor.gold,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                          const SizedBox(height: 4),
                          AppText(
                            'Agency Code: ${dashboard.agency.agencyCode}',
                            color: AppColor.white.withValues(alpha: 0.7),
                            fontSize: 13,
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(
                                Icons.people_alt_outlined,
                                color: Colors.white54,
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              AppText(
                                '${dashboard.agency.totalAnchors}',
                                color: Colors.white60,
                                fontSize: 13,
                              ),
                              if (pendingCount > 0) ...[
                                const SizedBox(width: 10),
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
                                    '$pendingCount pending',
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _whiteCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const AppText(
                            'Admin',
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              _profileAvatar(dashboard.agency.owner.image, 22),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    AppText(
                                      dashboard.agency.owner.name.isNotEmpty
                                          ? dashboard.agency.owner.name
                                          : 'Agency Owner',
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    AppText(
                                      'ID:${dashboard.agency.agencyId}',
                                      fontSize: 11,
                                      color: Colors.grey.shade600,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: agencyId <= 0
                          ? null
                          : () => context.push(
                              RoutePath.agencyMembersScreen,
                              extra: agencyId,
                            ),
                      child: _whiteCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                AppText(
                                  'Hosts',
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                                Spacer(),
                                Icon(
                                  Icons.chevron_right,
                                  color: Colors.grey,
                                  size: 18,
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            if (membersState.isLoading && hosts.isEmpty)
                              const SizedBox(
                                height: 40,
                                child: Center(
                                  child: SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                ),
                              )
                            else
                              Row(
                                children: [
                                  for (var i = 0; i < 3; i++) ...[
                                    if (i < hosts.length)
                                      _profileAvatar(
                                        hosts[i].avatarUrl ?? '',
                                        20,
                                      )
                                    else
                                      GestureDetector(
                                        onTap: canInvite
                                            ? openInviteSheet
                                            : null,
                                        child: _addCircle(),
                                      ),
                                    if (i < 2) const SizedBox(width: 6),
                                  ],
                                ],
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              
              if (canInvite) ...[
                const SizedBox(height: 10),
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: openInviteSheet,
                  child: _whiteCard(child: Row(
                    children: [
                      const AppText('Invite', fontWeight: FontWeight.bold, fontSize: 15),
                      const Spacer(),
                      const Icon(Icons.share, color: Colors.grey),
                    ],
                  )),
                ),
              ],
              const SizedBox(height: 10),
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => context.push(RoutePath.agencyRankingScreen),
                child: _whiteCard(
                  child: Row(
                    children: [
                      const AppText(
                        'Ranking',
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                      const Spacer(),
                      if (_resolvingRank && displayRank == null)
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      else
                        AppText(
                          displayRank != null ? '#$displayRank' : '--',
                          color: AppColor.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      const SizedBox(width: 6),
                      const Icon(Icons.chevron_right, color: Colors.grey),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              _whiteCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppText(
                      'This month',
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                    const SizedBox(height: 12),
                    _incomeRow(
                      'Host income',
                      dashboard.monthlyEarnings.hostIncome,
                    ),
                    _incomeRow(
                      'Host Superbeans',
                      dashboard.monthlyEarnings.hostIncomeSuperbeans,
                    ),
                    _incomeRow(
                      'Host USD',
                      '\$${dashboard.monthlyEarnings.hostIncomeDollar}',
                    ),
                    if (canViewAdminFinancials) ...[
                      _incomeRow(
                        'Agency income',
                        dashboard.monthlyEarnings.agencyIncome,
                      ),
                      _incomeRow(
                        'Agency Superbeans',
                        dashboard.monthlyEarnings.agencyIncomeSuperbeans,
                      ),
                      _incomeRow(
                        'Agency USD',
                        '\$${dashboard.monthlyEarnings.agencyIncomeDollar}',
                      ),
                      _incomeRow(
                        'Superbeans rate',
                        dashboard.monthlyEarnings.superbeansRate,
                      ),
                    ],
                  ],
                ),
              ),
              if (canViewAdminFinancials) ...[
                const SizedBox(height: 10),
                _whiteCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const AppText(
                        'Wallet (Admin)',
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                      const SizedBox(height: 8),
                      _incomeRow(
                        'Available',
                        dashboard.wallet.availableBalance,
                      ),
                      _incomeRow('On hold', dashboard.wallet.holdBalance),
                      _incomeRow('Total income', dashboard.wallet.totalIncome),
                      _incomeRow(
                        'Total withdraw',
                        dashboard.wallet.totalWithdraw,
                      ),
                      _incomeRow(
                        'Commission',
                        '${dashboard.agency.commissionPercentage}%',
                      ),
                      _incomeRow('Rewards', '${dashboard.rewards}'),
                      _incomeRow(
                        'Pending withdrawals',
                        '${dashboard.pendingWithdrawals}',
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 10),
              _whiteCard(
                child: Row(
                  children: [
                    const AppText(
                      'Agency energy point',
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                    const Spacer(),
                    AppText(
                      '${dashboard.agency.totalEnergy}',
                      color: AppColor.primary,
                      fontWeight: FontWeight.bold,
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.chevron_right, color: Colors.grey),
                  ],
                ),
              ),
            ],
          );
        },
      ),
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

  Widget _incomeRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: AppText(label, fontSize: 13, color: Colors.black87),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 5,
            child: AppText(
              value,
              fontSize: 13,
              fontWeight: FontWeight.w700,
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

  Widget _addCircle() {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFFFAA00), width: 1.8),
      ),
      child: const Icon(Icons.add, color: Color(0xFFFFAA00), size: 20),
    );
  }

  Widget _profileAvatar(String imageUrl, double radius) {
    final url = imageUrl.trim();
    return CircleAvatar(
      radius: radius,
      backgroundColor: Colors.grey.shade200,
      backgroundImage: url.isNotEmpty ? NetworkImage(url) : null,
      child: url.isEmpty ? Icon(Icons.person, size: radius) : null,
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/voice_party/models/withdrawal_history_item.dart';
import 'package:grandMastii/features/voice_party/providers/super_beans_provider.dart';
import 'package:grandMastii/features/voice_party/widgets/super_beans_withdrawal_sheet.dart';
import 'package:grandMastii/shared/widgets/app_app_bar.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:intl/intl.dart';

class CurrentSuperBean extends ConsumerWidget {
  const CurrentSuperBean({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(localUserProvider);

    return userAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (_, __) => Scaffold(
        appBar: AppBar(title: const Text('Super Bean')),
        body: const Center(child: AppText('Unable to load user')),
      ),
      data: (user) {
        if (user == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Super Bean')),
            body: const Center(child: AppText('Please login to continue')),
          );
        }

        final superBeansAsync = ref.watch(superBeansProvider(user.id));
        final historyAsync = ref.watch(withdrawalHistoryProvider(user.id));

        return Scaffold(
          backgroundColor: AppColor.white,
          appBar: AppAppBar(
            title: 'Super Bean',
            backgroundColor: AppColor.primary.withValues(alpha: 0.15),
            foregroundColor: AppColor.textOnWhite,
            elevation: 0,
          ),
          body: superBeansAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => _ErrorView(
              message: error.toString(),
              onRetry: () => _refreshAll(ref, user.id),
            ),
            data: (data) => _SuperBeansContent(
              userId: user.id,
              superbeans: data.superbeans,
              dollarValue: data.dollarValue,
              isWithdrawalAllowed: data.isWithdrawal,
              historyAsync: historyAsync,
              onRefresh: () => _refreshAll(ref, user.id),
            ),
          ),
        );
      },
    );
  }

  void _refreshAll(WidgetRef ref, int userId) {
    ref.invalidate(superBeansProvider(userId));
    ref.invalidate(withdrawalHistoryProvider(userId));
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppText(
              message,
              textAlign: TextAlign.center,
              style: TextStyles.body(context),
            ),
            AppSpacing.sizedBoxMd,
            ElevatedButton(onPressed: onRetry, child: const AppText('Retry')),
          ],
        ),
      ),
    );
  }
}

class _SuperBeansContent extends StatelessWidget {
  const _SuperBeansContent({
    required this.userId,
    required this.superbeans,
    required this.dollarValue,
    required this.isWithdrawalAllowed,
    required this.historyAsync,
    required this.onRefresh,
  });

  final int userId;
  final int superbeans;
  final String dollarValue;
  final bool isWithdrawalAllowed;
  final AsyncValue<List<WithdrawalHistoryItem>> historyAsync;
  final VoidCallback onRefresh;

  bool get _canOpenWithdraw => isWithdrawalAllowed && superbeans >= 1;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        children: [
          _header(context),
          Padding(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _infoCard(
                  context,
                  title: 'About Super Beans',
                  body:
                      'Super Beans are earned from your activity in voice rooms. '
                      'Tap Withdraw to choose a saved UPI or bank account and request a payout.',
                ),
                AppSpacing.sizedBoxLg,
                if (!isWithdrawalAllowed)
                  Container(
                    width: double.infinity,
                    margin: EdgeInsets.only(bottom: AppSpacing.md),
                    padding: EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.orange.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline, color: Colors.orange),
                        AppSpacing.sizedBoxMd,
                        Expanded(
                          child: AppText(
                            'Withdrawal is not available yet.',
                            style: TextStyles.caption(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _canOpenWithdraw
                        ? () =>
                              showSuperBeansWithdrawalSheet(
                                context,
                                userId: userId,
                                maxSuperbeans: superbeans,
                                dollarValue: dollarValue,
                              ).then((submitted) {
                                if (submitted == true) onRefresh();
                              })
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.primary,
                      disabledBackgroundColor: AppColor.primary.withValues(
                        alpha: 0.35,
                      ),
                      foregroundColor: AppColor.white,
                      disabledForegroundColor: AppColor.white.withValues(
                        alpha: 0.7,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const AppText('Withdraw', color: AppColor.white),
                  ),
                ),
                AppSpacing.sizedBoxLg,
                AppText(
                  'Withdrawal History',
                  style: TextStyles.heading4(context),
                ),
                AppSpacing.sizedBoxSm,
                historyAsync.when(
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (e, _) =>
                      AppText(e.toString(), style: TextStyles.caption(context)),
                  data: (history) => _historySection(context, history),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Container(
      width: ScreenSize.width,
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xl,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColor.primary.withValues(alpha: 0.15),
            AppColor.primary.withValues(alpha: 0.05),
            AppColor.primary.withValues(alpha: 0.02),
          ],
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
        border: Border(
          bottom: BorderSide(color: AppColor.primary.withValues(alpha: 0.1)),
        ),
      ),
      child: Row(
        children: [
          Image.asset(
            'assets/images/voice_party/coffee-beans.png',
            width: AspectSize.scale(context, 88),
            height: AspectSize.scale(context, 88),
          ),
          AppSpacing.sizedBoxMd,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  'Current Super Beans',
                  style: TextStyles.body(context).copyWith(
                    color: AppColor.textOnWhite.withValues(alpha: 0.7),
                  ),
                ),
                AppSpacing.sizedBoxXs,
                AppText(
                  '$superbeans',
                  style: TextStyles.heading1(context).copyWith(
                    color: AppColor.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                AppSpacing.sizedBoxXs,
                AppText(
                  'Value: $dollarValue',
                  style: TextStyles.body(
                    context,
                  ).copyWith(color: AppColor.textOnWhite),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _historySection(
    BuildContext context,
    List<WithdrawalHistoryItem> history,
  ) {
    if (history.isEmpty) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColor.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.black12),
        ),
        child: AppText(
          'No withdrawal requests yet.',
          style: TextStyles.caption(
            context,
          ).copyWith(color: AppColor.textOnWhite.withValues(alpha: 0.6)),
        ),
      );
    }

    return Column(
      children: history.map((item) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _WithdrawalHistoryCard(item: item),
        );
      }).toList(),
    );
  }

  Widget _infoCard(
    BuildContext context, {
    required String title,
    required String body,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColor.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(title, style: TextStyles.heading4(context)),
          AppSpacing.sizedBoxSm,
          AppText(
            body,
            style: TextStyles.caption(
              context,
            ).copyWith(color: AppColor.textOnWhite.withValues(alpha: 0.7)),
          ),
        ],
      ),
    );
  }
}

class _WithdrawalHistoryCard extends StatelessWidget {
  const _WithdrawalHistoryCard({required this.item});

  final WithdrawalHistoryItem item;

  String _formatDate(DateTime? date) {
    if (date == null) return '-';
    return DateFormat('yyyy-MM-dd HH:mm').format(date.toLocal());
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
      case 'completed':
      case 'success':
        return const Color(0xFF43A047);
      case 'rejected':
      case 'failed':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(item.status);

    return Container(
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColor.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppText(
                '\$${item.dollarAmount} |',
                style: TextStyles.heading4(context).copyWith(
                  color: AppColor.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              AppSpacing.sizedBoxXs,
              AppText(
                '${item.superbeans} beans',
                style: TextStyles.caption(
                  context,
                ).copyWith(color: AppColor.textOnWhite.withValues(alpha: 0.65)),
              ),
              Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: AppText(
                  item.status.toUpperCase(),
                  style: TextStyles.caption2(context).copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),        
          if (item.accountDetail.isNotEmpty) ...[
            AppSpacing.sizedBoxXs,
            AppText(
              "${item.paymentMethod.toUpperCase()} • ${item.accountLabel} • ${item.paymentMethod.toUpperCase() == 'UPI' ? "":item.accountDetail}",
              style: TextStyles.caption(
                context,
              ).copyWith(color: AppColor.textOnWhite.withValues(alpha: 0.55)),
            ),
          ],
          AppSpacing.sizedBoxSm,
          AppText(
            _formatDate(item.requestedAt),
            style: TextStyles.caption2(
              context,
            ).copyWith(color: AppColor.textOnWhite.withValues(alpha: 0.45)),
          ),
        ],
      ),
    );
  }
}

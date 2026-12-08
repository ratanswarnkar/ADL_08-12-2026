import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/settings/view/widgets/wallet_banner_slider.dart';
import 'package:grandMastii/features/voice_party/models/super_beans_history_item.dart';
import 'package:grandMastii/features/voice_party/providers/super_beans_provider.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:intl/intl.dart';

/// Wallet tab: shows profile `superbeans` + SuperBeans transaction history.
class SuperBeanTabContent extends ConsumerWidget {
  const SuperBeanTabContent({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(localUserProvider).value;
    final superBeansAsync = user != null
        ? ref.watch(superBeansProvider(user.id))
        : null;

    final superbeans = superBeansAsync?.when(
          data: (data) => data.superbeans,
          loading: () => user?.superbeans,
          error: (_, __) => user?.superbeans,
        ) ??
        user?.superbeans ??
        0;

    final historyAsync = user != null
        ? ref.watch(superBeansHistoryProvider(user.id))
        : null;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColor.primary.withValues(alpha: 0.12),
            AppColor.white,
            AppColor.white,
          ],
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => context.push(RoutePath.currentSuperBeanScreen),
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: AppSpacing.sm),
                padding: EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.purple.withValues(alpha: 0.95),
                      AppColor.primary,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Image.asset(
                      'assets/images/voice_party/coffee-beans.png',
                      width: AspectSize.scale(context, 64),
                      height: AspectSize.scale(context, 64),
                    ),
                    AppSpacing.sizedBoxMd,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText(
                            'Super Bean',
                            style: TextStyles.body(context).copyWith(
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                          AppSpacing.sizedBoxXs,
                          AppText(
                            '$superbeans',
                            style: TextStyles.heading1(context).copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              height: 1,
                            ),
                          ),
                          AppSpacing.sizedBoxXs,
                          AppText(
                            'Tap to withdraw / details',
                            style: TextStyles.caption(context).copyWith(
                              color: Colors.white.withValues(alpha: 0.75),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: Colors.white.withValues(alpha: 0.9),
                      size: AspectSize.scale(context, 28),
                    ),
                  ],
                ),
              ),
            ),
            AppSpacing.sizedBoxSm,
            const WalletBannerSlider(),
            AppSpacing.sizedBoxMd,
            AppText(
              'Transaction History',
              style: TextStyles.heading4(context),
            ),
            AppSpacing.sizedBoxSm,
            if (user == null)
              _EmptyHistory(message: 'Please login to view history')
            else
              historyAsync!.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (error, _) => _EmptyHistory(
                  message: error.toString().replaceFirst('Exception: ', ''),
                  onRetry: () =>
                      ref.invalidate(superBeansHistoryProvider(user.id)),
                ),
                data: (items) {
                  if (items.isEmpty) {
                    return const _EmptyHistory(
                      message: 'No SuperBeans transactions yet.',
                    );
                  }
                  return Column(
                    children: [
                      for (final item in items)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _HistoryCard(item: item),
                        ),
                      SizedBox(height: AppSpacing.bottomPad(context)),
                    ],
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColor.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        children: [
          AppText(
            message,
            style: TextStyles.caption(context).copyWith(
              color: AppColor.textOnWhite.withValues(alpha: 0.6),
            ),
            textAlign: TextAlign.center,
          ),
          if (onRetry != null) ...[
            AppSpacing.sizedBoxSm,
            TextButton(
              onPressed: onRetry,
              child: const AppText('Retry'),
            ),
          ],
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.item});

  final SuperBeansHistoryItem item;

  String _formatDate(DateTime? date) {
    if (date == null) return '-';
    return DateFormat('dd/MM/yyyy HH:mm').format(date.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    final credit = item.isCredit;
    final amountColor =
        credit ? const Color(0xFF43A047) : const Color(0xFFE53935);
    final amountPrefix = credit ? '+' : '-';

    return Container(
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColor.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: AspectSize.scale(context, 40),
            height: AspectSize.scale(context, 40),
            decoration: BoxDecoration(
              color: amountColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              credit ? Icons.south_west_rounded : Icons.north_east_rounded,
              color: amountColor,
              size: AspectSize.scale(context, 20),
            ),
          ),
          AppSpacing.sizedBoxSm,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  item.typeLabel,
                  style: TextStyles.body(context).copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if ((item.description ?? '').isNotEmpty) ...[
                  AppSpacing.sizedBoxXs,
                  AppText(
                    item.description!,
                    style: TextStyles.caption(context).copyWith(
                      color: AppColor.textOnWhite.withValues(alpha: 0.65),
                    ),
                  ),
                ],
                AppSpacing.sizedBoxXs,
                AppText(
                  _formatDate(item.createdAt),
                  style: TextStyles.caption(context).copyWith(
                    color: AppColor.textOnWhite.withValues(alpha: 0.5),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              AppText(
                '$amountPrefix${item.amountDisplay}',
                style: TextStyles.heading4(context).copyWith(
                  color: amountColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
              AppSpacing.sizedBoxXs,
              AppText(
                'Bal: ${item.balanceAfterDisplay}',
                style: TextStyles.caption(context).copyWith(
                  color: AppColor.textOnWhite.withValues(alpha: 0.55),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

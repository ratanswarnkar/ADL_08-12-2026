import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/assets_const.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/settings/models/gold_purchase_history_item.dart';
import 'package:grandMastii/features/settings/repository/wallet_history_repository.dart';
import 'package:grandMastii/shared/widgets/app_app_bar.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class GoldRechargeRecordsScreen extends ConsumerStatefulWidget {
  const GoldRechargeRecordsScreen({super.key});

  @override
  ConsumerState<GoldRechargeRecordsScreen> createState() =>
      _GoldRechargeRecordsScreenState();
}

class _GoldRechargeRecordsScreenState
    extends ConsumerState<GoldRechargeRecordsScreen> {
  bool _isLoading = false;
  List<GoldPurchaseHistoryItem> _records = [];
  String? _errorMessage;
  final WalletHistoryRepository _repository = WalletHistoryRepository();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadRecords());
  }

  Future<void> _loadRecords() async {
    final user = await ref.read(localUserProvider.future);
    if (user == null) {
      setState(() {
        _isLoading = false;
        _records = [];
        _errorMessage = 'Please login to view recharge records.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final response = await _repository.getWalletHistory(user.id);

    if (response.isSuccess && response.data != null) {
      final data = response.requiredData;
      setState(() {
        _isLoading = false;
        _records = data.goldPurchase;
      });
    } else {
      setState(() {
        _isLoading = false;
        _records = [];
        _errorMessage =
            response.error?.message ?? 'Failed to load recharge records.';
      });
    }
  }

  String _formatDateTime(DateTime dateTime) {
    return DateFormat('dd/MM/yyyy HH:mm').format(dateTime);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.white,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xffffb347),
              Color(0xffffcc33),
              AppColor.white,
              AppColor.white,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              AppAppBar(
                title: 'Recharge Records',
                backgroundColor: Colors.transparent,
                textColor: AppColor.white,
              ),
              Expanded(
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xffffcc33),
                        ),
                      )
                    : _errorMessage != null
                        ? _buildErrorState()
                        : _records.isEmpty
                            ? _buildEmptyState()
                            : _buildRecordsList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: Colors.grey.shade600),
            SizedBox(height: AppSpacing.md),
            AppText(
              'Unable to Load',
              style: TextStyles.heading4(context).copyWith(
                color: AppColor.bottomNavDarkBg,
              ),
            ),
            SizedBox(height: AppSpacing.xs),
            AppText(
              _errorMessage ?? 'Something went wrong. Please try again.',
              textAlign: TextAlign.center,
              style: TextStyles.body(context).copyWith(
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Opacity(
              opacity: 0.5,
              child: Image.asset(
                Graphics.goldCoinIcon,
                width: 64,
                height: 64,
              ),
            ),
            SizedBox(height: AppSpacing.md),
            AppText(
              'No Recharge Records',
              style: TextStyles.heading4(context).copyWith(
                color: AppColor.bottomNavDarkBg,
              ),
            ),
            SizedBox(height: AppSpacing.xs),
            AppText(
              'You haven\'t recharged any gold yet. Visit the Wallet to purchase gold packs!',
              textAlign: TextAlign.center,
              style: TextStyles.body(context).copyWith(
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecordsList() {
    return RefreshIndicator(
      onRefresh: _loadRecords,
      color: Color(0xffffcc33),
      child: ListView.separated(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        itemCount: _records.length,
        separatorBuilder: (context, index) => SizedBox(height: AppSpacing.sm),
        itemBuilder: (context, index) {
          final record = _records[index];
          return _buildRecordItem(record);
        },
      ),
    );
  }

  Widget _buildRecordItem(GoldPurchaseHistoryItem record) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColor.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Color(0xffffcc33).withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Image.asset(
              Graphics.goldCoinIcon,
              width: 36,
              height: 36,
              fit: BoxFit.contain,
            ),
          ),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  record.packageName.isNotEmpty
                      ? record.packageName
                      : 'Gold Pack',
                  style: TextStyles.heading4(context).copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColor.bottomNavDarkBg,
                  ),
                ),
                SizedBox(height: AppSpacing.xs),
                AppText(
                  _formatDateTime(record.createdAt),
                  style: TextStyles.caption(context).copyWith(
                    color: Colors.grey.shade600,
                  ),
                ),
                if (record.transactionId.isNotEmpty) ...[
                  SizedBox(height: AppSpacing.xs),
                  AppText(
                    'Txn: ${record.transactionId}',
                    style: TextStyles.caption(context).copyWith(
                      color: Colors.grey.shade500,
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              AppText(
                '+${record.totalGolds}',
                style: TextStyles.heading4(context).copyWith(
                  fontWeight: FontWeight.bold,
                  color: Color(0xffb8860b),
                ),
              ),
              if (record.bonusGolds > 0)
                AppText(
                  '+${record.bonusGolds} bonus',
                  style: TextStyles.caption(context).copyWith(
                    color: Colors.orange.shade700,
                    fontSize: 11,
                  ),
                ),
              SizedBox(height: AppSpacing.xs),
              AppText(
                '\$${record.amount}',
                style: TextStyles.body(context).copyWith(
                  color: Colors.grey.shade600,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

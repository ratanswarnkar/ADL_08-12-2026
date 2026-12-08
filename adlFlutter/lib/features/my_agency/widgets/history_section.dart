import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/my_agency/models/seller_history_item.dart';
import 'package:grandMastii/features/my_agency/providers/seller_history_provider.dart';
import 'package:grandMastii/features/my_agency/providers/seller_history_state.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';

class HistorySection extends ConsumerStatefulWidget {
  const HistorySection({super.key, required this.sellerId});

  final int sellerId;

  @override
  ConsumerState<HistorySection> createState() => _HistorySectionState();
}

class _HistorySectionState extends ConsumerState<HistorySection> {
  int _selectedSubTab = 0;
  final _searchController = TextEditingController();

  static const _subTabs = ['For user', 'My account',];

  @override
  void initState() {
    super.initState();
    if (widget.sellerId > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(sellerHistoryControllerProvider.notifier).loadHistory(widget.sellerId);
      });
    }
  }


  @override
  void didUpdateWidget(HistorySection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.sellerId != oldWidget.sellerId && widget.sellerId > 0) {
      ref.read(sellerHistoryControllerProvider.notifier).loadHistory(widget.sellerId);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<SellerHistoryItem> _filterByTab(List<SellerHistoryItem> items) {
    final query = _searchController.text.trim().toLowerCase();
    List<SellerHistoryItem> filtered;
    switch (_selectedSubTab) {
      case 0:
        // For user - user_transfer only
        filtered = items.where((e) => e.type == 'user_transfer').toList();
        break;
      case 1:
        filtered = items.where((e) => e.type == 'self_topup').toList();
        break;
      case 2:
        filtered = items.where((e) => e.type == 'official_transfer').toList();
        break;
      default:
        filtered = List.from(items);
    }
    if (query.isNotEmpty) {
      filtered = filtered.where((e) {
        return (e.orderNumber ?? '').toLowerCase().contains(query) ||
            (e.userId?.toString() ?? '').contains(query) ||
            e.goldAmount.toString().contains(query) ||
            e.type.toLowerCase().contains(query) ||
            e.formattedDate.toLowerCase().contains(query);
      }).toList();
    }
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(sellerHistoryControllerProvider);
    final filteredItems = _filterByTab(state.items);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSubTabs(context),
        AppSpacing.sizedBoxMd,
        _buildSearchBar(context),
        AppSpacing.sizedBoxLg,
        _buildTransactionList(context, state, filteredItems),
      ],
    );
  }

  Widget _buildSubTabs(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: _subTabs.asMap().entries.map((e) {
          final isSelected = _selectedSubTab == e.key;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedSubTab = e.key),
              child: Column(
                children: [
                  AppText(
                    e.value,
                    style: TextStyles.caption(context).copyWith(
                      color: isSelected
                          ? AppColor.textOnWhite
                          : AppColor.textOnWhite.withValues(alpha: 0.7),
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                      fontSize: AspectSize.scale(context, 11),
                      decoration: TextDecoration.none,
                    ),
                  ),
                  if (isSelected)
                    Container(
                      margin: EdgeInsets.only(top: AppSpacing.xs),
                      height: 2,
                      color: const Color(0xffffcc33),
                    ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: CupertinoTextField(
            controller: _searchController,
            placeholder: 'Order number / User ID',
            onChanged: (_) => setState(() {}),
            decoration: BoxDecoration(
              color: AppColor.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xffffcc33).withValues(alpha: 0.5),
                width: 1,
              ),
            ),
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
            style: TextStyles.body(context).copyWith(
              color: AppColor.textOnWhite,
              decoration: TextDecoration.none,
            ),
          ),
        ),
        AppSpacing.sizedBoxMd,
        Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xfff97316),
                Color(0xffffb347),
                Color(0xffffcc33),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: CupertinoButton(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            onPressed: () => setState(() {}),
            child: AppText(
              'Search',
              style: TextStyles.body(context).copyWith(
                color: AppColor.white,
                fontWeight: FontWeight.w500,
                decoration: TextDecoration.none,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionList(
    BuildContext context,
    SellerHistoryState state,
    List<SellerHistoryItem> items,
  ) {
    if (state.status == SellerHistoryStatus.loading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.xl),
          child: CircularProgressIndicator(),
        ),
      );
    }
    if (state.status == SellerHistoryStatus.error) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.xl),
          child: AppText(
            state.errorMessage ?? 'Failed to load history',
            style: TextStyles.body(context).copyWith(
              color: AppColor.textOnWhite,
              decoration: TextDecoration.none,
            ),
          ),
        ),
      );
    }
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.xl),
          child: AppText(
            'No transactions found',
            style: TextStyles.body(context).copyWith(
              color: AppColor.textOnWhite.withValues(alpha: 0.7),
              decoration: TextDecoration.none,
            ),
          ),
        ),
      );
    }
    return Column(
      children: items.map<Widget>((t) => _buildTransactionCard(context, t)).toList(),
    );
  }

  Widget _buildTransactionCard(BuildContext context, SellerHistoryItem t) {
    return Container(
      margin: EdgeInsets.only(bottom: AppSpacing.md),
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColor.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xffffcc33).withValues(alpha: 0.4),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppText(
                t.formattedDate,
                style: TextStyles.caption(context).copyWith(
                  color: AppColor.textOnWhite,
                  decoration: TextDecoration.none,
                ),
              ),
              AppText(
                t.status,
                style: TextStyles.caption(context).copyWith(
                  color: Colors.green,
                  decoration: TextDecoration.none,
                ),
              ),
            ],
          ),
          AppSpacing.sizedBoxSm,
          _buildTransactionRow(context, 'Type', t.type),
          if (t.userId != null)
            _buildTransactionRow(context, 'User ID', t.userId.toString()),
          _buildTransactionRow(context, 'Gold', t.goldAmount.toString()),
          _buildTransactionRow(context, 'Order number', t.orderNumber ?? '-'),
        ],
      ),
    );
  }

  Widget _buildTransactionRow(BuildContext context, String label, String value) {
    return Padding(
      padding: EdgeInsets.only(top: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          AppText(
            label,
            style: TextStyles.caption(context).copyWith(
              color: AppColor.textOnWhite.withValues(alpha: 0.8),
              decoration: TextDecoration.none,
            ),
          ),
          AppText(
            value,
            style: TextStyles.caption(context).copyWith(
              color: AppColor.textOnWhite,
              fontWeight: FontWeight.w500,
              decoration: TextDecoration.none,
            ),
          ),
        ],
      ),
    );
  }
}

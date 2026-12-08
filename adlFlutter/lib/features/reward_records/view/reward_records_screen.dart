import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/core/theme/back_ground_theme.dart';
import 'package:grandMastii/features/reward_records/models/room_reward_history_item.dart';
import 'package:grandMastii/features/reward_records/repository/room_reward_history_repository.dart';
import 'package:grandMastii/shared/widgets/app_app_bar.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/no_data_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class RewardRecordsScreen extends ConsumerStatefulWidget {
  final int? roomId;

  const RewardRecordsScreen({super.key, this.roomId});

  @override
  ConsumerState<RewardRecordsScreen> createState() =>
      _RewardRecordsScreenState();
}

class _RewardRecordsScreenState extends ConsumerState<RewardRecordsScreen> {
  bool _isLoading = false;
  List<RoomRewardHistoryItem> _rewards = [];
  bool _showLast6MonthsOnly = true;
  String? _errorMessage;
  final RoomRewardHistoryRepository _repository = RoomRewardHistoryRepository();

  @override
  void initState() {
    super.initState();
    _loadRewards();
  }

  Future<void> _loadRewards() async {
    final roomId = widget.roomId;
    if (roomId == null || roomId <= 0) {
      setState(() {
        _isLoading = false;
        _rewards = [];
        _errorMessage = 'No room found. Create a room to view reward history.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final response = await _repository.getRoomRewardHistory(roomId);

    if (response.isSuccess && response.data != null) {
      final data = response.requiredData;
      setState(() {
        _isLoading = false;
        _rewards = data.data;
      });
    } else {
      setState(() {
        _isLoading = false;
        _rewards = [];
        _errorMessage =
            response.error?.message ?? 'Failed to load reward history.';
      });
    }
  }

  List<RoomRewardHistoryItem> get _filteredRewards {
    if (!_showLast6MonthsOnly) return _rewards;

    final sixMonthsAgo = DateTime.now().subtract(const Duration(days: 180));
    return _rewards
        .where((reward) => reward.rewardDate.isAfter(sixMonthsAgo))
        .toList();
  }

  String _formatDateTime(DateTime dateTime) {
    return DateFormat('dd/MM/yyyy HH:mm:ss').format(dateTime);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: AppColor.white,
      appBar: AppAppBar(
        title: 'Reward Records',
        backgroundColor: Colors.transparent,
        textColor: AppColor.bottomNavDarkBg,
      ),
      body: AppImageBackground(
        child: Column(
          children: [
            // Filter/Info Bar
            _buildFilterBar(),

            // Rewards List
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _errorMessage != null
                  ? _buildErrorState()
                  : _filteredRewards.isEmpty
                  ? _buildEmptyState()
                  : _buildRewardsList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColor.gold.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColor.gold),
      ),
      child: Row(
        children: [
          Expanded(
            child: AppText(
              'Only show data for the last 6 months',
              style: TextStyles.body(context).copyWith(color: Colors.black45),
            ),
          ),
          GestureDetector(
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const AppText('Filter Info'),
                  content: const AppText(
                    'This filter shows only rewards received in the last 6 months.',
                    color: Colors.black,
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const AppText('OK'),
                    ),
                  ],
                ),
              );
            },
            child: Icon(
              Icons.help_outline,
              color: Colors.grey.shade100,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: NoDataWidget(
        message: 'Unable to Load',
        content: _errorMessage ?? 'Something went wrong. Please try again.',
        textColor: AppColor.bottomNavDarkBg,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: NoDataWidget(
        message: 'No Rewards Found',
        content:
            'You haven\'t received any room rewards yet. Host a room and receive gifts to earn rewards!',
        textColor: AppColor.bottomNavDarkBg,
      ),
    );
  }

  Widget _buildRewardsList() {
    return RefreshIndicator(
      onRefresh: _loadRewards,
      child: ListView.separated(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        itemCount: _filteredRewards.length,
        separatorBuilder: (context, index) =>
            Divider(color: Colors.black45.withValues(alpha: 0.3), height: 1),
        itemBuilder: (context, index) {
          final reward = _filteredRewards[index];
          return _buildRewardItem(reward);
        },
      ),
    );
  }

  Widget _buildRewardItem(RoomRewardHistoryItem reward) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left side - Title and Date
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppGradientText(
                  'Room Reward',
                  gradientType: AppGradientType.gold,
                  fontSize: 16,
                ),
                SizedBox(height: AppSpacing.xs / 2),
                AppText(
                  _formatDateTime(reward.rewardDate),
                  style: TextStyles.caption(
                    context,
                  ).copyWith(color: Colors.black87),
                ),
              ],
            ),
          ),

          // Right side - Icon, Amount, and Type
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.monetization_on, color: Colors.amber, size: 24),
              SizedBox(width: AppSpacing.xs),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  AppGradientText(
                    '+${reward.bonusAmount}',
                    gradientType: AppGradientType.gold,
                    fontSize: 16,
                  ),
                  SizedBox(height: AppSpacing.xs / 2),
                  AppText(
                    'Bonus (Gifting: ${reward.totalGifting})',
                    color: Colors.black,
                    fontWeight: FontWeight.w600,
                    // gradientType: AppGradientType.whiteGray,
                    fontSize: 12,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

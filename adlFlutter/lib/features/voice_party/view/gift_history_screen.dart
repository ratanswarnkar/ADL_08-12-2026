import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/core/theme/back_ground_theme.dart';
import 'package:grandMastii/features/voice_party/view/view_room_participants_profile.dart';

import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/assets_const.dart';
import '../../../core/utils/color_const.dart';
import '../../../shared/widgets/app_text.dart';
import '../../../shared/widgets/cached_image.dart';
import '../../auth/constants/avatar_presets.dart';
import '../models/gift_history.dart';
import '../models/gift_history_entry.dart';
import '../providers/room_socket_provider.dart';

/// Gift history period tab
enum _GiftHistoryTab { daily, weekly, monthly }

/// Screen showing gift received users (daily, weekly, monthly from room:join giftHistory).
class GiftHistoryScreen extends ConsumerStatefulWidget {
  const GiftHistoryScreen({super.key});

  @override
  ConsumerState<GiftHistoryScreen> createState() => _GiftHistoryScreenState();
}

class _GiftHistoryScreenState extends ConsumerState<GiftHistoryScreen> {
  _GiftHistoryTab _selectedTab = _GiftHistoryTab.daily;

  List<GiftHistoryEntry> _currentList(GiftHistory giftHistory) {
    switch (_selectedTab) {
      case _GiftHistoryTab.daily:
        return giftHistory.dailyHistory;
      case _GiftHistoryTab.weekly:
        return giftHistory.weeklyHistory;
      case _GiftHistoryTab.monthly:
        return giftHistory.monthlyHistory;
    }
  }

  String _emptyMessage() {
    switch (_selectedTab) {
      case _GiftHistoryTab.daily:
        return 'No gifts received today yet';
      case _GiftHistoryTab.weekly:
        return 'No gifts received this week yet';
      case _GiftHistoryTab.monthly:
        return 'No gifts received this month yet';
    }
  }

  @override
  Widget build(BuildContext context) {
    final roomSocketState = ref.watch(roomSocketProvider);
    final giftHistory = roomSocketState.giftHistory;
    final currentUserId = roomSocketState.currentUserId;
    final currentList = _currentList(giftHistory);

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.6,
        ),
        child: Container(
          color: AppColor.white,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColor.primary.withValues(alpha: 0.9),
                                AppColor.primary.withValues(alpha: 0.6),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.card_giftcard_rounded,
                            color: AppColor.white,
                            size: AspectSize.scale(context, 15),
                          ),
                        ),
                        AppSpacing.sizedBoxSm,
                        AppText(
                          'Gift History',
                          style: TextStyles.heading4(context).copyWith(
                            color: AppColor.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.close, color: AppColor.white),
                    ),
                  ],
                ),
              ),
              // Daily / Weekly / Monthly tabs
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Row(
                  children: [
                    _TabChip(
                      label: 'Daily',
                      isSelected: _selectedTab == _GiftHistoryTab.daily,
                      onTap: () =>
                          setState(() => _selectedTab = _GiftHistoryTab.daily),
                    ),
                    AppSpacing.sizedBoxSm,
                    _TabChip(
                      label: 'Weekly',
                      isSelected: _selectedTab == _GiftHistoryTab.weekly,
                      onTap: () =>
                          setState(() => _selectedTab = _GiftHistoryTab.weekly),
                    ),
                    AppSpacing.sizedBoxSm,
                    _TabChip(
                      label: 'Monthly',
                      isSelected: _selectedTab == _GiftHistoryTab.monthly,
                      onTap: () => setState(
                        () => _selectedTab = _GiftHistoryTab.monthly,
                      ),
                    ),
                  ],
                ),
              ),
              AppSpacing.sizedBoxSm,
              Flexible(
                child: currentList.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.redeem_outlined,
                                size: 64,
                                color: Colors.white.withValues(alpha: 0.4),
                              ),
                              AppSpacing.sizedBoxMd,
                              AppText(
                                _emptyMessage(),
                                style: TextStyles.body(context).copyWith(
                                  color: Colors.white.withValues(alpha: 0.7),
                                ),
                              ),
                              AppSpacing.sizedBoxXs,
                              AppText(
                                'Gift someone to see them here!',
                                style: TextStyles.caption(context).copyWith(
                                  color: Colors.white.withValues(alpha: 0.5),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        padding: EdgeInsets.only(
                          left: AppSpacing.md,
                          right: AppSpacing.md,
                          bottom: AppSpacing.bottomPad(context) + AppSpacing.md,
                        ),
                        itemCount: currentList.length,
                        separatorBuilder: (_, __) => AppSpacing.sizedBoxSm,
                        itemBuilder: (context, index) {
                          final entry = currentList[index];
                          return _GiftHistoryTile(
                            entry: entry,
                            currentUserId: currentUserId,
                            onTap: () =>
                                _openSenderProfile(context, entry.senderId),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openSenderProfile(BuildContext context, int userId) {
    Navigator.pop(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => ViewVisitorProfileAndRespectiveActions(
        userId: userId,
        isFromVoiceParty: true,
      ),
    );
  }
}

class _TabChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColor.primary.withValues(alpha: 0.6)
              : Colors.black.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? AppColor.primary
                : Colors.white.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        child: AppText(
          label,
          style: TextStyles.body(context).copyWith(
            color: isSelected ? AppColor.white : Colors.white70,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class _GiftHistoryTile extends StatelessWidget {
  final GiftHistoryEntry entry;
  final int? currentUserId;
  final VoidCallback onTap;

  const _GiftHistoryTile({
    required this.entry,
    required this.currentUserId,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isFromMe = entry.senderId == currentUserId;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColor.primary.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            CachedCircleAvatar(
              imageUrl: entry.senderAvatar ?? kPresetAvatars[0],
              radius: AspectSize.scale(context, 24),
            ),
            AppSpacing.sizedBoxMd,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: AppText(
                          entry.senderName,
                          style: TextStyles.body(context).copyWith(
                            color: AppColor.white,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isFromMe) ...[
                        AppSpacing.sizedBoxXs,
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColor.primary.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: AppText(
                            'You',
                            style: TextStyles.caption2(
                              context,
                            ).copyWith(color: AppColor.white, fontSize: 10),
                          ),
                        ),
                      ],
                    ],
                  ),
                  AppSpacing.sizedBoxXs,
                  AppText(
                    'ID: ${entry.senderId}',
                    style: TextStyles.caption(
                      context,
                    ).copyWith(color: Colors.grey, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                Image.asset(Graphics.goldCoinIcon, scale: 14),
                AppSpacing.sizedBoxXs,
                AppText(
                  entry.diamondsUsed.toString(),
                  style: TextStyles.heading3(context).copyWith(
                    color: Colors.amber.shade300,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

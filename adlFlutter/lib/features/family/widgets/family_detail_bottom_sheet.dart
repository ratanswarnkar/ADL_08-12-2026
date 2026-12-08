import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/family/models/family.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Bottom sheet showing family details with fixed Join/Applied button at bottom
class FamilyDetailBottomSheet extends ConsumerWidget {
  final Family family;
  final int? joinedFamilyId;
  final int? joiningFamilyId;
  final Future<void> Function() onJoin;

  const FamilyDetailBottomSheet({
    super.key,
    required this.family,
    required this.joinedFamilyId,
    required this.joiningFamilyId,
    required this.onJoin,
  });

  static Future<void> show(
    BuildContext context, {
    required Family family,
    required int? joinedFamilyId,
    required int? joiningFamilyId,
    required Future<void> Function() onJoin,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => FamilyDetailBottomSheet(
        family: family,
        joinedFamilyId: joinedFamilyId,
        joiningFamilyId: joiningFamilyId,
        onJoin: onJoin,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasJoined = joinedFamilyId == family.id;
    final isJoining = joiningFamilyId == family.id;
    final alreadyInSomeFamily = joinedFamilyId != null && !hasJoined;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        border: Border.all(color: AppColor.gold.withValues(alpha: 0.5)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            margin: EdgeInsets.only(top: AppSpacing.sm),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColor.white.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Scrollable content
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(AppSpacing.md),
              child: Column(
                children: [
                  _buildFamilyEmblem(family),
                  SizedBox(height: AppSpacing.md),
                  _buildFamilyExpSection(family),
                  SizedBox(height: AppSpacing.lg),
                  _buildInfoRow('Owner', family.ownerName),
                  _buildInfoRow('Members', '${family.membersCount}/${family.maxMembers}'),
                ],
              ),
            ),
          ),
          // Fixed bottom button
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.md + MediaQuery.of(context).padding.bottom,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A2E),
              border: Border(top: BorderSide(color: AppColor.white.withValues(alpha: 0.1))),
            ),
            child: AppButton(
              text: hasJoined ? 'Applied' : (isJoining ? 'joining...' : 'Join'),
              onPressed: hasJoined || isJoining || alreadyInSomeFamily ? () {} : onJoin,
              isEnabled: !hasJoined && !isJoining && !alreadyInSomeFamily,
              color: hasJoined ? Colors.grey : const Color(0xFF2DD4BF),
              disableColor: alreadyInSomeFamily ? const Color(0xFF2DD4BF) : null,
              textColor: Colors.white,
              height: 48,
              borderRadius: 24,
              fontWeight: FontWeight.w600,
              icon: (hasJoined || isJoining) ? null : Icons.add,
              iconAlign: 'left',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFamilyEmblem(Family family) {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColor.gold.withValues(alpha: 0.8), width: 2),
          ),
          child: ClipOval(
            child: family.logo != null
                ? CachedImage(imageUrl: family.logo!, fit: BoxFit.cover)
                : Container(
                    color: AppColor.white.withValues(alpha: 0.15),
                    child: Icon(Icons.groups, color: AppColor.white, size: 40),
                  ),
          ),
        ),
        SizedBox(height: AppSpacing.sm),
        AppGradientText(
          family.name.toUpperCase(),
          gradientType: AppGradientType.whiteGray,
          fontSize: 18,
          fontWeight: FontWeight.bold,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: AppSpacing.xs),
        AppText('ID: ${family.id}', fontSize: 12, color: AppColor.white.withValues(alpha: 0.8)),
      ],
    );
  }

  Widget _buildFamilyExpSection(Family family) {
    final progress = family.expPoints > 0
        ? (family.expPoints / 1800000000).clamp(0.0, 1.0)
        : 0.0;

    return Container(
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColor.gold.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppText('Family EXP', fontSize: 13, color: Colors.black, fontWeight: FontWeight.w600),
              AppText('Lv.${family.level}', fontSize: 12, color: Colors.black, fontWeight: FontWeight.w600),
            ],
          ),
          SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey.shade300,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.orange.shade800),
              minHeight: 8,
            ),
          ),
          SizedBox(height: AppSpacing.xs),
          AppText(
            '${family.expPoints}/1800000000',
            fontSize: 10,
            color: Colors.black87,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          AppText(label, fontSize: 12, color: AppColor.white.withValues(alpha: 0.7)),
          AppText(value, fontSize: 12, color: AppColor.white, fontWeight: FontWeight.w500),
        ],
      ),
    );
  }
}

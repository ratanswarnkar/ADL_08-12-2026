import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';

import '../models/get_all_user_model.dart';
import '../view/user_search.dart';

class ChargeForUserSection extends ConsumerStatefulWidget {
  const ChargeForUserSection({
    super.key,
    required this.hayukiIdController,
    required this.goldAmountController,
    required this.publicRecharge,
    required this.onPublicRechargeChanged,
    required this.showIdError,
    required this.showGoldError,
    required this.onClearIdError,
    required this.onClearGoldError,
    this.goldBalance = 0,
  });

  final TextEditingController hayukiIdController;
  final TextEditingController goldAmountController;
  final bool publicRecharge;
  final ValueChanged<bool> onPublicRechargeChanged;
  final bool showIdError;
  final bool showGoldError;
  final VoidCallback onClearIdError;
  final VoidCallback onClearGoldError;
  final int goldBalance;

  @override
  ConsumerState<ChargeForUserSection> createState() =>
      _ChargeForUserSectionState();
}

class _ChargeForUserSectionState extends ConsumerState<ChargeForUserSection> {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      padding: EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColor.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xffffcc33).withValues(alpha: 0.5),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(2, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow(context, 'Gold balance: ${widget.goldBalance}'),
          AppSpacing.sizedBoxMd,
          _buildPublicRechargeRow(context),
          AppSpacing.sizedBoxLg,

          // 🔥 USER SELECT FIELD (NEW)
          _buildUserSelectField(context),

          AppSpacing.sizedBoxMd,

          _buildInputField(
            context,
            label: 'Insert number of gold',
            controller: widget.goldAmountController,
            errorText: widget.showGoldError ? '* Insert number of gold' : null,
            onClearError: widget.onClearGoldError,
            keyboardType: TextInputType.number,
          ),
        ],
      ),
    );
  }

  // ================= USER SELECT FIELD =================

  Widget _buildUserSelectField(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          'Grandmasti ID',
          style: TextStyles.body(context).copyWith(
            color: AppColor.textOnWhite,
            fontWeight: FontWeight.w400,
            fontSize: AspectSize.scale(context, 14),
          ),
        ),
        AppSpacing.sizedBoxSm,
        GestureDetector(
          onTap: () async {
            final selectedUser = await Navigator.push<GetAllUserModel>(
              context,
              MaterialPageRoute(builder: (_) => const UserSelectionPage()),
            );

            if (selectedUser != null) {
              widget.hayukiIdController.text =
                  selectedUser.displayUserId.toString();
              widget.onClearIdError();
            }
          },
          child: AbsorbPointer(
            child: CupertinoTextField(
              controller: widget.hayukiIdController,
              placeholder: "Select User",
              decoration: BoxDecoration(
                color: AppColor.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: widget.showIdError
                      ? Colors.red
                      : AppColor.gold.withValues(alpha: 0.5),
                  width: widget.showIdError ? 2 : 1,
                ),
              ),
            ),
          ),
        ),
        if (widget.showIdError) ...[
          AppSpacing.sizedBoxSm,
          AppText(
            '* ID error, please select user',
            style: TextStyles.caption(context).copyWith(
              color: Colors.red,
              fontSize: AspectSize.scale(context, 12),
            ),
          ),
        ],
      ],
    );
  }

  // ================= COMMON INPUT =================

  Widget _buildInputField(
    BuildContext context, {
    required String label,
    required TextEditingController controller,
    String? errorText,
    required VoidCallback onClearError,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          label,
          style: TextStyles.body(context).copyWith(
            color: AppColor.textOnWhite,
            fontWeight: FontWeight.w400,
            fontSize: AspectSize.scale(context, 14),
          ),
        ),
        AppSpacing.sizedBoxSm,
        CupertinoTextField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: BoxDecoration(
            color: AppColor.white,
            borderRadius: BorderRadius.circular(12),
            border: errorText != null
                ? Border.all(color: Colors.red, width: 2)
                : Border.all(
                    color: AppColor.gold.withValues(alpha: 0.5),
                    width: 1,
                  ),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          onChanged: (_) => onClearError(),
        ),
      ],
    );
  }

  Widget _buildInfoRow(BuildContext context, String text) {
    return Row(
      children: [
        Icon(CupertinoIcons.circle_fill, size: 6, color: AppColor.textOnWhite),
        AppSpacing.sizedBoxSm,
        AppText(text),
      ],
    );
  }

  Widget _buildPublicRechargeRow(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: AppText(
            'Public recharge: Can send coins to all users',
            style: TextStyles.body(context),
          ),
        ),
        CupertinoSwitch(
          value: widget.publicRecharge,
          activeColor: AppColor.gold,
          onChanged: widget.onPublicRechargeChanged,
        ),
      ],
    );
  }
}

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/auth/models/country.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';

class ChargeForMyAccountSection extends StatelessWidget {
  const ChargeForMyAccountSection({
    super.key,
    required this.transferAmountController,
    required this.selectedCountry,
    required this.onCountrySelected,
    this.goldBalance = 0,
  });

  final TextEditingController transferAmountController;
  final Country? selectedCountry;
  final ValueChanged<Country> onCountrySelected;
  final int goldBalance;

  @override
  Widget build(BuildContext context) {
    final nowTime = DateTime.now().toString().substring(0, 19);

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
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow(context, 'Gold balance: $goldBalance'),
          AppSpacing.sizedBoxSm,
          _buildInfoRow(context, 'Now time: $nowTime'),
          AppSpacing.sizedBoxLg,
          _buildLabel(context, 'Country'),
          AppSpacing.sizedBoxSm,
          _buildCountryRow(context),
          AppSpacing.sizedBoxLg,
          _buildLabel(context, 'Payment Methods'),
          AppSpacing.sizedBoxSm,
          _buildSelectableRow(
            context,
            'UPI',
            CupertinoIcons.chevron_right,
            leadingIcon: CupertinoIcons.suit_diamond_fill,
          ),
          AppSpacing.sizedBoxLg,
          _buildInputField(context),
          AppSpacing.sizedBoxMd,
          // AppText(
          //   'Current exchange 100 USDT = 1400000 Gold',
          //   style: TextStyles.caption(context).copyWith(
          //     color: AppColor.textOnWhite,
          //     fontSize: AspectSize.scale(context, 12),
          //     decoration: TextDecoration.none,
          //   ),
          // ),
          // AppSpacing.sizedBoxXs,
          // AppText(
          //   'The maximum input amount of a single order is 10000 USDT',
          //   style: TextStyles.caption(context).copyWith(
          //     color: AppColor.textOnWhite,
          //     fontSize: AspectSize.scale(context, 12),
          //     decoration: TextDecoration.none,
          //   ),
          // ),
          // AppSpacing.sizedBoxMd,
          // _buildInfoRow(context, 'Earn gold 0'),
          // AppSpacing.sizedBoxLg,
          AppText(
            '• Caution:',
            style: TextStyles.body(context).copyWith(
              color: AppColor.textOnWhite,
              fontWeight: FontWeight.w600,
              fontSize: AspectSize.scale(context, 13),
              decoration: TextDecoration.none,
            ),
          ),
          AppSpacing.sizedBoxSm,
          AppText(
            '1. You will got a phone message soon after the payment succeeded.',
            style: TextStyles.caption(context).copyWith(
              color: AppColor.textOnWhite,
              fontSize: AspectSize.scale(context, 12),
              decoration: TextDecoration.none,
            ),
          ),
          AppSpacing.sizedBoxXs,
          AppText(
            '2. Since the payment by bank account could be delay, the process after payment needs 0-2 hours, thank you for waiting.',
            style: TextStyles.caption(context).copyWith(
              color: AppColor.textOnWhite,
              fontSize: AspectSize.scale(context, 12),
              decoration: TextDecoration.none,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String text) {
    return Row(
      children: [
        Icon(CupertinoIcons.circle_fill, size: 6, color: AppColor.textOnWhite),
        AppSpacing.sizedBoxSm,
        AppText(
          text,
          style: TextStyles.body(context).copyWith(
            color: AppColor.textOnWhite,
            fontWeight: FontWeight.w400,
            fontSize: AspectSize.scale(context, 14),
            decoration: TextDecoration.none,
          ),
        ),
      ],
    );
  }

  Widget _buildLabel(BuildContext context, String text) {
    return AppText(
      text,
      style: TextStyles.body(context).copyWith(
        color: AppColor.textOnWhite,
        fontWeight: FontWeight.w400,
        fontSize: AspectSize.scale(context, 14),
        decoration: TextDecoration.none,
      ),
    );
  }

  Widget _buildCountryRow(BuildContext context) {
    final displayText = selectedCountry != null
        ? '${_flagEmoji(selectedCountry!.iso)} ${selectedCountry!.name}'
        : 'Select country';
    return GestureDetector(
      onTap: () async {
        final result = await context.push<Country>(RoutePath.selectCountry);
        if (result != null) {
          onCountrySelected(result);
        }
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColor.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColor.gold.withValues(alpha: 0.5), width: 1),
        ),
        child: Row(
          children: [
            Expanded(
              child: AppText(
                displayText,
                style: TextStyles.body(context).copyWith(
                  color: selectedCountry != null
                      ? AppColor.textOnWhite
                      : AppColor.textOnWhite.withValues(alpha: 0.6),
                  decoration: TextDecoration.none,
                ),
              ),
            ),
            Icon(CupertinoIcons.chevron_right, size: 18, color: AppColor.textOnWhite),
          ],
        ),
      ),
    );
  }

  String _flagEmoji(String? iso) {
    if (iso == null || iso.length != 2) return '';
    return iso.codeUnits.map((c) => String.fromCharCode(c + 127397)).join();
  }

  Widget _buildSelectableRow(
    BuildContext context,
    String text,
    IconData trailingIcon, {
    IconData? leadingIcon,
  }) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColor.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColor.gold.withValues(alpha: 0.5), width: 1),
        ),
        child: Row(
          children: [
            if (leadingIcon != null) ...[
              Icon(leadingIcon, size: 20, color: AppColor.gold),
              AppSpacing.sizedBoxMd,
            ],
            Expanded(
              child: AppText(
                text,
                style: TextStyles.body(context).copyWith(
                  color: AppColor.textOnWhite,
                  decoration: TextDecoration.none,
                ),
              ),
            ),
            Icon(trailingIcon, size: 18, color: AppColor.textOnWhite),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          'Transfer amount',
          style: TextStyles.body(context).copyWith(
            color: AppColor.textOnWhite,
            fontWeight: FontWeight.w400,
            fontSize: AspectSize.scale(context, 14),
            decoration: TextDecoration.none,
          ),
        ),
        AppSpacing.sizedBoxSm,
        CupertinoTextField(
          controller: transferAmountController,
          keyboardType: TextInputType.number,
          decoration: BoxDecoration(
            color: AppColor.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColor.gold.withValues(alpha: 0.5), width: 1),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          style: TextStyles.body(context).copyWith(
            color: AppColor.textOnWhite,
            decoration: TextDecoration.none,
          ),
          placeholderStyle: TextStyles.body(context).copyWith(
            color: AppColor.textOnWhite.withValues(alpha: 0.6),
            decoration: TextDecoration.none,
          ),
        ),
      ],
    );
  }
}

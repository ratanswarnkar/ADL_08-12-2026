import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/assets_const.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/settings/providers/gold_purchase_provider.dart';
import 'package:grandMastii/features/settings/providers/wallet_provider.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/color_const.dart';

/// Exchange rate: 1 diamond = 1 coin (1:1)
const int kDiamondToGoldRate = 1;

/// Minimum diamonds required to exchange
const int kMinDiamondsToExchange = 1000;

class DiamondExchangeSheet extends ConsumerStatefulWidget {
  const DiamondExchangeSheet({super.key});

  @override
  ConsumerState<DiamondExchangeSheet> createState() =>
      _DiamondExchangeSheetState();
}

class _DiamondExchangeSheetState extends ConsumerState<DiamondExchangeSheet> {
  final TextEditingController _diamondController = TextEditingController();
  int _enteredDiamonds = 0;

  @override
  void dispose() {
    _diamondController.dispose();
    super.dispose();
  }

  void _onDiamondChanged(String value) {
    final parsed = int.tryParse(value) ?? 0;
    setState(() {
      _enteredDiamonds = parsed;
    });
  }

  void _showExchangeInfoDialog() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.info_outline, color: AppColor.primary),
            SizedBox(width: AppSpacing.sm),
            Expanded(
              child: AppText(
                'Exchange information',
                style: TextStyles.heading3(
                  context,
                ).copyWith(color: Colors.black),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInfoItem(
                context,
                'You can exchange diamonds only if you have 1000 or more.',
              ),
              AppSpacing.sizedBoxSm,
              _buildInfoItem(
                context,
                'The exchange rate is 1 diamond = 1 coin (1:1).',
              ),
              AppSpacing.sizedBoxSm,
              _buildInfoItem(
                context,
                'If the result is a decimal, the app will ignore the decimal part and keep only the whole number.',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: AppText(
              'Got it',
              style: TextStyles.body(
                context,
              ).copyWith(color: AppColor.primary, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(BuildContext context, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Icon(Icons.circle, size: 6, color: AppColor.primary),
        ),
        SizedBox(width: AppSpacing.sm),
        Expanded(
          child: AppText(
            text,
            style: TextStyles.body(
              context,
            ).copyWith(color: Colors.black87, height: 1.4),
          ),
        ),
      ],
    );
  }

  Future<void> _confirmExchange() async {
    final wallet = ref.read(walletProvider);
    final diamonds = wallet?.diamonds ?? 0;
    if (_enteredDiamonds <= 0) {
      showInfoMessage(context, 'Please enter a valid amount.');
      return;
    }
    if (_enteredDiamonds > diamonds) {
      showErrorMessage(
        context,
        'You only have $diamonds diamonds. Enter up to $diamonds.',
      );
      return;
    }
    if (diamonds < kMinDiamondsToExchange) {
      showInfoMessage(
        context,
        'You need at least $kMinDiamondsToExchange diamonds to exchange.',
      );
      return;
    }
    if (_enteredDiamonds < kMinDiamondsToExchange) {
      showInfoMessage(
        context,
        'Minimum exchange amount is $kMinDiamondsToExchange diamonds.',
      );
      return;
    }

    final user = ref.read(localUserProvider).value;
    if (user == null) {
      showInfoMessage(context, 'Please login again.');
      return;
    }

    final success = await ref
        .read(goldPurchaseControllerProvider.notifier)
        .exchangeDiamondToGold(userId: user.id, diamonds: _enteredDiamonds);

    if (!mounted) return;
    ref.read(goldPurchaseControllerProvider.notifier).reset();

    if (success) {
      showSuccessMessage(
        context,
        'Exchanged $_enteredDiamonds diamonds for gold.',
      );
      Navigator.of(context).pop();
    } else {
      final state = ref.read(goldPurchaseControllerProvider);
      showErrorMessage(context, state.errorMessage ?? 'Exchange failed');
    }
  }

  @override
  Widget build(BuildContext context) {
    final wallet = ref.watch(walletProvider);
    final availableDiamonds = wallet?.diamonds ?? 0;
    final goldEquivalent = _enteredDiamonds * kDiamondToGoldRate;
    final isPurchasing =
        ref.watch(goldPurchaseControllerProvider).status ==
        GoldPurchaseStatus.loading;

    return Container(
      padding: EdgeInsetsGeometry.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
        top: AppSpacing.md,
        bottom: AppSpacing.bottomPad(context) + AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: AppColor.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SingleChildScrollView(
        padding: EdgeInsetsGeometry.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            AppSpacing.sizedBoxLg,
            Row(
              children: [
                Expanded(
                  child: AppText(
                    'Exchange Diamonds to Gold',
                    style: TextStyles.heading3(
                      context,
                    ).copyWith(color: Colors.black),
                  ),
                ),
                GestureDetector(
                  onTap: _showExchangeInfoDialog,
                  child: Padding(
                    padding: EdgeInsetsGeometry.all(AppSpacing.xs),
                    child: Icon(
                      Icons.info_outline_rounded,
                      size: 24,
                      color: AppColor.primary,
                    ),
                  ),
                ),
              ],
            ),
            AppSpacing.sizedBoxSm,
            AppText(
              'Available: $availableDiamonds diamonds',
              style: TextStyles.body(
                context,
              ).copyWith(color: Colors.grey.shade700),
            ),
            AppSpacing.sizedBoxLg,
            TextField(
              controller: _diamondController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: _onDiamondChanged,
              decoration: InputDecoration(
                hintText: 'Enter diamond amount',
                labelText: 'Diamonds',
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(Graphics.diamondIcon, scale: 5),
                    SizedBox(width: AppSpacing.sm),
                  ],
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            AppSpacing.sizedBoxMd,
            GestureDetector(
              onTap: () {
                _diamondController.text = '$availableDiamonds';
                _onDiamondChanged('$availableDiamonds');
              },
              child: AppText(
                'Use all ($availableDiamonds)',
                style: TextStyles.body(
                  context,
                ).copyWith(color: AppColor.primary, fontWeight: FontWeight.w600),
              ),
            ),
            AppSpacing.sizedBoxLg,
            Container(
              padding: EdgeInsetsGeometry.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.md,
              ),
              decoration: BoxDecoration(
                color: Color(0xffffcc33).withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AppText(
                    'You will get',
                    style: TextStyles.body1(
                      context,
                    ).copyWith(color: Colors.black87),
                  ),
                  Row(
                    children: [
                      Image.asset(Graphics.goldCoinIcon, scale: 5),
                      SizedBox(width: AppSpacing.sm),
                      SizedBox(
                        width: ScreenSize.width*0.3,
                        child: AppText(
                          '$goldEquivalent gold',
                          style: TextStyles.heading4(context).copyWith(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (availableDiamonds < kMinDiamondsToExchange)
              Padding(
                padding: EdgeInsetsGeometry.only(bottom: AppSpacing.md),
                child: AppText(
                  'Minimum $kMinDiamondsToExchange diamonds required to exchange.',
                  style: TextStyles.caption(
                    context,
                  ).copyWith(color: Colors.orange.shade800),
                ),
              ),
            AppSpacing.sizedBoxLg,
            AppButton(
              isLoading: isPurchasing,
              isEnabled:
                  _enteredDiamonds >= kMinDiamondsToExchange &&
                  _enteredDiamonds <= availableDiamonds &&
                  availableDiamonds >= kMinDiamondsToExchange,
              color: AppColor.primary,
              text: 'Confirm Exchange',
              onPressed:
                  _enteredDiamonds >= kMinDiamondsToExchange &&
                      _enteredDiamonds <= availableDiamonds &&
                      availableDiamonds >= kMinDiamondsToExchange
                  ? _confirmExchange
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

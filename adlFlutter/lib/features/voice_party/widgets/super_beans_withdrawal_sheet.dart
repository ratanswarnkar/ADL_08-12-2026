import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/app_validations.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/voice_party/models/bank_account.dart';
import 'package:grandMastii/features/voice_party/models/super_beans_withdrawal_request.dart';
import 'package:grandMastii/features/voice_party/providers/bank_account_provider.dart';
import 'package:grandMastii/features/voice_party/providers/super_beans_provider.dart';
import 'package:grandMastii/features/voice_party/widgets/add_bank_account_sheet.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/app_text_form_field.dart';

double _parseDollarValue(String value) {
  final cleaned = value.replaceAll(RegExp(r'[^\d.]'), '');
  return double.tryParse(cleaned) ?? 0;
}

class SuperBeansWithdrawalSheet extends ConsumerStatefulWidget {
  const SuperBeansWithdrawalSheet({
    super.key,
    required this.userId,
    required this.maxSuperbeans,
    required this.dollarValue,
  });

  final int userId;
  final int maxSuperbeans;
  final String dollarValue;

  @override
  ConsumerState<SuperBeansWithdrawalSheet> createState() =>
      _SuperBeansWithdrawalSheetState();
}

class _SuperBeansWithdrawalSheetState
    extends ConsumerState<SuperBeansWithdrawalSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  BankAccount? _selectedAccount;

  double get _maxDollars => _parseDollarValue(widget.dollarValue);

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  bool get _canSubmit {
    if (_selectedAccount == null) return false;
    final amount = double.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0 || amount > _maxDollars) return false;
    return !ref.read(superBeansWithdrawalControllerProvider);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _selectedAccount == null) return;

    final amount = double.parse(_amountController.text.trim());
    final request = WithdrawalRequest(
      userId: widget.userId,
      bankAccountId: _selectedAccount!.id,
      amount: amount,
    );

    final error = await ref
        .read(superBeansWithdrawalControllerProvider.notifier)
        .submit(request);

    if (!mounted) return;
    if (error != null) {
      showErrorMessage(context, error);
      return;
    }

    ref.invalidate(superBeansProvider(widget.userId));
    ref.invalidate(withdrawalHistoryProvider(widget.userId));
    ref.invalidate(bankAccountsProvider(widget.userId));
    Navigator.of(context).pop(true);
    showSuccessMessage(context, 'Withdrawal request submitted successfully');
  }

  @override
  Widget build(BuildContext context) {
    final accountsAsync = ref.watch(bankAccountsProvider(widget.userId));
    final isSubmitting = ref.watch(superBeansWithdrawalControllerProvider);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final sheetHeight = MediaQuery.of(context).size.height * 0.82;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        height: sheetHeight,
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.bottomPad(context),
        ),
        decoration: const BoxDecoration(
          color: AppColor.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            AppSpacing.sizedBoxMd,
            AppText(
              'Withdraw Super Beans',
              style: TextStyles.heading4(context),
            ),
            AppSpacing.sizedBoxSm,
            AppText(
              'Available: ${widget.maxSuperbeans} beans (${widget.dollarValue})',
              style: TextStyles.caption(context).copyWith(
                color: AppColor.textOnWhite.withValues(alpha: 0.6),
              ),
            ),
            AppSpacing.sizedBoxMd,
            AppText(
              'Select account',
              style: TextStyles.body(context).copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            AppSpacing.sizedBoxSm,
            Expanded(
              child: accountsAsync.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(
                  child: AppText(
                    e.toString(),
                    textAlign: TextAlign.center,
                    style: TextStyles.caption(context),
                  ),
                ),
                data: (accounts) => ListView(
                  children: [
                    ...accounts.map(
                      (account) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _AccountSelectTile(
                          account: account,
                          selected: _selectedAccount?.id == account.id,
                          onTap: () => setState(() {
                            _selectedAccount = account;
                          }),
                        ),
                      ),
                    ),
                    _addAccountTile(),
                    if (_selectedAccount != null) ...[
                      AppSpacing.sizedBoxMd,
                      Form(
                        key: _formKey,
                        child: AppTextFormField(
                          controller: _amountController,
                          labelText: 'Withdrawal amount (\$)',
                          hintText: '0.00',
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'^\d*\.?\d{0,2}'),
                            ),
                          ],
                          validator: (v) =>
                              AppValidations.validateWithdrawalDollarAmount(
                            v,
                            _maxDollars,
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            AppSpacing.sizedBoxMd,
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _canSubmit ? _submit : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColor.primary,
                  disabledBackgroundColor:
                      AppColor.primary.withValues(alpha: 0.35),
                  foregroundColor: AppColor.white,
                  disabledForegroundColor:
                      AppColor.white.withValues(alpha: 0.7),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: isSubmitting
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColor.white,
                        ),
                      )
                    : const AppText(
                        'Submit withdrawal',
                        color: AppColor.white,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _addAccountTile() {
    return InkWell(
      onTap: () => showAddBankAccountSheet(context, widget.userId).then((added) {
        if (added == true) {
          ref.invalidate(bankAccountsProvider(widget.userId));
        }
      }),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          border: Border.all(
            color: AppColor.primary.withValues(alpha: 0.35),
            style: BorderStyle.solid,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_circle_outline, color: AppColor.primary, size: 20),
            AppSpacing.sizedBoxSm,
            AppText(
              'Add UPI or Bank Account',
              style: TextStyles.body(context).copyWith(
                color: AppColor.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountSelectTile extends StatelessWidget {
  const _AccountSelectTile({
    required this.account,
    required this.selected,
    required this.onTap,
  });

  final BankAccount account;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: selected
              ? AppColor.primary.withValues(alpha: 0.08)
              : AppColor.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? AppColor.primary
                : Colors.black12,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              account.isUpi
                  ? Icons.account_balance_wallet_outlined
                  : Icons.account_balance_outlined,
              color: AppColor.primary,
            ),
            AppSpacing.sizedBoxMd,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    account.displayTitle,
                    style: TextStyles.body(context).copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  AppSpacing.sizedBoxXs,
                  AppText(
                    account.displaySubtitle,
                    style: TextStyles.caption(context).copyWith(
                      color: AppColor.textOnWhite.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: selected ? AppColor.primary : Colors.grey,
            ),
          ],
        ),
      ),
    );
  }
}

Future<bool?> showSuperBeansWithdrawalSheet(
  BuildContext context, {
  required int userId,
  required int maxSuperbeans,
  required String dollarValue,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => SuperBeansWithdrawalSheet(
      userId: userId,
      maxSuperbeans: maxSuperbeans,
      dollarValue: dollarValue,
    ),
  );
}

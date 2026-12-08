import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/app_validations.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/voice_party/models/bank_account.dart';
import 'package:grandMastii/features/voice_party/providers/bank_account_provider.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/app_text_form_field.dart';

enum _AddAccountStep { chooseMethod, form }

class AddBankAccountSheet extends ConsumerStatefulWidget {
  const AddBankAccountSheet({super.key, required this.userId});

  final int userId;

  @override
  ConsumerState<AddBankAccountSheet> createState() =>
      _AddBankAccountSheetState();
}

class _AddBankAccountSheetState extends ConsumerState<AddBankAccountSheet> {
  final _formKey = GlobalKey<FormState>();
  final _upiController = TextEditingController();
  final _holderController = TextEditingController();
  final _accountController = TextEditingController();
  final _ifscController = TextEditingController();
  final _bankController = TextEditingController();
  final _branchController = TextEditingController();

  _AddAccountStep _step = _AddAccountStep.chooseMethod;
  String? _accountType;

  @override
  void dispose() {
    _upiController.dispose();
    _holderController.dispose();
    _accountController.dispose();
    _ifscController.dispose();
    _bankController.dispose();
    _branchController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _accountType == null) return;

    final request = AddBankAccountRequest(
      userId: widget.userId,
      accountType: _accountType!,
      upiId: _accountType == 'upi' ? _upiController.text.trim() : null,
      accountHolderName:
          _accountType == 'bank' ? _holderController.text.trim() : null,
      bankName: _accountType == 'bank' ? _bankController.text.trim() : null,
      accountNumber: _accountType == 'bank'
          ? _accountController.text.replaceAll(RegExp(r'\s'), '')
          : null,
      ifscCode: _accountType == 'bank'
          ? _ifscController.text.trim().toUpperCase()
          : null,
      branchName: _accountType == 'bank' ? _branchController.text.trim() : null,
    );

    final error = await ref
        .read(bankAccountActionControllerProvider.notifier)
        .addAccount(request);

    if (!mounted) return;
    if (error != null) {
      showErrorMessage(context, error);
      return;
    }

    ref.invalidate(bankAccountsProvider(widget.userId));
    Navigator.of(context).pop(true);
    showSuccessMessage(context, 'Account added successfully');
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = ref.watch(bankAccountActionControllerProvider);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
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
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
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
              Row(
                children: [
                  if (_step == _AddAccountStep.form)
                    IconButton(
                      onPressed: isSubmitting
                          ? null
                          : () => setState(() {
                                _step = _AddAccountStep.chooseMethod;
                                _accountType = null;
                              }),
                      icon: const Icon(Icons.arrow_back),
                    ),
                  Expanded(
                    child: AppText(
                      _step == _AddAccountStep.chooseMethod
                          ? 'Add Account'
                          : _accountType == 'upi'
                              ? 'Add UPI'
                              : 'Add Bank Account',
                      style: TextStyles.heading4(context),
                    ),
                  ),
                ],
              ),
              AppSpacing.sizedBoxLg,
              if (_step == _AddAccountStep.chooseMethod) ...[
                _methodTile(
                  title: 'UPI',
                  subtitle: 'Add UPI ID for withdrawals',
                  icon: Icons.account_balance_wallet_outlined,
                  onTap: () => setState(() {
                    _accountType = 'upi';
                    _step = _AddAccountStep.form;
                  }),
                ),
                AppSpacing.sizedBoxMd,
                _methodTile(
                  title: 'Bank Account',
                  subtitle: 'Add bank account details',
                  icon: Icons.account_balance_outlined,
                  onTap: () => setState(() {
                    _accountType = 'bank';
                    _step = _AddAccountStep.form;
                  }),
                ),
              ] else
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      if (_accountType == 'upi')
                        AppTextFormField(
                          controller: _upiController,
                          labelText: 'UPI ID',
                          hintText: 'yourname@upi',
                          validator: AppValidations.validateUpiId,
                        )
                      else ...[
                        AppTextFormField(
                          controller: _holderController,
                          labelText: 'Account holder name',
                          validator: AppValidations.validateAccountHolderName,
                        ),
                        AppSpacing.sizedBoxMd,
                        AppTextFormField(
                          controller: _bankController,
                          labelText: 'Bank name',
                          validator: AppValidations.validateBankName,
                        ),
                        AppSpacing.sizedBoxMd,
                        AppTextFormField(
                          controller: _accountController,
                          labelText: 'Account number',
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          validator: AppValidations.validateAccountNumber,
                        ),
                        AppSpacing.sizedBoxMd,
                        AppTextFormField(
                          controller: _ifscController,
                          labelText: 'IFSC code',
                          validator: AppValidations.validateIfscCode,
                          onChanged: (v) {
                            final upper = v.toUpperCase();
                            if (upper != v) {
                              _ifscController.value = TextEditingValue(
                                text: upper,
                                selection: TextSelection.collapsed(
                                  offset: upper.length,
                                ),
                              );
                            }
                          },
                        ),
                        AppSpacing.sizedBoxMd,
                        AppTextFormField(
                          controller: _branchController,
                          labelText: 'Branch name',
                          validator: AppValidations.validateBranchName,
                        ),
                      ],
                      AppSpacing.sizedBoxLg,
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: isSubmitting ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColor.primary,
                            foregroundColor: AppColor.white,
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
                                  'Save account',
                                  color: AppColor.white,
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _methodTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          border: Border.all(color: AppColor.primary.withValues(alpha: 0.2)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColor.primary),
            AppSpacing.sizedBoxMd,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(title, style: TextStyles.body(context)),
                  AppText(
                    subtitle,
                    style: TextStyles.caption(context).copyWith(
                      color: AppColor.textOnWhite.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: AppColor.textOnWhite.withValues(alpha: 0.4),
            ),
          ],
        ),
      ),
    );
  }
}

Future<bool?> showAddBankAccountSheet(BuildContext context, int userId) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => AddBankAccountSheet(userId: userId),
  );
}

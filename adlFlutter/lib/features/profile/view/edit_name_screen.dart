import 'package:grandMastii/core/localization/localization.dart';
import 'package:grandMastii/core/localization/models/translation_keys.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/extensions/translation_extension.dart';

import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/color_const.dart';
import '../../../core/utils/app_messaging.dart';
import '../../../shared/widgets/app_app_bar.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text.dart';
import '../../auth/widgets/register_nickname_step.dart';
import '../providers/profile_edit_provider.dart';

class EditNameScreen extends ConsumerStatefulWidget {
  const EditNameScreen({super.key, this.initialName});

  final String? initialName;

  @override
  ConsumerState<EditNameScreen> createState() => _EditNameScreenState();
}

class _EditNameScreenState extends ConsumerState<EditNameScreen> {
  late final TextEditingController _controller;
  late final provider =
      editNameControllerProvider(widget.initialName ?? '');

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName ?? '');
    _controller.addListener(_handleInput);
  }

  void _handleInput() {
    ref.read(provider.notifier).onChanged(_controller.text);
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_handleInput)
      ..dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final controller = ref.read(provider.notifier);
    final updated = await controller.save();
    if (!mounted || updated == null) return;
    showSuccessMessage(context, 'Name updated');
    context.pop(updated);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(provider);
    ref.listen<EditNameState>(provider, (previous, next) {
      final message = next.errorMessage;
      if (message != null && message.isNotEmpty && message != previous?.errorMessage) {
        showErrorMessage(context, message);
      }
    });
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColor.white,
      appBar: AppAppBar(
        title: TranslationKeys.profileName.tr(ref),
        backgroundColor: AppColor.white,
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: AppText(
              TranslationKeys.commonSkip.tr(ref),
              style: TextStyles.body1(context).copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                'Name',
                style: TextStyles.body1(context).copyWith(
                  color: Colors.grey.shade500,
                ),
              ),
              AppSpacing.sizedBoxSm,
              NicknameInput(
                ref: ref,
                shouldShowInnerCount: false,
                controller: _controller,
                onChanged: (v){},
                maxLength: 30,
              ),
              AppSpacing.sizedBoxSm,
              Align(
                alignment: Alignment.centerRight,
                child: AppText(
                  '${state.value.length}/${state.maxLength}',
                  style: TextStyles.caption(context).copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              AppButton(
                text: state.isSaving ? 'Saving...' : 'Save',
                isEnabled: state.canSubmit,
                isLoading: state.isSaving,
                width: double.infinity,
                onPressed: state.canSubmit ? _handleSave : null,
              ),
              AppSpacing.sizedBoxSm,
            ],
          ),
        ),
      ),
    );
  }
}


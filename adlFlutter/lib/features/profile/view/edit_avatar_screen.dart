import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/app_messaging.dart';
import '../../../core/utils/color_const.dart';
import '../../../features/auth/constants/avatar_presets.dart';
import '../../../shared/widgets/app_app_bar.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text.dart';
import '../providers/profile_edit_provider.dart';

class EditAvatarScreen extends ConsumerWidget {
  EditAvatarScreen({super.key, this.initialAvatar})
    : provider = editAvatarControllerProvider(initialAvatar);

  final String? initialAvatar;
  final provider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(provider);
    ref.listen<EditAvatarState>(provider, (previous, next) {
      final message = next.errorMessage;
      if (message != null &&
          message.isNotEmpty &&
          message != previous?.errorMessage) {
        showErrorMessage(context, message);
      }
    });
    final controller = ref.read(provider.notifier);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColor.white,
      appBar: AppAppBar(
        title: 'Choose avatar',
        backgroundColor: AppColor.white,
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            bottom: AppSpacing.bottomPad(context),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppSpacing.sizedBoxLg,
              Center(
                child: CircleAvatar(
                  radius: 60,
                  backgroundColor: theme.colorScheme.primary.withValues(
                    alpha: .12,
                  ),
                  backgroundImage: NetworkImage(state.selectedAvatar),
                ),
              ),
              AppSpacing.sizedBoxLg,
              AppText(
                'Select from presets',
                style: TextStyles.body1(context).copyWith(
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w600,
                ),
              ),
              AppSpacing.sizedBoxSm,
              Expanded(
                child: GridView.builder(
                  itemCount: kPresetAvatars.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                  ),
                  itemBuilder: (context, index) {
                    final avatar = kPresetAvatars[index];
                    final isActive = avatar == state.selectedAvatar;
                    return GestureDetector(
                      onTap: () => controller.selectAvatar(avatar),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: isActive
                                ? theme.colorScheme.primary
                                : Colors.grey.shade200,
                            width: isActive ? 2 : 1,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.network(avatar, fit: BoxFit.cover),
                        ),
                      ),
                    );
                  },
                ),
              ),
              AppSpacing.sizedBoxSm,
              AppButton(
                text: state.isSaving ? 'Saving...' : 'Save',
                width: double.infinity,
                isEnabled: state.canSubmit,
                isLoading: state.isSaving,
                onPressed: state.canSubmit
                    ? () async {
                        final updated = await controller.save();
                        if (updated != null && context.mounted) {
                          showSuccessMessage(
                            context,
                            'Avatar updated successfully',
                          );
                          context.pop(updated);
                        }
                      }
                    : null,
              ),
              AppSpacing.sizedBoxSm,
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:grandMastii/shared/widgets/loading_interaction_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/app_messaging.dart';
import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/color_const.dart';
import '../../../shared/widgets/app_app_bar.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text.dart';
import '../../settings/providers/config_provider.dart';
import '../providers/profile_edit_provider.dart';

class EditInterestsScreen extends ConsumerStatefulWidget {
  const EditInterestsScreen({super.key});

  @override
  ConsumerState<EditInterestsScreen> createState() =>
      _EditInterestsScreenState();
}

class _EditInterestsScreenState extends ConsumerState<EditInterestsScreen> {
  static const int maxInterests = 10;
  // static const int initialDisplayCount = 20; // Show first 20, then "View All"

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final interests = ref.watch(interestsProvider);
    final state = ref.watch(editInterestsControllerProvider);
    ref.listen<EditInterestsState>(editInterestsControllerProvider, (
      previous,
      next,
    ) {
      final message = next.errorMessage;
      if (message != null &&
          message.isNotEmpty &&
          message != previous?.errorMessage) {
        showErrorMessage(context, message);
      }
    });
    final controller = ref.read(editInterestsControllerProvider.notifier);

    final selectedCount = state.selectedInterests.length;
    final isMaxReached = selectedCount >= maxInterests;
    // final showViewAll = interests.length > initialDisplayCount;

    return Scaffold(
      backgroundColor: AppColor.white,
      appBar: AppAppBar(
        backgroundColor: AppColor.white,
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: AppText(
              'Skip',
              style: TextStyles.body1(
                context,
              ).copyWith(color: theme.colorScheme.primary),
            ),
          ),
        ],
        title: '',
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Progress indicator
          Container(
            padding: EdgeInsets.only(
              left: AppSpacing.md,
              right: AppSpacing.md,
              top: AppSpacing.sm,
            ),
            child: Row(
              children: List.generate(10, (index) {
                return Expanded(
                  child: Container(
                    height: 3,
                    margin: EdgeInsets.only(
                      right: index < 9 ? AppSpacing.xs : 0,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                );
              }),
            ),
          ),
          SizedBox(height: AppSpacing.xl),
          AppText(
            padding: EdgeInsetsGeometry.only(
              left: AppSpacing.md,
              right: AppSpacing.md,
            ),
            'My Interests',
            style: TextStyles.heading2(
              context,
            ).copyWith(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: AppSpacing.sm),
          AppText(
            padding: EdgeInsetsGeometry.only(
              left: AppSpacing.md,
              right: AppSpacing.md,
            ),
            textAlign: TextAlign.center,
            "It's the perfect opportunity to show a little more about yourself.",
            style: TextStyles.body1(context).copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          SizedBox(height: AppSpacing.xl),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (interests.isEmpty)
                    Center(
                      child: Padding(
                        padding: EdgeInsets.all(AppSpacing.xl),
                        child: AppText(
                          'Loading interests...',
                          style: TextStyles.body(context).copyWith(
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: 0.5,
                            ),
                          ),
                        ),
                      ),
                    )
                  else
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        // Show first N interests
                        ...interests.map((interest) {
                          return _InterestChip(
                            interest: interest,
                            isSelected: state.selectedInterests.contains(
                              interest.id,
                            ),
                            isDisabled:
                                !state.selectedInterests.contains(
                                  interest.id,
                                ) &&
                                isMaxReached,
                            onTap: () => controller.toggleInterest(interest.id),
                          );
                        }),
                        // "View All" button if there are more interests
                      ],
                    ),
                  SizedBox(height: AppSpacing.xl),
                ],
              ),
            ),
          ),
          // Bottom button
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: AppColor.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              bottom: true,
              child: AppButton(
                isLoading: state.isSaving,
                text: 'Save $selectedCount/$maxInterests',
                onPressed: selectedCount > 0
                    ? () async {
                        final success = await controller.save();
                        if (success && context.mounted) {
                          context.pop();
                        }
                      }
                    : null,
                isEnabled: selectedCount > 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InterestChip extends StatelessWidget {
  const _InterestChip({
    required this.interest,
    required this.isSelected,
    required this.isDisabled,
    required this.onTap,
  });

  final dynamic interest; // Interest model
  final bool isSelected;
  final bool isDisabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: isDisabled ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.all(1.5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          gradient: isSelected
              ? LinearGradient(
                  colors: [Colors.teal.shade400, Colors.purple.shade400],
                )
              : null,
          color: isSelected
              ? null
              : (isDisabled
                    ? theme.colorScheme.onSurface.withValues(alpha: 0.04)
                    : Colors.transparent),
        ),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: isSelected
                  ? Colors.transparent
                  : theme.colorScheme.onSurface.withValues(alpha: 0.2),
              width: 1.5,
            ),
            color: AppColor.white,
          ),
          child: AppText(
            interest.interestName,
            style: TextStyles.body1(context).copyWith(
              color: isSelected
                  ? Colors.black
                  : (isDisabled
                        ? theme.colorScheme.onSurface.withValues(alpha: 0.4)
                        : theme.colorScheme.onSurface),
              fontWeight: FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}

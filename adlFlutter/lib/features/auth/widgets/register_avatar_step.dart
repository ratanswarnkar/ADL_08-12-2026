import 'package:grandMastii/core/localization/localization.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/avatar_presets.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../settings/providers/config_provider.dart';
import '../providers/register_provider.dart';
import '../providers/register_state.dart';

class RegisterAvatarStep extends ConsumerWidget {
  const RegisterAvatarStep({
    super.key,
    required this.selectedAvatar,
    required this.selectedInterests,
    required this.onAvatarSelected,
    required this.onInterestToggle,
    required this.onShuffleAvatar,
    required this.onNext,
  });

  final String? selectedAvatar;
  final List<int> selectedInterests;
  final ValueChanged<String> onAvatarSelected;
  final ValueChanged<int> onInterestToggle;
  final VoidCallback onShuffleAvatar;
  final ValueChanged<String> onNext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    // Get gender from register state to filter avatars
    final registerState = ref.watch(registerControllerProvider);
    final selectedGender = registerState.selectedGender;

    // Get appropriate avatars based on gender
    final maleAvatars = ref.watch(avatarsProvider);
    final femaleAvatars = ref.watch(femaleAvatarsProvider);

    // Filter avatars based on selected gender
    final avtarList = selectedGender == GenderSelection.female
        ? femaleAvatars
        : maleAvatars;
    final selectedCount = selectedInterests.length;

    // Get available avatar URLs from the filtered list
    final availableAvatarUrls = avtarList.map((e) => e.avatarUrl).toList();

    // Determine selected avatar - use selected if valid, otherwise use first available or preset
    final selected =
        selectedAvatar != null && availableAvatarUrls.contains(selectedAvatar!)
        ? selectedAvatar!
        : (availableAvatarUrls.isNotEmpty
              ? availableAvatarUrls.first
              : kPresetAvatars.first);

    // Helper function to get next avatar from available list
    String nextAvatar() {
      if (availableAvatarUrls.isEmpty) {
        // Fallback to preset avatars if no avatars available
        final currentIndex = kPresetAvatars.indexOf(selected);
        final nextIndex = currentIndex == -1
            ? 0
            : (currentIndex + 1) % kPresetAvatars.length;
        return kPresetAvatars[nextIndex];
      }

      final currentIndex = availableAvatarUrls.indexOf(selected);
      final nextIndex = currentIndex == -1
          ? 0
          : (currentIndex + 1) % availableAvatarUrls.length;
      return availableAvatarUrls[nextIndex];
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          AppText(
            TranslationKeys.authSelectAvatar.tr(ref),
            style: TextStyles.heading3(
              context,
            ).copyWith(color: AppColor.bottomNavDarkBg),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: AppSpacing.lg * 2.5),
          Stack(
            alignment: AlignmentGeometry.center,
            clipBehavior: Clip.none,
            children: [
              Container(
                height: ScreenSize.height / 6,
                alignment: Alignment.bottomCenter,
                padding: EdgeInsets.only(bottom: AppSpacing.md),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: Colors.white,
                  border: Border.all(color: Colors.grey.shade200, width: 0.5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withValues(alpha: 0.2),
                      blurRadius: 5,
                      offset: Offset(0, 3),
                    ),
                  ],
                  // color: theme.dividerColor.withValues(alpha: 0.4),
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: List.generate(avtarList.length, (index) {
                      final avatar = avtarList[index];
                      final bool isActive = avatar.avatarUrl == selected;
                      return GestureDetector(
                        onTap: () => onAvatarSelected(avatar.avatarUrl),
                        child: Padding(
                          padding: EdgeInsets.only(
                            left: AppSpacing.sm,
                            right: index == avtarList.length - 1
                                ? AppSpacing.sm
                                : 0,
                          ),
                          child: _AvatarOption(
                            imageUrl: avatar.avatarUrl,
                            isSelected: isActive,
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
              Positioned(
                top: (ScreenSize.height / 6) * -.26,
                child: _SelectedAvatarPreview(
                  imageUrl: selected,
                  onShuffle: () {
                    final avatar = nextAvatar();
                    onAvatarSelected(avatar);
                    onShuffleAvatar();
                  },
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.lg),
          AppText(
            TranslationKeys.authLetEverybodyKnowInterests.tr(ref),
            style: TextStyles.body1(
              context,
            ).copyWith(color: AppColor.gold, fontWeight: FontWeight.normal),
            fontWeight: FontWeight.normal,
          ),
          SizedBox(height: AppSpacing.md),
          Expanded(
            child: Consumer(
              builder: (context, ref, child) {
                final interests = ref.watch(interestsProvider);

                if (interests.isEmpty) {
                  return Center(
                    child: AppText(
                      'Loading interests...',
                      style: TextStyles.body(context).copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.5,
                        ),
                      ),
                    ),
                  );
                }

                final maxInterests = 10;
                final isMaxReached = selectedCount >= maxInterests;

                return SingleChildScrollView(
                  child: Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    alignment: WrapAlignment.center,
                    children: interests.map((interest) {
                      final interestName = interest.interestName;
                      final interestId = interest.id;
                      final bool isSelected = selectedInterests.contains(
                        interestId,
                      );
                      final bool isDisabled = !isSelected && isMaxReached;

                      return FilterChip(
                        label: Text(interestName),
                        selected: isSelected,
                        onSelected: isDisabled
                            ? null
                            : (_) => onInterestToggle(interestId),
                        showCheckmark: false,
                        selectedColor: theme.colorScheme.primary.withValues(
                          alpha: 0.15,
                        ),
                        backgroundColor: isDisabled
                            ? theme.colorScheme.onSurface.withValues(
                                alpha: 0.04,
                              )
                            : theme.colorScheme.onSurface.withValues(
                                alpha: 0.08,
                              ),
                        labelStyle: theme.textTheme.bodyMedium?.copyWith(
                          color: isSelected
                              ? theme.colorScheme.primary
                              : isDisabled
                              ? theme.colorScheme.onSurface.withValues(
                                  alpha: 0.4,
                                )
                              : theme.colorScheme.onSurface,
                        ),
                        shape: StadiumBorder(
                          side: BorderSide(
                            color: isSelected
                                ? theme.colorScheme.primary
                                : Colors.transparent,
                          ),
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs,
                        ),
                      );
                    }).toList(),
                  ),
                );
              },
            ),
          ),
          SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppText(
                '($selectedCount/10)',
                style: TextStyles.viewAllBtn(context).copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                ),
              ),
              AppButton(
                width: ScreenSize.width / 3,
                text: TranslationKeys.authNext.tr(ref),
                iconAlign: 'right',
                icon: Icons.arrow_forward,
                onPressed: () => onNext(selected),
                isEnabled: true,
              ),
            ],
          ),
          SizedBox(height: AppSpacing.bottomPad(context)),
        ],
      ),
    );
  }
}

class _SelectedAvatarPreview extends StatelessWidget {
  const _SelectedAvatarPreview({
    required this.imageUrl,
    required this.onShuffle,
  });

  final String imageUrl;
  final VoidCallback onShuffle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profileSize = ScreenSize.width / 5;
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        Container(
          width: profileSize,
          height: profileSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: theme.primaryColor),
            boxShadow: [
              BoxShadow(
                color: theme.colorScheme.primary.withValues(alpha: 0.1),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipOval(child: Image.network(imageUrl, fit: BoxFit.cover)),
        ),
        Positioned(
          top: 0,
          right: 0,
          child: GestureDetector(
            onTap: onShuffle,
            child: Material(
              color: theme.colorScheme.primary,
              shape: OutlineInputBorder(
                borderRadius: BorderRadius.circular(50),
                borderSide: BorderSide(color: Colors.white, width: 1.5),
              ),
              child: Padding(
                padding: const EdgeInsets.all(1.0),
                child: Icon(Icons.refresh, color: Colors.white, size: 20),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AvatarOption extends StatelessWidget {
  const _AvatarOption({required this.imageUrl, required this.isSelected});

  final String imageUrl;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected ? AppColor.primary : Colors.transparent,
          width: 3,
        ),
      ),
      child: CachedCircleAvatar(imageUrl: imageUrl, radius: 32),
    );
  }
}

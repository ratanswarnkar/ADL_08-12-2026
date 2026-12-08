import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/app_messaging.dart';
import '../../../core/utils/color_const.dart';
import '../../../shared/widgets/app_app_bar.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text.dart';
import '../../../shared/widgets/cached_image.dart';
import '../models/avatar_history.dart';
import '../providers/avatar_history_provider.dart';

class AvatarHistoryScreen extends ConsumerWidget {
  const AvatarHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(avatarHistoryControllerProvider);
    final controller = ref.read(avatarHistoryControllerProvider.notifier);

    ref.listen<AvatarHistoryState>(avatarHistoryControllerProvider, (
      previous,
      next,
    ) {
      final message = next.errorMessage;
      if (message != null &&
          message.isNotEmpty &&
          (previous?.errorMessage != message)) {
        showErrorMessage(context, message);
      }
    });

    return Scaffold(
      backgroundColor: AppColor.white,
      appBar: AppAppBar(
        title: 'Avatar History',
        backgroundColor: AppColor.white,
      ),
      body: SafeArea(
        child: state.isLoading
            ? const Center(child: CircularProgressIndicator())
            : state.avatarHistory.isEmpty
            ? _EmptyState(onRefresh: controller.refresh)
            : _AvatarHistoryGrid(
                avatarHistory: state.avatarHistory,
                currentAvatar: state.currentAvatar,
                onSelectAvatar: controller.switchToAvatar,
                isSwitching: state.isSwitchingAvatar,
              ),
      ),
    );
  }
}

class _AvatarHistoryGrid extends StatelessWidget {
  const _AvatarHistoryGrid({
    required this.avatarHistory,
    required this.currentAvatar,
    required this.onSelectAvatar,
    required this.isSwitching,
  });

  final List<AvatarHistory> avatarHistory;
  final AvatarHistory? currentAvatar;
  final Future<bool> Function(String) onSelectAvatar;
  final bool isSwitching;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        top: AppSpacing.lg,
        bottom: AppSpacing.bottomPad(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            'Choose from your avatar history',
            style: TextStyles.heading3(context),
          ),
          AppSpacing.sizedBoxMd,
          AppText(
            'Select an avatar to use as your current profile picture.',
            style: TextStyles.body(
              context,
            ).copyWith(color: Colors.grey.shade600),
          ),
          AppSpacing.sizedBoxXl,
          Expanded(
            child: GridView.builder(
              itemCount: avatarHistory.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 1,
              ),
              itemBuilder: (context, index) {
                final avatar = avatarHistory[index];
                final isCurrent = avatar.avatarUrl == currentAvatar?.avatarUrl;

                return _AvatarGridItem(
                  avatar: avatar,
                  isCurrent: isCurrent,
                  isSwitching: isSwitching,
                  onSelect: () async {
                    if (isCurrent) return; // Already selected

                    final success = await onSelectAvatar(avatar.avatarUrl);
                    if (success && context.mounted) {
                      showSuccessMessage(
                        context,
                        'Avatar updated successfully!',
                      );
                    }
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AvatarGridItem extends StatelessWidget {
  const _AvatarGridItem({
    required this.avatar,
    required this.isCurrent,
    required this.onSelect,
    required this.isSwitching,
  });

  final AvatarHistory avatar;
  final bool isCurrent;
  final VoidCallback onSelect;
  final bool isSwitching;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isSwitching ? null : onSelect,
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: isCurrent ? AppColor.primary : Colors.grey.shade300,
            width: isCurrent ? 3 : 1,
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            ClipOval(
              child:
                  avatar.avatarType == AvatarType.uploaded &&
                      !avatar.avatarUrl.startsWith('http')
                  ? Image.file(
                      File(avatar.avatarUrl),
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: AppColor.primary.withValues(alpha: 0.1),
                          child: Icon(
                            Icons.person,
                            color: AppColor.primary.withValues(alpha: 0.5),
                          ),
                        );
                      },
                    )
                  : CachedImage(
                      imageUrl: avatar.avatarUrl,
                      fit: BoxFit.cover,
                      placeholder: Container(
                        color: AppColor.primary.withValues(alpha: 0.1),
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                      errorWidget: Container(
                        color: AppColor.primary.withValues(alpha: 0.1),
                        child: Icon(
                          Icons.person,
                          color: AppColor.primary.withValues(alpha: 0.5),
                        ),
                      ),
                    ),
            ),
            if (isCurrent)
              Positioned(
                bottom: 4,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColor.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: AppText(
                    'Current',
                    style: TextStyles.caption(context).copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 10,
                    ),
                  ),
                ),
              ),
            if (isSwitching)
              Container(
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onRefresh});

  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColor.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.history,
                size: 48,
                color: AppColor.primary.withValues(alpha: 0.5),
              ),
            ),
            AppSpacing.sizedBoxLg,
            AppText(
              'No avatar history yet',
              style: TextStyles.heading3(context),
              textAlign: TextAlign.center,
            ),
            AppSpacing.sizedBoxMd,
            AppText(
              'Your avatar history will appear here once you start using different avatars.',
              style: TextStyles.body(
                context,
              ).copyWith(color: Colors.grey.shade600),
              textAlign: TextAlign.center,
            ),
            AppSpacing.sizedBoxXl,
            AppButton(
              text: 'Refresh',
              onPressed: onRefresh,
              color: Colors.grey.shade200,
              textColor: Colors.black,
            ),
          ],
        ),
      ),
    );
  }
}

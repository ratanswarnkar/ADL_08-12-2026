import 'package:grandMastii/core/localization/extensions/translation_extension.dart';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/features/social_media/providers/post_interaction_provider.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/localization/models/translation_keys.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/bottom_sheet_layout.dart';

void showPostOwnerActionsSheet(BuildContext context, {required int postId}) {
  showModalBottomSheet(
    backgroundColor: Colors.transparent,
    context: context,
    builder: (_) {
      return MyMomentsActionSheet(postId: postId);
    },
  );
}

class MyMomentsActionSheet extends ConsumerStatefulWidget {
  const MyMomentsActionSheet({super.key, required this.postId});

  final int postId;

  @override
  ConsumerState<MyMomentsActionSheet> createState() =>
      _MyMomentsActionSheetState();
}

class _MyMomentsActionSheetState extends ConsumerState<MyMomentsActionSheet> {
  bool _isDeleting = false;

  Future<void> _onDelete() async {
    if (_isDeleting) return;
    setState(() => _isDeleting = true);

    final success = await ref
        .read(postInteractionProvider.notifier)
        .deletePost(widget.postId);

    if (!mounted) return;

    if (success) {
      context.pop();
      return;
    }

    setState(() => _isDeleting = false);
    final error = ref.read(postInteractionProvider).errorMessage;
    showErrorMessage(context, error ?? 'Failed to delete post');
  }

  @override
  Widget build(BuildContext context) {
    return InsetBottomSheetOverlay(
      widget: [
        actionItem(
          context,
          TranslationKeys.commonDelete.tr(ref),
          onTap: _isDeleting ? null : _onDelete,
          isLoading: _isDeleting,
        ),
        AppSpacing.sizedBoxMd,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: AppButton(
            text: TranslationKeys.commonCancel.tr(ref),
            isEnabled: !_isDeleting,
            color: Colors.grey.shade200,
            textColor: Colors.black,
            onPressed: _isDeleting ? null : () => context.pop(),
            fontWeight: FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget actionItem(
    BuildContext context,
    String label, {
    void Function()? onTap,
    bool isLoading = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        alignment: AlignmentGeometry.center,
        width: double.infinity,
        padding: EdgeInsetsGeometry.only(
          left: AppSpacing.md,
          right: AppSpacing.md,
          bottom: AppSpacing.lg,
          top: AppSpacing.lg,
        ),
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : AppText(
                label,
                style: TextStyles.body(context).copyWith(
                  color: Colors.red,
                  fontSize: AspectSize.scale(context, 16),
                ),
              ),
      ),
    );
  }
}

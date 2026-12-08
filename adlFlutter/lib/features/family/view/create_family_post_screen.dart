import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/media_picker.dart';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/features/family/providers/family_create_post_provider.dart';
import 'package:grandMastii/features/family/providers/family_posts_provider.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/shared/widgets/app_bar_back_button.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';

class CreateFamilyPostScreen extends ConsumerStatefulWidget {
  const CreateFamilyPostScreen({super.key, required this.familyId});

  final int familyId;

  @override
  ConsumerState<CreateFamilyPostScreen> createState() =>
      _CreateFamilyPostScreenState();
}

class _CreateFamilyPostScreenState
    extends ConsumerState<CreateFamilyPostScreen> {
  final _captionController = TextEditingController();
  final MediaPickerService _mediaPicker = MediaPickerService();

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  bool _canPost(FamilyCreatePostState state) {
    return _captionController.text.trim().isNotEmpty || state.hasMedia;
  }

  Future<void> _handlePickImages() async {
    final picked = await _mediaPicker.pickImages(
      context: context,
      ref: ref,
      remainingSlots: 9,
    );
    if (!mounted || picked.isEmpty) return;

    ref
        .read(familyCreatePostControllerProvider.notifier)
        .addAttachments(picked);
  }

  Future<void> _handleTakePhoto() async {
    final captured = await _mediaPicker.pickImageFromCamera(
      context: context,
      ref: ref,
    );
    if (!mounted || captured == null) return;

    ref.read(familyCreatePostControllerProvider.notifier).addAttachments([
      captured,
    ]);
  }

  Future<void> _handlePost() async {
    final controller = ref.read(familyCreatePostControllerProvider.notifier);
    final state = ref.read(familyCreatePostControllerProvider);

    if (!_canPost(state)) {
      showErrorMessage(context, 'Post cannot be empty');
      return;
    }

    final response = await controller.createFamilyPost(
      familyId: widget.familyId,
      content: _captionController.text,
    );

    if (!mounted) return;

    if (response.isSuccess) {
      showSuccessMessage(context, 'Post created');
      controller.clear();
      // Refresh family trends list in real time
      ref.invalidate(familyPostsProvider(widget.familyId));
      context.pop();
    } else {
      final error =
          controller.state.errorMessage ??
          response.error?.message ??
          'Failed to create post';
      showErrorMessage(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final createState = ref.watch(familyCreatePostControllerProvider);
    final userAsync = ref.watch(localUserProvider);
    ScreenSize.init(context);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: const AppBarBackButton(),
          centerTitle: true,
          title: Text('Post trends', style: TextStyles.heading4(context)),
          actions: [
            AppButton(
              isEnabled: !createState.isLoading && _canPost(createState),
              width: ScreenSize.width / 5,
              height: 32,
              text: 'Post',
              onPressed: (createState.isLoading || !_canPost(createState))
                  ? null
                  : _handlePost,
              isLoading: createState.isLoading,
            ),
            AppSpacing.sizedBoxMd,
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                userAsync.maybeWhen(
                  data: (user) => user != null
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: AspectSize.scale(context, 20),
                              backgroundColor: Colors.grey.withValues(
                                alpha: 0.2,
                              ),
                              backgroundImage:
                                  user.avatarUrl != null &&
                                      user.avatarUrl!.isNotEmpty
                                  ? NetworkImage(user.avatarUrl!)
                                  : null,
                              child:
                                  (user.avatarUrl == null ||
                                      user.avatarUrl!.isEmpty)
                                  ? const Icon(Icons.person)
                                  : null,
                            ),
                            AppSpacing.sizedBoxMd,
                            Expanded(
                              child: TextField(
                                controller: _captionController,
                                maxLines: 4,
                                minLines: 3,
                                decoration: InputDecoration(
                                  hintText:
                                      'Show yourself and share life through pictures to get more likes and followers!',
                                  border: InputBorder.none,
                                ),
                              ),
                            ),
                          ],
                        )
                      : const SizedBox.shrink(),
                  orElse: () => const SizedBox.shrink(),
                ),
                AppSpacing.sizedBoxLg,
                _AttachmentGrid(
                  attachments: createState.attachments,
                  onAdd: _handlePickImages,
                  onRemove: (file) {
                    ref
                        .read(familyCreatePostControllerProvider.notifier)
                        .removeAttachment(file);
                  },
                ),
                const Spacer(),
                Row(
                  children: [
                    TextButton.icon(
                      onPressed: _handlePickImages,
                      icon: const Icon(
                        CupertinoIcons.photo_on_rectangle,
                        color: Colors.orange,
                      ),
                      label: const Text('Add picture'),
                    ),
                    AppSpacing.sizedBoxSm,
                    TextButton.icon(
                      onPressed: _handleTakePhoto,
                      icon: const Icon(
                        CupertinoIcons.camera,
                        color: Colors.blue,
                      ),
                      label: const Text('Camera'),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(
                        CupertinoIcons.smiley,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AttachmentGrid extends StatelessWidget {
  const _AttachmentGrid({
    required this.attachments,
    required this.onAdd,
    required this.onRemove,
  });

  final List<XFile> attachments;
  final VoidCallback onAdd;
  final void Function(XFile file) onRemove;

  @override
  Widget build(BuildContext context) {
    final tiles = <Widget>[
      ...attachments.map(
        (file) => _AttachmentTile(file: file, onRemove: () => onRemove(file)),
      ),
      _AddTile(onTap: onAdd),
    ];

    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      children: tiles,
    );
  }
}

class _AttachmentTile extends StatelessWidget {
  const _AttachmentTile({required this.file, required this.onRemove});

  final XFile file;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final size = ScreenSize.width / 4;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.file(
            File(file.path),
            width: size,
            height: size,
            fit: BoxFit.cover,
          ),
        ),
        Positioned(
          top: -4,
          right: -4,
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, color: Colors.white, size: 16),
            ),
          ),
        ),
      ],
    );
  }
}

class _AddTile extends StatelessWidget {
  const _AddTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final size = ScreenSize.width / 4;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.blue.shade400,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.add, color: Colors.white, size: 32),
      ),
    );
  }
}

import 'dart:io';
import 'package:grandMastii/core/utils/app_sizing.dart';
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
import '../providers/avatar_upload_provider.dart';

class UploadPictureScreen extends ConsumerWidget {
  const UploadPictureScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(avatarUploadControllerProvider);
    final controller = ref.read(avatarUploadControllerProvider.notifier);

    ref.listen<AvatarUploadState>(avatarUploadControllerProvider, (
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
        title: 'Upload Picture',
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
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSpacing.sizedBoxLg,
              AppText(
                'Choose a photo for your avatar',
                style: TextStyles.heading3(context),
                textAlign: TextAlign.center,
              ),
              AppSpacing.sizedBoxMd,
              AppText(
                'Select a clear, high-quality photo that represents you well.',
                style: TextStyles.body(
                  context,
                ).copyWith(color: Colors.grey.shade600),
                textAlign: TextAlign.center,
              ),
              AppSpacing.sizedBoxXl,

              // Image preview area
              Expanded(
                child: Center(
                  child: state.hasImage
                      ? _ImagePreview(
                          imageFile: File(state.selectedImage!.path),
                          onRemove: controller.clearSelectedImage,
                        )
                      : _ImagePickerOptions(
                          onPickFromGallery: controller.pickImageFromGallery,
                          onPickFromCamera: controller.pickImageFromCamera,
                          isPicking: state.isPicking,
                        ),
                ),
              ),

              // Upload button
              if (state.hasImage) ...[
                AppSpacing.sizedBoxLg,
                AppButton(
                  text: state.isUploading
                      ? 'Uploading... ${(state.uploadProgress * 100).round()}%'
                      : 'Upload Avatar',
                  isEnabled: state.canUpload,
                  isLoading: state.isUploading,
                  onPressed: state.canUpload
                      ? () async {
                          final result = await controller.uploadAvatar();
                          if (result != null && context.mounted) {
                            showSuccessMessage(
                              context,
                              'Avatar uploaded successfully!',
                            );
                            context.pop(result); // Return the uploaded URL
                          }
                        }
                      : null,
                ),
              ],

              AppSpacing.sizedBoxMd,
            ],
          ),
        ),
      ),
    );
  }
}

class _ImagePreview extends StatelessWidget {
  const _ImagePreview({required this.imageFile, required this.onRemove});

  final File imageFile;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final avtarSize = ScreenSize.width / 2;
    return Container(
      width: avtarSize + 50,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: avtarSize,
            height: avtarSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              image: DecorationImage(
                image: FileImage(imageFile),
                fit: BoxFit.cover,
              ),
              border: Border.all(
                color: AppColor.primary.withValues(alpha: 0.3),
                width: 3,
              ),
            ),
          ),
          Positioned(
            top: 5,
            right: 20,
            child: InkWell(
              onTap: onRemove,
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, color: Colors.white, size: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ImagePickerOptions extends StatelessWidget {
  const _ImagePickerOptions({
    required this.onPickFromGallery,
    required this.onPickFromCamera,
    required this.isPicking,
  });

  final VoidCallback onPickFromGallery;
  final VoidCallback onPickFromCamera;
  final bool isPicking;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 200,
          height: 200,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColor.primary.withValues(alpha: 0.1),
            border: Border.all(
              color: AppColor.primary.withValues(alpha: 0.3),
              width: 2,
            ),
          ),
          child: Icon(
            Icons.camera_alt_outlined,
            size: 64,
            color: AppColor.primary.withValues(alpha: 0.5),
          ),
        ),
        AppSpacing.sizedBoxXl,
        AppText(
          'Choose how to add your photo',
          style: TextStyles.body1(
            context,
          ).copyWith(fontWeight: FontWeight.w600),
        ),
        AppSpacing.sizedBoxLg,
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _PickerOption(
              icon: Icons.photo_library_outlined,
              label: 'Gallery',
              onTap: onPickFromGallery,
              isLoading: isPicking,
            ),
            AppSpacing.sizedBoxXl,
            _PickerOption(
              icon: Icons.camera_alt_outlined,
              label: 'Camera',
              onTap: onPickFromCamera,
              isLoading: isPicking,
            ),
          ],
        ),
      ],
    );
  }
}

class _PickerOption extends StatelessWidget {
  const _PickerOption({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isLoading = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: BoxDecoration(
          color: isLoading
              ? Colors.grey.shade200
              : AppColor.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColor.primary.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 32,
              color: isLoading ? Colors.grey : AppColor.primary,
            ),
            AppSpacing.sizedBoxSm,
            AppText(
              label,
              style: TextStyles.caption(context).copyWith(
                color: isLoading ? Colors.grey : AppColor.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

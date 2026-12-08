import 'dart:io';

import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/cloudinary_service.dart';
import 'package:grandMastii/features/auth/models/user_data.dart';
import 'package:grandMastii/features/profile/providers/followers_following_provider.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/profile/providers/add_profile_backgrounds_provider.dart';
import 'package:grandMastii/features/profile/providers/profile_background_images_provider.dart';
import 'package:grandMastii/features/social_media/providers/visited_user_profile_provider.dart';
import 'package:grandMastii/shared/widgets/app_app_bar.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/bottom_sheet_layout.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/color_const.dart';

/// Personal information screen matching the design:
/// - Photo grid: Cover photo (large), Photos of life, Travel photo, 3 empty slots
/// - Camera/Gallery popup for each slot
/// - Basic information section with profile row
class PersonalInformationScreen extends ConsumerStatefulWidget {
  const PersonalInformationScreen({super.key, this.user});

  final UserData? user;

  @override
  ConsumerState<PersonalInformationScreen> createState() =>
      _PersonalInformationScreenState();
}

class _PersonalInformationScreenState
    extends ConsumerState<PersonalInformationScreen> {
  final Map<String, XFile?> _pickedFiles = {};
  bool _isUploading = false;
  String _uploadingSlot = '';

  static const _slotKeys = [
    'cover_photo',
    'photos_of_life',
    'travel_photo',
    'slot_1',
    'slot_2',
    'slot_3',
  ];

  UserData? get _user => widget.user ?? ref.watch(localUserProvider).value;

  String? _imageForSlot(int index) {
    final slots = ref.watch(profileBackgroundImagesProvider(_user?.id ?? 0));
    final url = index < slots.length ? slots[index] : null;
    if (url != null && url.isNotEmpty) return url;
    final key = _slotKeys[index];
    final file = _pickedFiles[key];
    return file?.path;
  }

  bool _hasImage(int index) {
    final img = _imageForSlot(index);
    return img != null && img.isNotEmpty;
  }

  void _showImageSourceDialog(int index, String slotLabel) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => InsetBottomSheetOverlay(
        widget: [
          AppText(
            'Select photo for ${slotLabel.isEmpty ? 'photo' : slotLabel}',
            style: TextStyles.heading4(ctx),
          ),
          AppSpacing.sizedBoxMd,
          ListTile(
            leading: Icon(Icons.photo_library, color: AppColor.primary),
            title: AppText('Gallery'),
            onTap: () {
              ctx.pop();
              _pickImage(ImageSource.gallery, index);
            },
          ),
          ListTile(
            leading: Icon(Icons.camera_alt, color: AppColor.primary),
            title: AppText('Camera'),
            onTap: () {
              ctx.pop();
              _pickImage(ImageSource.camera, index);
            },
          ),
          AppSpacing.sizedBoxMd,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: AppButton(
              text: 'Cancel',
              isEnabled: true,
              onPressed: () => ctx.pop(),
              color: Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage(ImageSource source, int index) async {
    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(
        source: source,
        maxWidth: 1200,
        imageQuality: 85,
      );
      if (image != null && mounted) {
        setState(() => _pickedFiles[_slotKeys[index]] = image);
        await _uploadAndSaveToProvider(index, image.path);
      }
    } catch (e) {
      if (mounted) {
        showErrorMessage(context, 'Failed to pick image: ${e.toString()}');
      }
    }
  }

  Future<void> _uploadAndSaveToProvider(int index, String path) async {
    if (_isUploading) return;
    setState(() {
      _isUploading = true;
      _uploadingSlot = _slotKeys[index];
    });

    try {
      final userId = _user?.id ?? 0;
      final now = DateTime.now();
      final folderPath =
          'profile_photos/$userId/${now.year}/${now.month.toString().padLeft(2, '0')}';
      final url = await CloudinaryService.uploadFileWithFolder(
        filePath: path,
        resourceType: 'image',
        folderPath: folderPath,
      );
      if (url != null && mounted) {
        await ref
            .read(profileBackgroundImagesProvider(userId).notifier)
            .setImageAt(index, url);
        final success = await ref
            .read(addProfileBackgroundsControllerProvider.notifier)
            .addProfileBackgrounds(userId: userId, images: [url]);
        setState(() => _pickedFiles.remove(_slotKeys[index]));
        if (mounted) {
          if (success) {
            showSuccessMessage(context, 'Photo uploaded');
          } else {
            showErrorMessage(
              context,
              ref.read(addProfileBackgroundsControllerProvider).errorMessage ??
                  'Failed to save to profile',
            );
          }
        }
      } else {
        if (mounted) {
          showErrorMessage(context, 'Failed to upload photo');
          setState(() => _pickedFiles.remove(_slotKeys[index]));
        }
      }
    } catch (e) {
      if (mounted) {
        showErrorMessage(context, 'Upload failed: ${e.toString()}');
        setState(() => _pickedFiles.remove(_slotKeys[index]));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
          _uploadingSlot = '';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppAppBar(
        title: 'Personal information',
        backgroundColor: AppColor.white,
        textColor: Colors.black,
        onTap: () => context.pop(),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          final userId = _user?.id;
          if (userId == null) return;
          try {
            await ref
                .read(profileRepositoryProvider)
                .fetchAndSaveProfile(userId, userId, forceRefresh: true);
          } catch (_) {}
          if (mounted) {
            ref.invalidate(localUserProvider);
            ref.invalidate(visitedUserProfileResponseProvider(userId));
            await ref.read(localUserProvider.future);
          }
        },
        color: AppColor.primary,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPhotoGrid(user),
              AppSpacing.sizedBoxXl,
              _buildBasicInfoSection(user),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoGrid(UserData? user) {
    final slotSize = (ScreenSize.width - AppSpacing.md * 2 - 8) / 3;
    final smallSlotHeight = slotSize * 1.2;

    return Container(
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColor.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: _photoSlot(
                  index: 0,
                  label: 'cover photo',
                  height: smallSlotHeight * 2 + 4,
                  width: null,
                ),
              ),
              SizedBox(width: 4),
              Expanded(
                child: Column(
                  children: [
                    _photoSlot(
                      index: 1,
                      label: 'Photos of life',
                      height: smallSlotHeight,
                      width: slotSize,
                    ),
                    SizedBox(height: 4),
                    _photoSlot(
                      index: 2,
                      label: 'Travel photo',
                      height: smallSlotHeight,
                      width: slotSize,
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: _photoSlot(
                  index: 3,
                  label: '',
                  height: slotSize,
                  width: slotSize,
                ),
              ),
              SizedBox(width: 4),
              Expanded(
                child: _photoSlot(
                  index: 4,
                  label: '',
                  height: slotSize,
                  width: slotSize,
                ),
              ),
              SizedBox(width: 4),
              Expanded(
                child: _photoSlot(
                  index: 5,
                  label: '',
                  height: slotSize,
                  width: slotSize,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _photoSlot({
    required int index,
    required String label,
    required double height,
    required double? width,
  }) {
    final hasImage = _hasImage(index);
    final isLoading = _uploadingSlot == _slotKeys[index] || _isUploading;
    final img = _imageForSlot(index);
    final isNetwork =
        img != null &&
        (img.startsWith('http://') || img.startsWith('https://'));

    return GestureDetector(
      onTap: isLoading ? null : () => _showImageSourceDialog(index, label),
      child: Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12),
          image: hasImage && !isLoading && img != null
              ? DecorationImage(
                  image: isNetwork
                      ? CachedNetworkImageProvider(img)
                      : FileImage(File(img)) as ImageProvider,
                  fit: BoxFit.cover,
                )
              : null,
        ),
        child: Stack(
          children: [
            if (!hasImage || isLoading)
              Center(
                child: isLoading
                    ? SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(Icons.add, size: 32, color: Colors.grey.shade500),
              ),
            if (label.isNotEmpty)
              Positioned(
                bottom: 6,
                left: 6,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFD93D),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: AppText(
                    label,
                    style: TextStyles.caption(context).copyWith(
                      color: Colors.black,
                      fontWeight: FontWeight.w600,
                      fontSize: 10,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBasicInfoSection(UserData? user) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          'Basic information',
          style: TextStyles.caption(
            context,
          ).copyWith(color: Colors.grey.shade600, fontWeight: FontWeight.w500),
        ),
        AppSpacing.sizedBoxSm,
        Material(
          color: AppColor.white,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: () => context.push(RoutePath.accountScreen),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      image:
                          (user?.avatarUrl != null &&
                              user!.avatarUrl!.isNotEmpty)
                          ? DecorationImage(
                              image: CachedNetworkImageProvider(
                                user.avatarUrl!,
                              ),
                              fit: BoxFit.cover,
                            )
                          : null,
                      color:
                          (user?.avatarUrl == null || user!.avatarUrl!.isEmpty)
                          ? Colors.grey.shade300
                          : null,
                    ),
                    child: (user?.avatarUrl == null || user!.avatarUrl!.isEmpty)
                        ? Icon(
                            Icons.person,
                            size: 32,
                            color: Colors.grey.shade500,
                          )
                        : null,
                  ),
                  AppSpacing.sizedBoxMd,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          user?.name ?? user?.username ?? 'Add profile',
                          style: TextStyles.body1(context).copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        AppSpacing.sizedBoxXs,
                        AppText('😁 🤣', style: TextStyles.caption(context)),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: Colors.grey.shade400),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

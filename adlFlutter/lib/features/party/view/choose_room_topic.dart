import 'dart:io';

import 'package:grandMastii/core/localization/localization.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/core/utils/cloudinary_service.dart';
import 'package:grandMastii/core/theme/back_ground_theme.dart';
import 'package:grandMastii/features/party/models/create_room_request.dart';
import 'package:grandMastii/features/party/providers/party_provider.dart';
import 'package:grandMastii/features/settings/models/room_theme.dart';
import 'package:grandMastii/features/settings/models/room_type.dart';
import 'package:grandMastii/features/settings/providers/config_provider.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/profile/providers/followers_following_provider.dart';
import 'package:grandMastii/shared/widgets/app_app_bar.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/bottom_sheet_layout.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/routes/route_name.dart';

class CreatePartyRoom extends ConsumerStatefulWidget {
  const CreatePartyRoom({super.key});

  // final RoomType roomType;

  @override
  ConsumerState<CreatePartyRoom> createState() => _CreatePartyRoomState();
}

class _CreatePartyRoomState extends ConsumerState<CreatePartyRoom> {
  static const int _kFallbackUserId = 1;
  RoomType? roomType;
  late TextEditingController _nameController;
  late VoidCallback _nameListener;
  late String _selectedTopic;
  int? _selectedThemeId;
  bool _isCreatingRoom = false;
  XFile? _selectedRoomImage;

  @override
  void initState() {
    super.initState();
    _selectedTopic = 'chat';
    final asyncUser = ref.read(localUserProvider);
    final userName = asyncUser.when(
      data: (user) => user?.name ?? 'User',
      loading: () => 'User',
      error: (_, __) => 'User',
    );
    _nameController = TextEditingController(text: '$userName room');
    _nameListener = () {
      if (!mounted) return;
      setState(() {});
    };
    _nameController.addListener(_nameListener);
  }

  @override
  void dispose() {
    _nameController.removeListener(_nameListener);
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final roomThemes = ref.watch(roomThemesProvider);
    final fallbackThemeId = roomThemes.isNotEmpty ? roomThemes.first.id : null;
    final resolvedThemeId = _selectedThemeId ?? fallbackThemeId;
    final hasRoomName = _nameController.text.trim().isNotEmpty;
    final hasProfileImage = _selectedRoomImage != null;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppAppBar(
        title: 'Create Room',
        backgroundColor: Colors.transparent,
        textColor: AppColor.white,
      ),
      body: SizedBox(
        height: ScreenSize.height,
        width: ScreenSize.width,
        child: AppImageBackground(
          child: SingleChildScrollView(
            padding: EdgeInsetsGeometry.only(
              left: AppSpacing.md,
              right: AppSpacing.md,
              bottom: MediaQuery.of(context).viewInsets.bottom,
              // top: AppSpacing.xl + kToolbarHeight,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AppGradientText(
                      'Room Profile Image',
                      gradientType: AppGradientType.whiteGray,
                      fontSize: 18,
                      // style: TextStyles.body(
                      //   context,
                      // ).copyWith(color: Colors.black, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                AppSpacing.sizedBoxSm,
                _RoomImagePicker(
                  selectedImage: _selectedRoomImage,
                  onImageSelected: (image) {
                    setState(() => _selectedRoomImage = image);
                  },
                  onImageRemoved: () {
                    setState(() => _selectedRoomImage = null);
                  },
                ),
                AppSpacing.sizedBoxLg,
                Row(
                  children: [
                    AppGradientText(
                      TranslationKeys.partyChooseChatTopic.tr(ref),
                      gradientType: AppGradientType.gold,
                      fontSize: 18,
                    ),
                  ],
                ),
                AppSpacing.sizedBoxMd,
                Row(
                  children: [
                    _topicChip(
                      icon: Icons.chat,
                      label: TranslationKeys.partyChat.tr(ref),
                      topicId: 'chat',
                    ),
                    AppSpacing.sizedBoxSm,
                    _topicChip(
                      icon: Icons.people,
                      label: TranslationKeys.partyFriend.tr(ref),
                      topicId: 'friend',
                    ),
                    AppSpacing.sizedBoxSm,
                    _topicChip(
                      icon: Icons.music_note,
                      label: TranslationKeys.partyMusic.tr(ref),
                      topicId: 'music',
                    ),
                  ],
                ),
                AppSpacing.sizedBoxLg,
                Row(
                  children: [
                    AppGradientText(
                      TranslationKeys.partyChooseRoomSkin.tr(ref),
                      gradientType: AppGradientType.gold,
                      fontSize: 18,
                    ),
                  ],
                ),
                AppSpacing.sizedBoxSm,
                _RoomThemePicker(
                  themes: roomThemes,
                  selectedThemeId: resolvedThemeId,
                  onSelect: (id) {
                    setState(() => _selectedThemeId = id);
                  },
                ),
                AppSpacing.sizedBoxLg,
                NicknameInput(
                  controller: _nameController,
                  onChanged: (_) {},
                  maxLength: 30,
                ),
                AppSpacing.sizedBoxMd,
                AppButton(
                  text: TranslationKeys.partyCreateMyRoom.tr(ref),
                  isEnabled:
                      resolvedThemeId != null && hasRoomName && hasProfileImage,
                  isLoading: _isCreatingRoom,
                  onPressed:
                      (resolvedThemeId == null ||
                          !hasRoomName ||
                          !hasProfileImage ||
                          _isCreatingRoom)
                      ? null
                      : () => _createRoom(resolvedThemeId),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _topicChip({
    required IconData icon,
    required String label,
    required String topicId,
  }) {
    final isSelected = _selectedTopic == topicId;
    return GestureDetector(
      onTap: () => setState(() => _selectedTopic = topicId),
      child: Container(
        decoration: BoxDecoration(
          color: isSelected ? AppColor.primary : AppColor.white,
          borderRadius: BorderRadius.circular(30),
        ),
        padding: EdgeInsetsGeometry.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : Colors.black,
              size: AspectSize.scale(context, 18),
            ),
            AppSpacing.sizedBoxXs,
            AppText(
              label,
              style: TextStyles.viewAllBtn(
                context,
              ).copyWith(color: isSelected ? Colors.white : Colors.black),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _createRoom(int themeId) async {
    final title = _nameController.text.trim();
    if (title.isEmpty) {
      showErrorMessage(context, TranslationKeys.partyEnterRoomName.tr(ref));
      return;
    }

    setState(() => _isCreatingRoom = true);

    // Upload room image if selected
    String? roomImageUrl;
    if (_selectedRoomImage != null) {
      try {
        final userId = _resolveUserId();
        final folderPath = 'rooms/$userId/profile';
        roomImageUrl = await CloudinaryService.uploadFileWithFolder(
          filePath: _selectedRoomImage!.path,
          resourceType: 'image',
          folderPath: folderPath,
        );

        if (roomImageUrl == null) {
          if (!mounted) return;
          setState(() => _isCreatingRoom = false);
          showErrorMessage(
            context,
            'Failed to upload room image. Please try again.',
          );
          return;
        }
      } catch (e) {
        if (!mounted) return;
        setState(() => _isCreatingRoom = false);
        showErrorMessage(context, 'Error uploading image: ${e.toString()}');
        return;
      }
    }

    final repository = ref.read(partyRepositoryProvider);
    final request = CreateRoomRequest(
      userId: _resolveUserId(),
      title: title,
      themeId: themeId,
      topicId: _selectedTopic,
      roomTypeId: 1,
      roomImg: roomImageUrl,
    );

    final response = await repository.createRoom(request);
    if (!mounted) return;
    setState(() => _isCreatingRoom = false);

    if (response.isSuccess) {
      final message = _resolveSuccessMessage(response.data);
      showSuccessMessage(context, message);

      // Refresh user profile to update myRoom field
      try {
        final profileRepository = ref.read(profileRepositoryProvider);
        final userId = _resolveUserId();
        await profileRepository.fetchAndSaveProfile(userId, userId);
        print('[choose_room_topic] Profile refreshed after room creation');
      } catch (e) {
        print(
          '[choose_room_topic] Failed to refresh profile after room creation: $e',
        );
      }

      // Refresh user data provider
      ref.invalidate(localUserProvider);

      if (Navigator.of(context).canPop()) {
        context.pop();
      }

      // Extract room data from response (reuse from above)
      final roomData = response.data?['room'] as Map<String, dynamic>?;
      final roomId = roomData?['id'] as int?;
      final roomCode = roomData?['room_code'] as String?;

      context.push(
        RoutePath.voicePartyScreen,
        extra: {
          if (roomId != null) 'roomId': roomId,
          if (roomCode != null) 'roomCode': roomCode,
        },
      );
    } else {
      showErrorMessage(
        context,
        response.error?.message ?? 'Unable to create room. Please try again.',
      );
    }
  }

  int _resolveUserId() {
    final asyncUser = ref.read(localUserProvider);
    return asyncUser.when(
      data: (user) => user?.id ?? _kFallbackUserId,
      loading: () => _kFallbackUserId,
      error: (_, __) => _kFallbackUserId,
    );
  }

  String _resolveSuccessMessage(Map<String, dynamic>? payload) {
    if (payload == null) return 'Room created successfully';
    final message = payload['message'];
    if (message is String && message.trim().isNotEmpty) {
      return message;
    }
    return 'Room created successfully';
  }
}

class _RoomThemePicker extends StatelessWidget {
  const _RoomThemePicker({
    required this.themes,
    required this.selectedThemeId,
    required this.onSelect,
  });

  final List<RoomTheme> themes;
  final int? selectedThemeId;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    if (themes.isEmpty) {
      return Container(
        width: double.infinity,
        padding: EdgeInsetsGeometry.all(AppSpacing.md),
        decoration: BoxDecoration(
          // color: Colors.grey.withValues(alpha:.2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const AppText('No themes found'),
      );
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: EdgeInsetsGeometry.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      child: Wrap(
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.md,
        children: themes.map((theme) {
          final isSelected = theme.id == selectedThemeId;
          return GestureDetector(
            onTap: () => onSelect(theme.id),
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadiusGeometry.circular(10),
                  child: CachedNetworkImage(
                    fit: BoxFit.cover,
                    width: ScreenSize.width / 3.8,
                    height: ScreenSize.width / 2.5,
                    imageUrl: theme.image,
                  ),
                ),
                Container(
                  width: ScreenSize.width / 3.8,
                  height: ScreenSize.width / 2.5,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected ? AppColor.primary : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  alignment: AlignmentGeometry.bottomRight,
                  child: Padding(
                    padding: EdgeInsetsGeometry.only(
                      bottom: AppSpacing.sm,
                      right: AppSpacing.sm,
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColor.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isSelected ? Icons.check_circle : Icons.circle_outlined,
                        color: isSelected ? AppColor.primary : Colors.grey,
                        size: AspectSize.scale(context, 18),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _RoomImagePicker extends ConsumerStatefulWidget {
  const _RoomImagePicker({
    required this.selectedImage,
    required this.onImageSelected,
    required this.onImageRemoved,
  });

  final XFile? selectedImage;
  final ValueChanged<XFile> onImageSelected;
  final VoidCallback onImageRemoved;

  @override
  ConsumerState<_RoomImagePicker> createState() => _RoomImagePickerState();
}

class _RoomImagePickerState extends ConsumerState<_RoomImagePicker> {
  final ImagePicker _imagePicker = ImagePicker();

  Future<void> _showImageSourceDialog() async {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => InsetBottomSheetOverlay(
        widget: [
          AppText('Select Image Source', style: TextStyles.heading4(context)),
          AppSpacing.sizedBoxMd,
          ListTile(
            leading: Icon(Icons.photo_library, color: AppColor.primary),
            title: AppText('Gallery'),
            onTap: () {
              context.pop();
              _pickImage(ImageSource.gallery);
            },
          ),
          ListTile(
            leading: Icon(Icons.camera_alt, color: AppColor.primary),
            title: AppText('Camera'),
            onTap: () {
              context.pop();
              _pickImage(ImageSource.camera);
            },
          ),
          AppSpacing.sizedBoxMd,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: AppButton(
              text: 'Cancel',
              isEnabled: true,
              onPressed: () => context.pop(),
              color: Colors.grey.shade200,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1200,
        imageQuality: 85,
      );
      if (image != null) {
        widget.onImageSelected(image);
      }
    } catch (e) {
      if (mounted) {
        showErrorMessage(context, 'Failed to pick image: ${e.toString()}');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.selectedImage != null) {
      return GestureDetector(
        onTap: _showImageSourceDialog,
        child: Stack(
          children: [
            Container(
              width: double.infinity,
              height: ScreenSize.width / 3,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(widget.selectedImage!.path),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Positioned(
              top: AppSpacing.sm,
              right: AppSpacing.sm,
              child: GestureDetector(
                onTap: widget.onImageRemoved,
                child: Container(
                  padding: EdgeInsets.all(AppSpacing.xs),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.close, color: Colors.white, size: 20),
                ),
              ),
            ),
            Positioned(
              bottom: AppSpacing.sm,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: AppText(
                    'Tap to change',
                    style: TextStyles.caption(
                      context,
                    ).copyWith(color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return GestureDetector(
      onTap: _showImageSourceDialog,
      child: Container(
        width: double.infinity,
        height: ScreenSize.width / 4,
        decoration: BoxDecoration(
          // shape: BoxShape.circle,
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_photo_alternate_outlined,
              size: AspectSize.scale(context, 40),
              color: AppColor.primary,
            ),
            AppSpacing.sizedBoxSm,
            AppText(
              'Add Room Profile Image',
              style: TextStyles.body1(
                context,
              ).copyWith(color: AppColor.primary),
            ),
          ],
        ),
      ),
    );
  }
}

class NicknameInput extends ConsumerWidget {
  const NicknameInput({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.maxLength,
    this.shouldShowInnerCount = true,
    this.onRandomTap,
    this.suffixLabel,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final int maxLength;
  final bool shouldShowInnerCount;
  final VoidCallback? onRandomTap;
  final String? suffixLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final borderStyle = OutlineInputBorder(
      borderRadius: BorderRadius.circular(50),
      borderSide: BorderSide.none,
    );
    final theme = Theme.of(context);
    return TextField(
      controller: controller,
      onChanged: (value) {
        if (value.characters.length > maxLength) {
          controller.text = value.characters.take(maxLength).toString();
          controller.selection = TextSelection.collapsed(offset: maxLength);
          onChanged(controller.text);
        } else {
          onChanged(value);
        }
      },
      decoration: InputDecoration(
        fillColor: Colors.white,
        suffixIcon: shouldShowInnerCount
            ? GestureDetector(
                onTap: onRandomTap,
                child: AppText(
                  padding: EdgeInsets.only(
                    top: AppSpacing.md,
                    right: AppSpacing.md,
                  ),
                  suffixLabel ?? TranslationKeys.partyRandom.tr(ref),
                  style: TextStyles.caption(
                    context,
                  ).copyWith(color: AppColor.primary),
                ),
              )
            : null,

        hintText: TranslationKeys.partyEnterRoomName.tr(ref),
        border: borderStyle,
        enabledBorder: borderStyle,
        focusedBorder: borderStyle,
        hintStyle: TextStyles.body(
          context,
        ).copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.4)),
      ),
    );
  }
}

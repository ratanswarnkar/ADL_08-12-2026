import 'dart:io';
import 'dart:ui';

import 'package:grandMastii/core/localization/extensions/translation_extension.dart';
import 'package:grandMastii/core/localization/models/translation_keys.dart';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/core/utils/cloudinary_service.dart';
import 'package:grandMastii/features/party/providers/party_provider.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/voice_party/models/room.dart';
import 'package:grandMastii/features/voice_party/providers/room_socket_provider.dart';
import 'package:grandMastii/features/voice_party/widgets/blocked_users_screen.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/theme/back_ground_theme.dart';

/// Room Setting Screen matching screenshot design
class RoomSettingScreen extends ConsumerStatefulWidget {
  const RoomSettingScreen({super.key});

  @override
  ConsumerState<RoomSettingScreen> createState() => _RoomSettingScreenState();
}

class _RoomSettingScreenState extends ConsumerState<RoomSettingScreen> {
  bool _roomGiftEffectEnabled = true;
  bool _isUpdating = false;
  final ImagePicker _imagePicker = ImagePicker();
  final TextEditingController _roomNameController = TextEditingController();
  final TextEditingController _roomBioController = TextEditingController();

  // Pending changes (not yet submitted)
  XFile? _pendingImage;
  String? _pendingTopicId;
  bool _hasChanges = false;
  bool _controllerInitialized = false;
  String? _initialRoomName;
  String? _initialRoomBio;

  @override
  void initState() {
    super.initState();
    _roomNameController.addListener(_onRoomFieldsChanged);
    _roomBioController.addListener(_onRoomFieldsChanged);
  }

  @override
  void dispose() {
    _roomNameController.dispose();
    _roomBioController.dispose();
    super.dispose();
  }

  void _onRoomFieldsChanged() {
    final room = ref.read(roomSocketProvider).roomState.room;
    if (room != null) {
      final currentName = room.title.isNotEmpty ? room.title : room.roomCode;
      final currentBio = room.roomBio ?? '';
      final hasNameChange = _roomNameController.text.trim() != currentName;
      final hasBioChange = _roomBioController.text.trim() != currentBio;
      final hasImageChange = _pendingImage != null;
      final hasTopicChange = _pendingTopicId != null;

      setState(() {
        _hasChanges = hasNameChange || hasBioChange || hasImageChange || hasTopicChange;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final roomSocketState = ref.watch(roomSocketProvider);
    final roomState = roomSocketState.roomState;
    final room = roomState.room;

    if (room == null) {
      return ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(0)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: AppImageBackground(
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.7,
              ),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.4),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(0)),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.1),
                  width: 1,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Drag handle
                  Container(
                    padding: const EdgeInsets.only(top: 12, bottom: 8),
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  // Header
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        AppText(
                          'Room setting',
                          style: TextStyles.heading4(context).copyWith(
                            color: AppColor.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.close,
                              color: AppColor.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Flexible(
                    child: Center(
                      child: AppText(
                        'Room not found',
                        style: TextStyles.body(context).copyWith(color: AppColor.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // Initialize controllers only once when room is first loaded
    final currentRoomName = room.title.isNotEmpty ? room.title : room.roomCode;
    final currentRoomBio = room.roomBio ?? '';
    if (!_controllerInitialized ||
        _initialRoomName != currentRoomName ||
        _initialRoomBio != currentRoomBio) {
      _roomNameController.text = currentRoomName;
      _roomBioController.text = currentRoomBio;
      _initialRoomName = currentRoomName;
      _initialRoomBio = currentRoomBio;
      _controllerInitialized = true;
    }

    // Get current topic label
    final currentTopicId = _pendingTopicId ?? room.roomTopicId;
    final currentTopic = _getTopicLabel(currentTopicId);
    final currentAvatar = room.roomAvatarImg;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(0)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: AppImageBackground(
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.8,
            ),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.4),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(0)),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.1),
                width: 1,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Drag handle
                Container(
                  padding: const EdgeInsets.only(top: 12, bottom: 8),
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                // Header
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      AppText(
                        'Room setting',
                        style: TextStyles.heading4(context).copyWith(
                          color: AppColor.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.close,
                            color: AppColor.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.only(
                      left: AppSpacing.md,
                      right: AppSpacing.md,
                      bottom: AppSpacing.bottomPad(context),
                    ),
                    child: Column(
                      children: [
                        AppSpacing.sizedBoxMd,
                        // Room DP - first
                        _buildAvatarTile(context, room, currentAvatar),
                        AppSpacing.sizedBoxMd,
                        // Room Name - second
                        _buildRoomNameEditor(context),
                        AppSpacing.sizedBoxMd,
                        // Room Bio - third
                        _buildRoomBioEditor(context),
                        AppSpacing.sizedBoxMd,

                        AppSpacing.sizedBoxMd,
                        // Blacklist
                        _buildSettingRow(
                          context,
                          label: 'Blacklist',
                          onTap: () => _showBlacklistScreen(context),
                        ),
                        AppSpacing.sizedBoxMd,
                        // Room gift effect (with toggle)
                        _buildToggleRow(
                          context,
                          label: 'Room gift effect',
                          value: _roomGiftEffectEnabled,
                          onChanged: (value) {
                            setState(() {
                              _roomGiftEffectEnabled = value;
                            });
                            // TODO: Update backend
                          },
                        ),
                        AppSpacing.sizedBoxLg,
                        // Submit button
                        if (_hasChanges)
                          AppButton(
                            text: 'Update Room',
                            isEnabled: !_isUpdating,
                            isLoading: _isUpdating,
                            onPressed: () => _submitUpdates(room),
                          ),
                        AppSpacing.sizedBoxLg,
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _getTopicLabel(String topicId) {
    switch (topicId.toLowerCase()) {
      case 'chat':
        return TranslationKeys.partyChat.tr(ref);
      case 'friend':
        return TranslationKeys.partyFriend.tr(ref);
      case 'music':
        return TranslationKeys.partyMusic.tr(ref);
      default:
        return topicId;
    }
  }

  Widget _buildRoomNameEditor(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            'Room Name',
            style: TextStyles.body(context).copyWith(
              color: AppColor.white,
              fontWeight: FontWeight.w500,
            ),
          ),
          AppSpacing.sizedBoxSm,
          TextField(
            controller: _roomNameController,
            style: TextStyles.body(context).copyWith(color: AppColor.white),
            maxLength: 30,
            decoration: InputDecoration(
              hintText: 'Enter room name',
              hintStyle: TextStyles.body(context).copyWith(
                color: AppColor.white.withValues(alpha: 0.5),
              ),
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.05),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: Colors.white.withValues(alpha: 0.2),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: Colors.white.withValues(alpha: 0.2),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColor.primary, width: 2),
              ),
              counterStyle: TextStyles.caption(context).copyWith(
                color: AppColor.white.withValues(alpha: 0.5),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoomBioEditor(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            'Room Bio',
            style: TextStyles.body(context).copyWith(
              color: AppColor.white,
              fontWeight: FontWeight.w500,
            ),
          ),
          AppSpacing.sizedBoxSm,
          TextField(
            controller: _roomBioController,
            style: TextStyles.body(context).copyWith(color: AppColor.white),
            maxLength: 150,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Enter room bio',
              hintStyle: TextStyles.body(context).copyWith(
                color: AppColor.white.withValues(alpha: 0.5),
              ),
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.05),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: Colors.white.withValues(alpha: 0.2),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: Colors.white.withValues(alpha: 0.2),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColor.primary, width: 2),
              ),
              counterStyle: TextStyles.caption(context).copyWith(
                color: AppColor.white.withValues(alpha: 0.5),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarTile(
    BuildContext context,
    Room room,
    String? currentAvatar,
  ) {
    final hasImage = _pendingImage != null || currentAvatar != null;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _pickImageFromGallery(context, room),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.1),
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.image,
                        color: Colors.orange,
                        size: 24,
                      ),
                      AppSpacing.sizedBoxMd,
                      AppText(
                        'Room DP',
                        style: TextStyles.body(context).copyWith(
                          color: AppColor.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: AppColor.white.withValues(alpha: 0.5),
                    size: 24,
                  ),
                ],
              ),
              if (hasImage) ...[
                AppSpacing.sizedBoxMd,
                Container(
                  width: double.infinity,
                  height: ScreenSize.width / 2.5,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.2),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: _pendingImage != null
                        ? Image.file(
                            File(_pendingImage!.path),
                            fit: BoxFit.cover,
                          )
                        : currentAvatar != null
                            ? CachedImage(
                                imageUrl: currentAvatar,
                                fit: BoxFit.cover,
                              )
                            : null,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingRow(
    BuildContext context, {
    required String label,
    String? value,
    IconData? icon,
    Color? iconColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.1),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  if (icon != null) ...[
                    Icon(
                      icon,
                      color: iconColor ?? AppColor.white,
                      size: 24,
                    ),
                    AppSpacing.sizedBoxMd,
                  ],
                  AppText(
                    label,
                    style: TextStyles.body(context).copyWith(
                      color: AppColor.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  if (value != null) ...[
                    AppText(
                      value,
                      style: TextStyles.body(context).copyWith(
                        color: AppColor.white.withValues(alpha: 0.7),
                      ),
                    ),
                    AppSpacing.sizedBoxMd,
                  ],
                  Icon(
                    Icons.chevron_right,
                    color: AppColor.white.withValues(alpha: 0.5),
                    size: 24,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildToggleRow(
    BuildContext context, {
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          AppText(
            label,
            style: TextStyles.body(context).copyWith(
              color: AppColor.white,
              fontWeight: FontWeight.w500,
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppColor.primary,
            activeTrackColor: AppColor.primary.withValues(alpha: 0.5),
            inactiveThumbColor: Colors.grey.shade400,
            inactiveTrackColor: Colors.grey.withValues(alpha: 0.3),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImageFromGallery(BuildContext context, Room room) async {
    try {
      final image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        imageQuality: 85,
      );
      if (image != null && mounted) {
        setState(() {
          _pendingImage = image;
          _hasChanges = true;
        });
      }
    } catch (e) {
      if (mounted) {
        showErrorMessage(context, 'Failed to pick image: ${e.toString()}');
      }
    }
  }

  void _showTopicSelector(BuildContext context, Room room) {
    final topics = [
      {'id': 'chat', 'label': TranslationKeys.partyChat.tr(ref), 'icon': Icons.chat},
      {
        'id': 'friend',
        'label': TranslationKeys.partyFriend.tr(ref),
        'icon': Icons.people
      },
      {
        'id': 'music',
        'label': TranslationKeys.partyMusic.tr(ref),
        'icon': Icons.music_note
      },
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => AppImageBackground(
        child: Container(
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.4),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
          ),
        padding: EdgeInsets.only(
          left: AppSpacing.md,
          right: AppSpacing.md,
          top: AppSpacing.md,
          bottom: AppSpacing.bottomPad(context),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: ScreenSize.width / 8,
              height: 5,
              margin: const EdgeInsets.only(bottom: AppSpacing.md),
              decoration: BoxDecoration(
                color: Colors.grey.shade600,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            AppText(
              'Select Topic',
              style: TextStyles.heading4(context).copyWith(
                color: AppColor.white,
              ),
            ),
            AppSpacing.sizedBoxMd,
            ...topics.map((topic) {
              final isSelected = room.roomTopicId == topic['id'];
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _updateTopic(context, topic['id'] as String, room),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColor.primary.withValues(alpha: 0.2)
                            : Colors.white.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? AppColor.primary
                              : Colors.white.withValues(alpha: 0.1),
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            topic['icon'] as IconData,
                            color: isSelected ? AppColor.primary : AppColor.white,
                            size: 24,
                          ),
                          AppSpacing.sizedBoxMd,
                          Expanded(
                            child: AppText(
                              topic['label'] as String,
                              style: TextStyles.body(context).copyWith(
                                color: AppColor.white,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                          ),
                          if (isSelected)
                            Icon(
                              Icons.check_circle,
                              color: AppColor.primary,
                              size: 24,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
            AppSpacing.sizedBoxMd,
            AppButton(
              text: 'Cancel',
              isEnabled: true,
              onPressed: () => Navigator.pop(context),
              color: Colors.grey.shade700,
            ),
          ],
        ),
      ),
    ),
    );
  }

  void _updateTopic(BuildContext context, String topicId, Room room) {
    setState(() {
      _pendingTopicId = topicId;
      _hasChanges = true;
    });
    Navigator.pop(context);
  }

  Future<void> _submitUpdates(Room room) async {
    if (!_hasChanges) return;

    setState(() => _isUpdating = true);

    try {
      final userId = ref.read(localUserProvider).value?.id;
      if (userId == null) {
        if (!mounted) return;
        setState(() => _isUpdating = false);
        showErrorMessage(context, 'User not found');
        return;
      }

      String? uploadedImageUrl;

      // Upload image if pending
      if (_pendingImage != null) {
        final folderPath = 'rooms/${room.id}/profile';
        uploadedImageUrl = await CloudinaryService.uploadFileWithFolder(
          filePath: _pendingImage!.path,
          resourceType: 'image',
          folderPath: folderPath,
        );

        if (uploadedImageUrl == null) {
          if (!mounted) return;
          setState(() => _isUpdating = false);
          showErrorMessage(context, 'Failed to upload image');
          return;
        }
      }

      // Check what needs to be updated
      final currentName = room.title.isNotEmpty ? room.title : room.roomCode;
      final currentBio = room.roomBio ?? '';
      final newName = _roomNameController.text.trim();
      final newBio = _roomBioController.text.trim();
      final nameChanged = newName.isNotEmpty && newName != currentName;
      final bioChanged = newBio != currentBio;
      final topicChanged = _pendingTopicId != null && _pendingTopicId != room.roomTopicId;
      final imageChanged = uploadedImageUrl != null;

      // Only update if there are actual changes
      if (nameChanged || bioChanged || topicChanged || imageChanged) {
        final repository = ref.read(partyRepositoryProvider);
        // Always send current values for fields we're not updating to prevent them from being set to null
        final response = await repository.updateRoom(
          roomId: room.id,
          userId: userId,
          title: nameChanged ? newName : (room.title.isNotEmpty ? room.title : room.roomCode),
          themeId: room.themeId,
          topicId: topicChanged ? _pendingTopicId : room.roomTopicId,
          roomTypeId: room.roomType,
          roomImg: imageChanged ? uploadedImageUrl : room.roomAvatarImg,
          roomBio: bioChanged ? newBio : null,
        );

        if (!mounted) {
          setState(() => _isUpdating = false);
          return;
        }

        if (response.isSuccess) {
          // Reset pending changes and sync initial values
          setState(() {
            _pendingImage = null;
            _pendingTopicId = null;
            _initialRoomName = newName.isNotEmpty ? newName : currentName;
            _initialRoomBio = newBio;
            _hasChanges = false;
          });
          showSuccessMessage(context, 'Room updated successfully');
          // Refresh room state
          // ref.invalidate(roomSocketProvider);
        } else {
          showErrorMessage(
            context,
            response.error?.message ?? 'Failed to update room',
          );
        }
      } else {
        // No actual changes to submit
        setState(() {
          _pendingImage = null;
          _pendingTopicId = null;
          _hasChanges = false;
        });
      }
    } catch (e) {
      if (mounted) {
        showErrorMessage(context, 'Error: ${e.toString()}');
      }
    } finally {
      if (mounted) {
        setState(() => _isUpdating = false);
      }
    }
  }

  void _showBlacklistScreen(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.7,
      ),
      isScrollControlled: true,
      builder: (context) => const BlockedUsersScreen(),
    );
  }
}

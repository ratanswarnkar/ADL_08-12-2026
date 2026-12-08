import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' as legacy;
import 'package:image_picker/image_picker.dart';
import 'package:state_notifier/state_notifier.dart';

import '../../auth/data_source/auth_local_data_source.dart';
import '../../../core/utils/cloudinary_service.dart';
import '../data_source/avatar_history_local_data_source.dart';
import '../models/avatar_history.dart';
import '../providers/local_user_provider.dart';
import '../repository/profile_repository.dart';

class AvatarUploadState {
  const AvatarUploadState({
    this.selectedImage,
    this.isPicking = false,
    this.isUploading = false,
    this.errorMessage,
    this.uploadProgress = 0.0,
  });

  final XFile? selectedImage;
  final bool isPicking;
  final bool isUploading;
  final String? errorMessage;
  final double uploadProgress;

  bool get canUpload => selectedImage != null && !isUploading && !isPicking;
  bool get hasImage => selectedImage != null;

  AvatarUploadState copyWith({
    XFile? selectedImage,
    bool? isPicking,
    bool? isUploading,
    String? errorMessage,
    double? uploadProgress,
  }) {
    return AvatarUploadState(
      selectedImage: selectedImage ?? this.selectedImage,
      isPicking: isPicking ?? this.isPicking,
      isUploading: isUploading ?? this.isUploading,
      errorMessage: errorMessage ?? this.errorMessage,
      uploadProgress: uploadProgress ?? this.uploadProgress,
    );
  }
}

class AvatarUploadController extends StateNotifier<AvatarUploadState> {
  AvatarUploadController(this.ref) : super(const AvatarUploadState()) {
    _imagePicker = ImagePicker();
  }

  final Ref ref;
  late final ImagePicker _imagePicker;
  final ProfileRepository _repository = ProfileRepository();
  final AvatarHistoryLocalDataSource _avatarHistoryDataSource = AvatarHistoryLocalDataSource();

  Future<void> pickImageFromGallery() async {
    await _pickImage(ImageSource.gallery);
  }

  Future<void> pickImageFromCamera() async {
    await _pickImage(ImageSource.camera);
  }

  Future<void> _pickImage(ImageSource source) async {
    if (state.isPicking) return;

    state = state.copyWith(isPicking: true, errorMessage: null);

    try {
      final pickedFile = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        state = state.copyWith(
          selectedImage: pickedFile,
          isPicking: false,
          errorMessage: null,
        );
      } else {
        state = state.copyWith(isPicking: false);
      }
    } catch (e) {
      state = state.copyWith(
        isPicking: false,
        errorMessage: 'Failed to pick image: ${e.toString()}',
      );
    }
  }

  void clearSelectedImage() {
    state = state.copyWith(selectedImage: null, errorMessage: null);
  }

  Future<String?> uploadAvatar() async {
    if (!state.canUpload || state.selectedImage == null) return null;

    state = state.copyWith(isUploading: true, errorMessage: null, uploadProgress: 0.0);

    try {
      // Get current user
      final authDataSource = AuthLocalDataSource();
      final currentUser = await authDataSource.getCurrentUser();

      if (currentUser == null) {
        throw Exception('No user found locally');
      }

      state = state.copyWith(uploadProgress: 0.2);

      // Upload image to Cloudinary
      final folderPath = 'avatars/${currentUser.id}/profile';
      final uploadedUrl = await CloudinaryService.uploadFileWithFolder(
        filePath: state.selectedImage!.path,
        resourceType: 'image',
        folderPath: folderPath,
      );

      if (uploadedUrl == null) {
        throw Exception('Failed to upload image to cloud storage');
      }

      state = state.copyWith(uploadProgress: 0.6);

      // Update profile with new avatar URL via backend API
      await _repository.updateAvatar(uploadedUrl);

      state = state.copyWith(uploadProgress: 0.8);

      // Save to avatar history locally
      final avatarHistory = AvatarHistory(
        id: 0, // Will be set by database auto-increment
        userId: currentUser.id,
        avatarUrl: uploadedUrl,
        avatarType: AvatarType.uploaded,
        createdAt: DateTime.now(),
        isActive: true,
      );

      await _avatarHistoryDataSource.addAvatarHistory(avatarHistory);

      state = state.copyWith(
        isUploading: false,
        uploadProgress: 1.0,
        selectedImage: null, // Clear after successful upload
      );

      // Invalidate local user provider to refresh UI
      ref.invalidate(localUserProvider);

      return uploadedUrl;
    } catch (e) {
      state = state.copyWith(
        isUploading: false,
        uploadProgress: 0.0,
        errorMessage: 'Failed to upload avatar: ${e.toString()}',
      );
      return null;
    }
  }

  Future<String?> uploadGif() async {
    // GIF upload functionality is not yet implemented
    // This would require:
    // 1. GIF file picker
    // 2. Upload to Cloudinary with 'image' resource type
    // 3. Backend API call to update profile
    // 4. Avatar history update
    state = state.copyWith(
      errorMessage: 'GIF avatar upload is coming soon! For now, please upload a static image.',
    );
    return null;
  }
}

final avatarUploadControllerProvider =
    legacy.StateNotifierProvider.autoDispose<AvatarUploadController, AvatarUploadState>(
  (ref) => AvatarUploadController(ref),
);

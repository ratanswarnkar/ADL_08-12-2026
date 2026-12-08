import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:state_notifier/state_notifier.dart';
import 'package:image_picker/image_picker.dart';
import 'package:grandMastii/core/api/models/api_response.dart';
import 'package:grandMastii/core/api/models/api_response.dart' as api_models;
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/settings/models/tag.dart';
import 'package:grandMastii/features/social_media/models/post_visibility.dart';
import 'package:grandMastii/features/social_media/models/recorded_audio.dart';
import '../repository/social_media_repository.dart';
import 'create_post_state.dart';

class CreatePostController extends StateNotifier<CreatePostState> {
  CreatePostController(this.ref) : super(const CreatePostState());

  final Ref ref;
  final SocialMediaRepository _repository = SocialMediaRepository();

  /// Add attachments
  void addAttachments(List<XFile> files) {
    if (state.audioClips.isNotEmpty) {
      return;
    }
    final current = List<XFile>.from(state.attachments);
    final remaining = state.remainingAttachmentSlots;
    final toAdd = files.take(remaining).toList();
    current.addAll(toAdd);
    state = state.copyWith(attachments: current);
  }

  /// Remove attachment
  void removeAttachment(XFile file) {
    final current = List<XFile>.from(state.attachments);
    current.removeWhere((element) => element.path == file.path);
    state = state.copyWith(attachments: current);
  }

  /// Add recorded audio clip
  void addAudioClip(RecordedAudio clip) {
    if (!state.canAddMoreAudio || state.attachments.isNotEmpty) {
      return;
    }
    final clips = List<RecordedAudio>.from(state.audioClips)..add(clip);
    state = state.copyWith(audioClips: clips);
  }

  /// Remove recorded audio clip
  void removeAudioClip(RecordedAudio clip) {
    final clips = List<RecordedAudio>.from(state.audioClips)
      ..removeWhere((element) => element.path == clip.path);
    state = state.copyWith(audioClips: clips);

    final file = File(clip.path);
    if (file.existsSync()) {
      file.deleteSync();
    }
  }

  /// Set selected tags
  void setSelectedTags(List<Tag> tags) {
    state = state.copyWith(selectedTags: tags);
  }

  /// Set visibility
  void setVisibility(PostVisibility visibility) {
    state = state.copyWith(visibility: visibility);
  }

  /// Clear all data
  void clear() {
    for (final clip in state.audioClips) {
      final file = File(clip.path);
      if (file.existsSync()) {
        file.deleteSync();
      }
    }
    state = const CreatePostState();
  }

  /// Create post with room image (for room sharing)
  Future<ApiResponse<Map<String, dynamic>>> createPostWithRoomImage({
    required String description,
    required String roomImageUrl,
    String? location,
    bool isCommentEnabled = true,
    bool isLikedCountVisible = false,
  }) async {
    // Validate
    if (description.trim().isEmpty) {
      state = state.copyWith(
        status: CreatePostStatus.error,
        errorMessage: 'Post cannot be empty',
        clearError: false,
      );
      return ApiResponse.error(
        api_models.ApiError.clientError('Post cannot be empty'),
      );
    }

    state = state.copyWith(
      status: CreatePostStatus.creating,
      clearError: true,
    );

    try {
      final user = await ref.read(localUserProvider.future);
      if (user == null) {
        throw Exception('User not found');
      }

      final response = await _repository.createPost(
        userId: user.id,
        description: description,
        imageUrls: [roomImageUrl], // Pass room image URL as image
        audioUrls: [], // No audio for room sharing
        tags: state.selectedTags.map((tag) => tag.name).toList(),
        visibility: state.visibility.value,
        location: location,
        isCommentEnabled: isCommentEnabled,
        isLikedCountVisible: isLikedCountVisible,
      );

      if (response.isSuccess) {
        state = state.copyWith(
          status: CreatePostStatus.success,
          clearError: true,
        );
      } else {
        state = state.copyWith(
          status: CreatePostStatus.error,
          errorMessage: response.error?.message ?? 'Failed to create post',
          clearError: false,
        );
      }

      return response;
    } catch (e) {
      state = state.copyWith(
        status: CreatePostStatus.error,
        errorMessage: e.toString(),
        clearError: false,
      );
      return ApiResponse.error(
        api_models.ApiError.clientError(e.toString()),
      );
    }
  }

  /// Create post
  Future<ApiResponse<Map<String, dynamic>>> createPost({
    required String description,
    String? location,
    bool isCommentEnabled = true,
    bool isLikedCountVisible = false,
  }) async {
    // Validate
    if (description.trim().isEmpty &&
        state.attachments.isEmpty &&
        state.audioClips.isEmpty) {
      state = state.copyWith(
        status: CreatePostStatus.error,
        errorMessage: 'Post cannot be empty',
        clearError: false,
      );
      return ApiResponse.error(
        api_models.ApiError.clientError('Post cannot be empty'),
      );
    }

    // Get user
    final userAsync = ref.read(localUserProvider);
    final user = await userAsync.value;
    if (user == null) {
      state = state.copyWith(
        status: CreatePostStatus.error,
        errorMessage: 'User not found',
        clearError: false,
      );
      return ApiResponse.error(
        api_models.ApiError.clientError('User not found'),
      );
    }

    // Upload images if any (in parallel for better performance)
    List<String> imageUrls = [];
    List<String> audioUrls = [];
    if (state.attachments.isNotEmpty) {
      state = state.copyWith(
        status: CreatePostStatus.uploading,
        uploadProgress: 0.0,
      );

      try {
        // All images upload in parallel, not sequentially
        imageUrls = await _repository.uploadImages(
          images: state.attachments,
          userId: user.id,
        );
        if (imageUrls.isEmpty && state.attachments.isNotEmpty) {
          state = state.copyWith(
            status: CreatePostStatus.error,
            errorMessage: 'Failed to upload images',
            clearError: false,
          );
          return ApiResponse.error(
            api_models.ApiError.networkError('Failed to upload images'),
          );
        }
      } catch (e) {
        state = state.copyWith(
          status: CreatePostStatus.error,
          errorMessage: 'Error uploading images: ${e.toString()}',
          clearError: false,
        );
        return ApiResponse.error(
          api_models.ApiError.networkError('Error uploading images: ${e.toString()}'),
        );
      }
    }

    // Upload audio clips if any
    if (state.audioClips.isNotEmpty) {
      state = state.copyWith(
        status: CreatePostStatus.uploading,
        uploadProgress: 0.0,
      );

      try {
        final audioPaths = state.audioClips.map((clip) => clip.path).toList();
        audioUrls = await _repository.uploadAudios(
          audioPaths: audioPaths,
          userId: user.id,
        );
        if (audioUrls.length != state.audioClips.length) {
          state = state.copyWith(
            status: CreatePostStatus.error,
            errorMessage: 'Failed to upload voice notes',
            clearError: false,
          );
          return ApiResponse.error(
            api_models.ApiError.networkError('Failed to upload voice notes'),
          );
        }
      } catch (e) {
        state = state.copyWith(
          status: CreatePostStatus.error,
          errorMessage: 'Error uploading voice notes: ${e.toString()}',
          clearError: false,
        );
        return ApiResponse.error(
          api_models.ApiError.networkError(
            'Error uploading voice notes: ${e.toString()}',
          ),
        );
      }
    }

    // Create post
    state = state.copyWith(
      status: CreatePostStatus.creating,
      uploadProgress: 1.0,
    );

    try {
      final tagNames = state.selectedTags.map((tag) => tag.name).toList();
      final response = await _repository.createPost(
        userId: user.id,
        description: description.trim(),
        location: location,
        isCommentEnabled: isCommentEnabled,
        isLikedCountVisible: isLikedCountVisible,
        imageUrls: imageUrls,
        audioUrls: audioUrls,
        tags: tagNames,
        visibility: state.visibility.value,
      );

      if (response.isSuccess) {
        state = state.copyWith(
          status: CreatePostStatus.success,
          clearError: true,
          clearAttachments: true,
          clearAudio: true,
        );
      } else {
        state = state.copyWith(
          status: CreatePostStatus.error,
          errorMessage: response.error?.message ?? 'Failed to create post',
          clearError: false,
        );
      }

      return response;
    } catch (e) {
      state = state.copyWith(
        status: CreatePostStatus.error,
        errorMessage: 'Error: ${e.toString()}',
        clearError: false,
      );
      return ApiResponse.error(
        api_models.ApiError.networkError('Error: ${e.toString()}'),
      );
    }
  }
}

final createPostControllerProvider =
    StateNotifierProvider.autoDispose<CreatePostController, CreatePostState>(
  (ref) => CreatePostController(ref),
);


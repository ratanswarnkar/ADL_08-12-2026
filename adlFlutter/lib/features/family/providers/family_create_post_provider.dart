import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:image_picker/image_picker.dart';
import 'package:grandMastii/core/api/models/api_response.dart';
import 'package:grandMastii/core/api/models/api_response.dart' as api_models;
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/family/repository/family_posts_repository.dart';
import 'package:grandMastii/features/social_media/repository/social_media_repository.dart';
import 'package:state_notifier/state_notifier.dart';

class FamilyCreatePostState {
  final List<XFile> attachments;
  final bool isLoading;
  final String? errorMessage;

  const FamilyCreatePostState({
    this.attachments = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  bool get hasMedia => attachments.isNotEmpty;

  FamilyCreatePostState copyWith({
    List<XFile>? attachments,
    bool? isLoading,
    String? errorMessage,
  }) {
    return FamilyCreatePostState(
      attachments: attachments ?? this.attachments,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

class FamilyCreatePostController extends StateNotifier<FamilyCreatePostState> {
  FamilyCreatePostController(this.ref)
    : _familyRepository = FamilyPostsRepository(),
      _socialRepository = SocialMediaRepository(),
      super(const FamilyCreatePostState());

  final Ref ref;
  final FamilyPostsRepository _familyRepository;
  final SocialMediaRepository _socialRepository;

  void addAttachments(List<XFile> files) {
    final current = List<XFile>.from(state.attachments);
    current.addAll(files);
    state = state.copyWith(attachments: current);
  }

  void removeAttachment(XFile file) {
    final current = List<XFile>.from(state.attachments)
      ..removeWhere((element) => element.path == file.path);
    state = state.copyWith(attachments: current);
  }

  void clear() {
    for (final file in state.attachments) {
      final f = File(file.path);
      if (f.existsSync()) {
        f.deleteSync();
      }
    }
    state = const FamilyCreatePostState();
  }

  Future<ApiResponse<dynamic>> createFamilyPost({
    required int familyId,
    required String content,
  }) async {
    if (content.trim().isEmpty && state.attachments.isEmpty) {
      state = state.copyWith(errorMessage: 'Post cannot be empty');
      return ApiResponse.error(
        api_models.ApiError.clientError('Post cannot be empty'),
      );
    }

    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final user = await ref.read(localUserProvider.future);
      if (user == null) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'User not found',
        );
        return ApiResponse.error(
          api_models.ApiError.clientError('User not found'),
        );
      }

      List<String> mediaUrls = [];
      if (state.attachments.isNotEmpty) {
        mediaUrls = await _socialRepository.uploadImages(
          images: state.attachments,
          userId: user.id,
        );
      }

      final response = await _familyRepository.createFamilyPost(
        familyId: familyId,
        userId: user.id,
        postType: 'image',
        content: content.trim(),
        mediaUrls: mediaUrls,
      );

      state = state.copyWith(isLoading: false);
      return response;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return ApiResponse.error(api_models.ApiError.networkError(e.toString()));
    }
  }
}

final familyCreatePostControllerProvider =
    StateNotifierProvider.autoDispose<
      FamilyCreatePostController,
      FamilyCreatePostState
    >((ref) => FamilyCreatePostController(ref));

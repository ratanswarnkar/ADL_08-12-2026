import 'package:grandMastii/features/settings/models/tag.dart';
import 'package:grandMastii/features/social_media/models/post_visibility.dart';
import 'package:grandMastii/features/social_media/models/recorded_audio.dart';
import 'package:image_picker/image_picker.dart';

enum CreatePostStatus {
  initial,
  uploading,
  creating,
  success,
  error,
}

class CreatePostState {
  final CreatePostStatus status;
  final List<XFile> attachments;
  final List<RecordedAudio> audioClips;
  final List<Tag> selectedTags;
  final PostVisibility visibility;
  final String? errorMessage;
  final double uploadProgress;

  const CreatePostState({
    this.status = CreatePostStatus.initial,
    this.attachments = const [],
    this.audioClips = const [],
    this.selectedTags = const [],
    this.visibility = PostVisibility.public,
    this.errorMessage,
    this.uploadProgress = 0.0,
  });

  CreatePostState copyWith({
    CreatePostStatus? status,
    List<XFile>? attachments,
    List<RecordedAudio>? audioClips,
    List<Tag>? selectedTags,
    PostVisibility? visibility,
    String? errorMessage,
    double? uploadProgress,
    bool clearError = false,
    bool clearAttachments = false,
    bool clearAudio = false,
    bool clearTags = false,
  }) {
    return CreatePostState(
      status: status ?? this.status,
      attachments: clearAttachments
          ? const []
          : attachments ?? this.attachments,
      audioClips: clearAudio ? const [] : audioClips ?? this.audioClips,
      selectedTags: clearTags ? const [] : selectedTags ?? this.selectedTags,
      visibility: visibility ?? this.visibility,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      uploadProgress: uploadProgress ?? this.uploadProgress,
    );
  }

  bool get isLoading => status == CreatePostStatus.uploading ||
      status == CreatePostStatus.creating;
  bool get isSuccess => status == CreatePostStatus.success;
  bool get hasError => status == CreatePostStatus.error;
  bool get canAddMoreAttachments => attachments.length < 9;
  int get remainingAttachmentSlots => 9 - attachments.length;
  bool get hasAudio => audioClips.isNotEmpty;
  bool get hasMedia => attachments.isNotEmpty || audioClips.isNotEmpty;
  bool get canAddMoreAudio => audioClips.isEmpty;
  int get remainingAudioSlots => 1 - audioClips.length;
}


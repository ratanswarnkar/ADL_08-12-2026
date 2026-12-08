import 'package:grandMastii/features/social_media/models/post_detail.dart';

class PostDetailsState {
  const PostDetailsState({
    this.isLoading = false,
    this.isRefreshing = false,
    this.post,
    this.comments = const [],
    this.errorMessage,
    this.hasRemoteData = false,
    this.hasAttemptedFetch = false,
  });

  final bool isLoading;
  final bool isRefreshing;
  final PostDetail? post;
  final List<PostThreadComment> comments;
  final String? errorMessage;
  final bool hasRemoteData;
  final bool hasAttemptedFetch;

  bool get hasData => post != null;

  PostDetailsState copyWith({
    bool? isLoading,
    bool? isRefreshing,
    PostDetail? post,
    List<PostThreadComment>? comments,
    String? errorMessage,
    bool? hasRemoteData,
    bool? hasAttemptedFetch,
    bool clearError = false,
  }) {
    return PostDetailsState(
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      post: post ?? this.post,
      comments: comments ?? this.comments,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      hasRemoteData: hasRemoteData ?? this.hasRemoteData,
      hasAttemptedFetch: hasAttemptedFetch ?? this.hasAttemptedFetch,
    );
  }

  factory PostDetailsState.initial({PostDetail? initialPost}) {
    return PostDetailsState(
      post: initialPost,
      isLoading: initialPost == null,
      hasRemoteData: false,
      hasAttemptedFetch: false,
    );
  }
}

class PostDetailsArgs {
  const PostDetailsArgs({
    required this.postId,
    required this.userId,
    this.initialPayload,
  });

  final int postId;
  final int userId;
  final Map<String, dynamic>? initialPayload;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PostDetailsArgs &&
        other.postId == postId &&
        other.userId == userId;
  }

  @override
  int get hashCode => Object.hash(postId, userId);
}


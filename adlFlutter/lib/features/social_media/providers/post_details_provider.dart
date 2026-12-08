import 'dart:async';

import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/features/social_media/models/post_detail.dart';
import 'package:grandMastii/features/social_media/providers/post_details_state.dart';
import 'package:grandMastii/features/social_media/providers/post_state_cache_provider.dart';
import 'package:grandMastii/features/social_media/repository/social_media_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:state_notifier/state_notifier.dart';

class PostDetailsController extends StateNotifier<PostDetailsState> {
  PostDetailsController(
    this.ref, {
    required this.args,
  })  : _repository = SocialMediaRepository(),
        _apiClient = ApiClient.instance,
        super(
          PostDetailsState.initial(
            initialPost: _buildInitialPost(args.initialPayload),
          ),
        ) {
    _fetch();
    unawaited(_initializeSocketSubscription());
  }

  bool _isDisposed = false;

  final Ref ref;
  final PostDetailsArgs args;
  final SocialMediaRepository _repository;
  final ApiClient _apiClient;
  bool _socketListenerAttached = false;
  void Function(dynamic data)? _postDetailsHandler;

  static PostDetail? _buildInitialPost(Map<String, dynamic>? payload) {
    if (payload == null) return null;
    return PostDetail.fromFallback(payload);
  }

  Future<void> refresh() => _fetch(isRefresh: true);

  /// Optimistically update like state without fetching from server
  void updateLikeState(bool isLiked, int likeCount) {
    final currentPost = state.post;
    if (currentPost == null) return;

    final updatedPost = PostDetail(
      id: currentPost.id,
      userId: currentPost.userId,
      description: currentPost.description,
      location: currentPost.location,
      visibility: currentPost.visibility,
      isCommentEnabled: currentPost.isCommentEnabled,
      isLikedCountVisible: currentPost.isLikedCountVisible,
      isPinned: currentPost.isPinned,
      createdAt: currentPost.createdAt,
      updatedAt: currentPost.updatedAt,
      isLiked: isLiked,
      likeCount: likeCount,
      commentCount: currentPost.commentCount,
      tags: currentPost.tags,
      media: currentPost.media,
      likes: currentPost.likes,
      inlineComments: currentPost.inlineComments,
      user: currentPost.user,
      isFollowing: currentPost.isFollowing,
    );

    _safeUpdateState((currentState) => currentState.copyWith(post: updatedPost));
  }

  /// Optimistically add a comment to the comments list (for immediate UI feedback)
  /// The socket will confirm and replace this with the actual server response
  void addOptimisticComment({
    required String comment,
    required int userId,
    required String username,
    required String avatarUrl,
    int? parentId,
    int? taggedUserId,
    String? taggedUsername,
    String? taggedAvatarUrl,
  }) {
    final now = DateTime.now();
    final currentPost = state.post;
    
    // If parentId is provided, this is a reply - add as sub-comment
    if (parentId != null) {
      // Find the parent comment and add the reply as a sub-comment
      final updatedComments = state.comments.map((parentComment) {
        if (parentComment.id == parentId) {
          // Create the optimistic sub-comment
          final optimisticSubComment = PostSubComment(
            id: -1, // Temporary ID, will be replaced by socket
            userId: userId,
            comment: comment,
            replyUser: PostCommentUser(
              id: userId,
              username: username,
              avatarUrl: avatarUrl,
            ),
            tagUser: taggedUserId != null && taggedUsername != null
                ? PostCommentUser(
                    id: taggedUserId,
                    username: taggedUsername,
                    avatarUrl: taggedAvatarUrl ?? '',
                  )
                : null,
          );

          // Add the sub-comment to the parent's subComments list
          final updatedSubComments = [optimisticSubComment, ...parentComment.subComments];
          
          return PostThreadComment(
            id: parentComment.id,
            userId: parentComment.userId,
            comment: parentComment.comment,
            username: parentComment.username,
            avatarUrl: parentComment.avatarUrl,
            createdAt: parentComment.createdAt,
            subComments: updatedSubComments,
          );
        }
        return parentComment;
      }).toList();

      // Update comment count in post
      if (currentPost != null) {
        final updatedPost = PostDetail(
          id: currentPost.id,
          userId: currentPost.userId,
          description: currentPost.description,
          location: currentPost.location,
          visibility: currentPost.visibility,
          isCommentEnabled: currentPost.isCommentEnabled,
          isLikedCountVisible: currentPost.isLikedCountVisible,
          isPinned: currentPost.isPinned,
          createdAt: currentPost.createdAt,
          updatedAt: currentPost.updatedAt,
          isLiked: currentPost.isLiked,
          likeCount: currentPost.likeCount,
          commentCount: currentPost.commentCount + 1,
          tags: currentPost.tags,
          media: currentPost.media,
          likes: currentPost.likes,
          inlineComments: currentPost.inlineComments,
          user: currentPost.user,
          isFollowing: currentPost.isFollowing,
        );

        state = state.copyWith(
          post: updatedPost,
          comments: updatedComments,
        );

        // Also update cache for consistency
        final cacheController = ref.read(postStateCacheProvider.notifier);
        cacheController.updatePostState(
          postId: currentPost.id,
          commentCount: updatedPost.commentCount,
          isOptimistic: true,
        );
      } else {
        state = state.copyWith(comments: updatedComments);
      }
    } else {
      // This is a top-level comment
      final optimisticComment = PostThreadComment(
        id: -1, // Temporary ID, will be replaced by socket
        userId: userId,
        comment: comment,
        username: username,
        avatarUrl: avatarUrl,
        createdAt: now,
        subComments: const [],
      );

      // Add to beginning of comments list for immediate visibility
      final updatedComments = [optimisticComment, ...state.comments];

      // Update comment count in post
      if (currentPost != null) {
        final updatedPost = PostDetail(
          id: currentPost.id,
          userId: currentPost.userId,
          description: currentPost.description,
          location: currentPost.location,
          visibility: currentPost.visibility,
          isCommentEnabled: currentPost.isCommentEnabled,
          isLikedCountVisible: currentPost.isLikedCountVisible,
          isPinned: currentPost.isPinned,
          createdAt: currentPost.createdAt,
          updatedAt: currentPost.updatedAt,
          isLiked: currentPost.isLiked,
          likeCount: currentPost.likeCount,
          commentCount: currentPost.commentCount + 1,
          tags: currentPost.tags,
          media: currentPost.media,
          likes: currentPost.likes,
          inlineComments: currentPost.inlineComments,
          user: currentPost.user,
          isFollowing: currentPost.isFollowing,
        );

        state = state.copyWith(
          post: updatedPost,
          comments: updatedComments,
        );

        // Also update cache for consistency
        final cacheController = ref.read(postStateCacheProvider.notifier);
        cacheController.updatePostState(
          postId: currentPost.id,
          commentCount: updatedPost.commentCount,
          isOptimistic: true,
        );
      } else {
        state = state.copyWith(comments: updatedComments);
      }
    }
  }

  /// Remove optimistic comment (if API call fails)
  void removeOptimisticComment() {
    final currentPost = state.post;
    if (currentPost == null) return;

    bool foundOptimisticComment = false;
    
    // Remove optimistic comments (id: -1) from both top-level and sub-comments
    final updatedComments = state.comments.map((comment) {
      // Check if this is an optimistic top-level comment
      if (comment.id == -1) {
        foundOptimisticComment = true;
        return null; // Remove this comment
      }
      
      // Check for optimistic sub-comments
      final hasOptimisticSubComment = comment.subComments.any((sub) => sub.id == -1);
      if (hasOptimisticSubComment) {
        foundOptimisticComment = true;
        // Remove optimistic sub-comments
        final updatedSubComments = comment.subComments
            .where((sub) => sub.id != -1)
            .toList();
        
        return PostThreadComment(
          id: comment.id,
          userId: comment.userId,
          comment: comment.comment,
          username: comment.username,
          avatarUrl: comment.avatarUrl,
          createdAt: comment.createdAt,
          subComments: updatedSubComments,
        );
      }
      
      return comment;
    }).whereType<PostThreadComment>().toList();

    if (foundOptimisticComment) {
      // Revert comment count
      final updatedPost = PostDetail(
        id: currentPost.id,
        userId: currentPost.userId,
        description: currentPost.description,
        location: currentPost.location,
        visibility: currentPost.visibility,
        isCommentEnabled: currentPost.isCommentEnabled,
        isLikedCountVisible: currentPost.isLikedCountVisible,
        isPinned: currentPost.isPinned,
        createdAt: currentPost.createdAt,
        updatedAt: currentPost.updatedAt,
        isLiked: currentPost.isLiked,
        likeCount: currentPost.likeCount,
        commentCount: currentPost.commentCount > 0
            ? currentPost.commentCount - 1
            : 0,
        tags: currentPost.tags,
        media: currentPost.media,
        likes: currentPost.likes,
        inlineComments: currentPost.inlineComments,
        user: currentPost.user,
        isFollowing: currentPost.isFollowing,
      );

      state = state.copyWith(
        post: updatedPost,
        comments: updatedComments,
      );

      // Revert cache
      final cacheController = ref.read(postStateCacheProvider.notifier);
      cacheController.updatePostState(
        postId: currentPost.id,
        commentCount: updatedPost.commentCount,
      );
    }
  }

  // Helper method to safely update state only if not disposed
  void _safeUpdateState(PostDetailsState Function(PostDetailsState) updater) {
    if (!_isDisposed) {
      try {
        state = updater(state);
      } catch (e) {
        // Controller disposed, silently ignore
        print('PostDetailsController: Ignoring state update after dispose: $e');
      }
    }
  }

  Future<void> _fetch({bool isRefresh = false}) async {
    if (args.postId == 0 || args.userId == 0) return;

    _safeUpdateState((currentState) => currentState.copyWith(
      isLoading: !isRefresh && !currentState.hasData,
      isRefreshing: isRefresh,
      clearError: true,
      hasAttemptedFetch: currentState.hasAttemptedFetch,
    ));

    try {
      final details = await _repository.fetchPostDetails(
        postId: args.postId,
        userId: args.userId,
      );

      if (details == null) {
        _safeUpdateState((currentState) => currentState.copyWith(
          isLoading: false,
          isRefreshing: false,
          errorMessage: 'Unable to load post details.',
          hasRemoteData: false,
          hasAttemptedFetch: true,
        ));
        return;
      }

      // Update cache with fresh post data (only if not disposed)
      if (!_isDisposed && ref.mounted) {
        try {
          final cacheController = ref.read(postStateCacheProvider.notifier);
          cacheController.updatePostState(
            postId: details.post.id,
            isLiked: details.post.isLiked,
            likeCount: details.post.likeCount,
            commentCount: details.post.commentCount,
            isOptimistic: false,
          );
        } catch (e) {
          // Cache update failed, continue anyway
          print('PostDetailsController: Cache update failed: $e');
        }
      }

      _safeUpdateState((currentState) => currentState.copyWith(
        isLoading: false,
        isRefreshing: false,
        post: details.post,
        comments: details.comments,
        hasRemoteData: true,
        hasAttemptedFetch: true,
      ));
    } catch (_) {
      _safeUpdateState((currentState) => currentState.copyWith(
        isLoading: false,
        isRefreshing: false,
        errorMessage: 'Failed to load post.',
        hasRemoteData: false,
        hasAttemptedFetch: true,
      ));
    }
  }

  Future<void> _initializeSocketSubscription() async {
    if (_socketListenerAttached || args.postId == 0 || args.userId == 0) {
      return;
    }
    _socketListenerAttached = true;

    _postDetailsHandler = (dynamic payload) {
      // Check if controller has been disposed
      if (_isDisposed) return;

      Map<String, dynamic>? raw;
      if (payload is Map<String, dynamic>) {
        raw = payload;
      } else if (payload is Map) {
        raw = payload.map(
          (key, value) => MapEntry(key.toString(), value),
        );
      }

      if (raw == null || raw.isEmpty) return;

      try {
        final response = PostDetailResponse.fromJson(raw);
        if (response.post.id != args.postId) {
          return;
        }

        // Update shared cache so list tiles stay in sync.
        if (ref.mounted) {
          final cacheController = ref.read(postStateCacheProvider.notifier);
          cacheController.updatePostState(
            postId: response.post.id,
            isLiked: response.post.isLiked,
            likeCount: response.post.likeCount,
            commentCount: response.post.commentCount,
            isOptimistic: false,
          );
        }

        // Replace optimistic comments (id: -1) with real comments from server
        // This ensures smooth transition from optimistic to confirmed state
        _safeUpdateState((currentState) {
          final updatedComments = _mergeCommentsWithSocketUpdate(
            currentComments: currentState.comments,
            socketComments: response.comments,
          );

          return currentState.copyWith(
            post: response.post,
            comments: updatedComments,
            isLoading: false,
            isRefreshing: false,
            hasRemoteData: true,
            hasAttemptedFetch: true,
            clearError: true,
          );
        });
      } catch (error, stackTrace) {
        // Log but don't crash the stream.
        Zone.current.handleUncaughtError(error, stackTrace);
      }
    };

    _apiClient.onPostDetailsData(
      _postDetailsHandler!,
      replaceExisting: true,
    );

    try {
      await _apiClient.connectSocket();
      await _apiClient.emitPostDetailsSubscribe(
        userId: args.userId,
        postId: args.postId,
      );
    } catch (error) {
      state = state.copyWith(
        errorMessage: 'Unable to subscribe to live post updates.',
      );
    }
  }

  /// Merge optimistic comments with socket updates
  /// Replaces optimistic comments (id: -1) with real comments from server
  List<PostThreadComment> _mergeCommentsWithSocketUpdate({
    required List<PostThreadComment> currentComments,
    required List<PostThreadComment> socketComments,
  }) {
    // Socket provides the full authoritative list from server
    // If we had optimistic comments (id: -1), they will be replaced
    // by the real comments from the socket update
    return socketComments;
  }

  @override
  void dispose() {
    _isDisposed = true;
    if (_postDetailsHandler != null) {
      _apiClient.offPostDetailsData(_postDetailsHandler);
    }
    _apiClient.cancelPostDetailsSubscribe(args.postId);
    super.dispose();
  }
}

final postDetailsProvider = StateNotifierProvider.autoDispose
    .family<PostDetailsController, PostDetailsState, PostDetailsArgs>(
  (ref, args) => PostDetailsController(ref, args: args),
);


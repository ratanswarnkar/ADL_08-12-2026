import 'package:grandMastii/features/home/providers/home_posts_provider.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/social_media/providers/post_state_cache_provider.dart';
import 'package:grandMastii/features/social_media/repository/social_media_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:state_notifier/state_notifier.dart';

class PostInteractionState {
  const PostInteractionState({
    this.isProcessing = false,
    this.errorMessage,
  });

  final bool isProcessing;
  final String? errorMessage;

  PostInteractionState copyWith({
    bool? isProcessing,
    String? errorMessage,
    bool clearError = false,
  }) {
    return PostInteractionState(
      isProcessing: isProcessing ?? this.isProcessing,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class PostInteractionController extends StateNotifier<PostInteractionState> {
  PostInteractionController(this.ref)
      : _repository = SocialMediaRepository(),
        super(const PostInteractionState());

  final Ref ref;
  final SocialMediaRepository _repository;

  Future<bool?> toggleLike(int postId, {bool? currentIsLiked, int? currentLikeCountParam}) async {
    if (state.isProcessing) return null;
    state = state.copyWith(isProcessing: true, clearError: true);

    try {
      final user = await ref.read(localUserProvider.future);
      if (user == null) {
        state = state.copyWith(
          isProcessing: false,
          errorMessage: 'User not available',
        );
        return null;
      }

      // Get current state from cache for rollback if needed
      final cacheController = ref.read(postStateCacheProvider.notifier);
      final currentCache = cacheController.getPostState(postId);

      // Initialize cache if not present (use provided values or fallback to false/0)
      final currentLiked = currentCache?.isLiked ?? currentIsLiked ?? false;
      final currentLikeCount = currentCache?.likeCount ?? currentLikeCountParam ?? 0;
      
      // Store previous state for rollback
      final previousState = currentCache ?? PostStateCache(
        isLiked: currentLiked,
        likeCount: currentLikeCount,
      );
      
      // Determine new state
      final newLiked = !currentLiked;
      final newLikeCount = newLiked 
          ? currentLikeCount + 1 
          : (currentLikeCount > 0 ? currentLikeCount - 1 : 0);

      // Optimistic update in cache
      cacheController.updatePostState(
        postId: postId,
        isLiked: newLiked,
        likeCount: newLikeCount,
        isOptimistic: true,
      );

      // Make API call
      final response = await _repository.likePost(
        userId: user.id,
        postId: postId,
      );

      if (!response.isSuccess || response.data == null) {
        // Revert optimistic update on error
        cacheController.revertUpdate(postId, previousState);
        state = state.copyWith(
          isProcessing: false,
          errorMessage: response.error?.message ?? 'Failed to like post',
        );
        return null;
      }

      final liked = response.data!['liked'] as bool? ?? true;
      // Server may return like_count or we use our calculated value
      final likeCountFromServer = response.data!['like_count'] as int?;
      final finalLikeCount = likeCountFromServer ?? (liked ? newLikeCount : (newLikeCount > 0 ? newLikeCount : 0));

      // Update cache with confirmed server response
      cacheController.updatePostState(
        postId: postId,
        isLiked: liked,
        likeCount: finalLikeCount,
        isOptimistic: false,
      );

      // Update centralized repository for consistency across all tabs
      final repository = ref.read(homePostRepositoryProvider);
      // Update all relevant tabs that might show this post
      const relevantTabs = ['for_you', 'nearby_moment', 'nearby', 'online', 'following'];
      for (final tab in relevantTabs) {
        await repository.updatePostLike(tab, postId, liked, finalLikeCount);
      }

      state = state.copyWith(isProcessing: false, clearError: true);
      return liked;
    } catch (e) {
      // Revert optimistic update on error
      final cacheController = ref.read(postStateCacheProvider.notifier);
      final currentCache = cacheController.getPostState(postId);
      if (currentCache?.isOptimistic == true) {
        // Revert to previous state if available
        cacheController.removePostState(postId);
      }
      
      state = state.copyWith(
        isProcessing: false,
        errorMessage: 'Failed to like post',
      );
      return null;
    }
  }

  Future<bool> deletePost(int postId) async {
    if (state.isProcessing) return false;
    state = state.copyWith(isProcessing: true, clearError: true);

    try {
      final user = await ref.read(localUserProvider.future);
      if (user == null) {
        state = state.copyWith(
          isProcessing: false,
          errorMessage: 'User not available',
        );
        return false;
      }

      final response = await _repository.deletePost(
        userId: user.id,
        postId: postId,
      );

      if (!response.isSuccess) {
        state = state.copyWith(
          isProcessing: false,
          errorMessage: response.error?.message ?? 'Failed to delete post',
        );
        return false;
      }

      final data = response.data;
      if (data != null && data['status'] == false) {
        state = state.copyWith(
          isProcessing: false,
          errorMessage: data['message']?.toString() ?? 'Failed to delete post',
        );
        return false;
      }

      state = state.copyWith(isProcessing: false, clearError: true);
      return true;
    } catch (e) {
      state = state.copyWith(
        isProcessing: false,
        errorMessage: 'Failed to delete post',
      );
      return false;
    }
  }

  Future<bool> addComment({
    required int postId,
    required String comment,
    int? parentId,
    int? taggedUserId,
  }) async {
    if (state.isProcessing) return false;
    state = state.copyWith(isProcessing: true, clearError: true);

    try {
      final user = await ref.read(localUserProvider.future);
      if (user == null) {
        state = state.copyWith(
          isProcessing: false,
          errorMessage: 'User not available',
        );
        return false;
      }

      // Optimistically increment comment count in cache
      final cacheController = ref.read(postStateCacheProvider.notifier);
      final currentCache = cacheController.getPostState(postId);
      final previousCommentCount = currentCache?.commentCount ?? 0;
      
      cacheController.incrementCommentCount(postId);

      final response = await _repository.addComment(
        userId: user.id,
        postId: postId,
        comment: comment.trim(),
        parentId: parentId,
        taggedUserId: taggedUserId,
      );

      if (!response.isSuccess) {
        // Revert optimistic update on error
        if (currentCache != null) {
          cacheController.updatePostState(
            postId: postId,
            commentCount: previousCommentCount,
          );
        }
        state = state.copyWith(
          isProcessing: false,
          errorMessage: response.error?.message ?? 'Failed to add comment',
        );
        return false;
      }

      // Update cache with server response if available
      final commentCountFromServer = response.data?['comment_count'] as int?;
      if (commentCountFromServer != null) {
        cacheController.updatePostState(
          postId: postId,
          commentCount: commentCountFromServer,
        );
      }

      state = state.copyWith(isProcessing: false, clearError: true);
      return true;
    } catch (e) {
      // Revert optimistic update on error
      final cacheController = ref.read(postStateCacheProvider.notifier);
      final currentCache = cacheController.getPostState(postId);
      if (currentCache != null) {
        cacheController.removePostState(postId);
      }
      
      state = state.copyWith(
        isProcessing: false,
        errorMessage: 'Failed to add comment',
      );
      return false;
    }
  }

  Future<bool> followUser({
    required int userId,
    int? postId,
  }) async {
    if (state.isProcessing) return false;

    try {
      final user = await ref.read(localUserProvider.future);
      if (user == null) {
        return false;
      }

      // 🎯 OPTIMISTIC UPDATE: Immediately show following state
      final repository = ref.read(homePostRepositoryProvider);
      await repository.updateUserFollowStatus(userId, true); // Assume success

      state = state.copyWith(isProcessing: true, clearError: true);

      // Make API call in background
      final response = await _repository.followUser(
        userId: user.id,
        followerId: userId,
        postId: postId,
      );

      if (!response.isSuccess) {
        // ❌ API failed: Revert optimistic update
        await repository.updateUserFollowStatus(userId, false); // Revert to not following
        state = state.copyWith(
          isProcessing: false,
          errorMessage: response.error?.message ?? 'Failed to follow user',
        );
        return false;
      }

      // ✅ API succeeded: Confirm the optimistic update
      final followed = response.data?['followed'] as bool? ?? true;
      if (!followed) {
        // Server says not followed, revert
        await repository.updateUserFollowStatus(userId, false);
      }

      state = state.copyWith(isProcessing: false, clearError: true);
      return true;

    } catch (e) {
      // ❌ Exception: Revert optimistic update
      final repository = ref.read(homePostRepositoryProvider);
      await repository.updateUserFollowStatus(userId, false); // Revert to not following

      state = state.copyWith(
        isProcessing: false,
        errorMessage: 'Failed to follow user',
      );
      return false;
    }
  }

  Future<bool> unfollowUser({required int userId}) async {
    if (state.isProcessing) return false;

    try {
      final user = await ref.read(localUserProvider.future);
      if (user == null) return false;

      final repository = ref.read(homePostRepositoryProvider);
      await repository.updateUserFollowStatus(userId, false);

      state = state.copyWith(isProcessing: true, clearError: true);

      final response = await _repository.unfollowUser(
        userId: user.id,
        followerId: userId,
      );

      if (!response.isSuccess) {
        await repository.updateUserFollowStatus(userId, true);
        state = state.copyWith(
          isProcessing: false,
          errorMessage: response.error?.message ?? 'Failed to unfollow user',
        );
        return false;
      }

      state = state.copyWith(isProcessing: false, clearError: true);
      return true;
    } catch (e) {
      final repository = ref.read(homePostRepositoryProvider);
      await repository.updateUserFollowStatus(userId, true);
      state = state.copyWith(
        isProcessing: false,
        errorMessage: 'Failed to unfollow user',
      );
      return false;
    }
  }
}

final postInteractionProvider = StateNotifierProvider<PostInteractionController,
    PostInteractionState>(
  (ref) => PostInteractionController(ref),
);


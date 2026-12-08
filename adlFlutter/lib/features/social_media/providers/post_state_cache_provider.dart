import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:state_notifier/state_notifier.dart';

/// Centralized cache for post states (like status, like count, comment count)
/// This ensures all screens stay synchronized when post data changes
class PostStateCache {
  const PostStateCache({
    this.isLiked = false,
    this.likeCount = 0,
    this.commentCount = 0,
    this.isOptimistic = false,
  });

  final bool isLiked;
  final int likeCount;
  final int commentCount;
  final bool isOptimistic; // True if this is an optimistic update pending server confirmation

  PostStateCache copyWith({
    bool? isLiked,
    int? likeCount,
    int? commentCount,
    bool? isOptimistic,
  }) {
    return PostStateCache(
      isLiked: isLiked ?? this.isLiked,
      likeCount: likeCount ?? this.likeCount,
      commentCount: commentCount ?? this.commentCount,
      isOptimistic: isOptimistic ?? this.isOptimistic,
    );
  }
}

/// Provider that manages post state cache
class PostStateCacheController extends StateNotifier<Map<int, PostStateCache>> {
  PostStateCacheController() : super({});

  /// Get current state for a post
  PostStateCache? getPostState(int postId) {
    return state[postId];
  }

  /// Update post state (for optimistic updates or confirmed updates)
  void updatePostState({
    required int postId,
    bool? isLiked,
    int? likeCount,
    int? commentCount,
    bool isOptimistic = false,
  }) {
    final current = state[postId] ?? const PostStateCache();
    final updated = current.copyWith(
      isLiked: isLiked ?? current.isLiked,
      likeCount: likeCount ?? current.likeCount,
      commentCount: commentCount ?? current.commentCount,
      isOptimistic: isOptimistic,
    );
    state = {...state, postId: updated};
  }

  /// Increment comment count (optimistic update)
  void incrementCommentCount(int postId) {
    final current = state[postId] ?? const PostStateCache();
    final updated = current.copyWith(
      commentCount: current.commentCount + 1,
    );
    state = {...state, postId: updated};
  }

  /// Confirm optimistic update (mark as confirmed)
  void confirmUpdate(int postId) {
    final current = state[postId];
    if (current != null && current.isOptimistic) {
      state = {
        ...state,
        postId: current.copyWith(isOptimistic: false),
      };
    }
  }

  /// Revert optimistic update
  void revertUpdate(int postId, PostStateCache previousState) {
    state = {...state, postId: previousState};
  }

  /// Remove post state (cleanup)
  void removePostState(int postId) {
    final updated = Map<int, PostStateCache>.from(state);
    updated.remove(postId);
    state = updated;
  }

  /// Clear all cached states
  void clear() {
    state = {};
  }
}

final postStateCacheProvider =
    StateNotifierProvider<PostStateCacheController, Map<int, PostStateCache>>(
  (ref) => PostStateCacheController(),
);

/// Helper provider to get a specific post's state
final postStateProvider = Provider.family<PostStateCache?, int>(
  (ref, postId) {
    final cache = ref.watch(postStateCacheProvider);
    return cache[postId];
  },
);


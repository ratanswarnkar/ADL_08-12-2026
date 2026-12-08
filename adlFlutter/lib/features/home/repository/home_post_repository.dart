import 'dart:async';
import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/models/api_response.dart';
import 'package:grandMastii/features/home/data/home_post_dao.dart';
import 'package:grandMastii/features/home/models/home_feed_models.dart';
import 'package:grandMastii/features/social_media/providers/post_state_cache_provider.dart';

/// Data classes for update events
class PostUpdateEvent {
  final PostUpdateType type;
  final HomePost? post;
  final int? postId;
  final String tab;

  const PostUpdateEvent({
    required this.type,
    this.post,
    this.postId,
    required this.tab,
  });
}

class FollowUpdateEvent {
  final int userId;
  final bool isFollowing;
  final List<String> affectedTabs;

  const FollowUpdateEvent({
    required this.userId,
    required this.isFollowing,
    required this.affectedTabs,
  });
}

enum PostUpdateType {
  added,
  updated,
  deleted,
  liked,
  commented,
  refreshed,
  cacheUpdate, // For updating post state cache
}

/// Centralized Post Manager - Single Source of Truth
/// All post data flows through this manager to ensure consistency
class HomePostRepository {
  final HomePostDao _dao = HomePostDao();
  final ApiClient _apiClient = ApiClient.instance;

  // Stream controllers for real-time updates
  final StreamController<PostUpdateEvent> _postUpdateController =
      StreamController<PostUpdateEvent>.broadcast();
  final StreamController<FollowUpdateEvent> _followUpdateController =
      StreamController<FollowUpdateEvent>.broadcast();

  // Optimistic updates tracking for rollback
  final Map<int, PostStateCache> _optimisticPostStates = {};

  // Current user ID for filtering
  int? _currentUserId;

  /// Post IDs removed via home:post_deleted (session-wide).
  final Set<int> _deletedPostIds = {};

  /// Set current user ID for personalized data. Pass null on logout.
  void setCurrentUserId(int? userId) {
    _currentUserId = userId;
  }

  Set<int> get deletedPostIds => Set.unmodifiable(_deletedPostIds);

  /// Stream of post updates for UI to listen to
  Stream<PostUpdateEvent> get postUpdates => _postUpdateController.stream;

  /// Stream of follow updates for UI to listen to
  Stream<FollowUpdateEvent> get followUpdates => _followUpdateController.stream;

  /// Get posts for a specific tab - this is the ONLY way UI should access posts
  Future<List<HomePost>> getPostsForTab(
    String tab, {
    int limit = 20,
    int offset = 0,
    bool includeDeleted = false,
  }) async {
    try {
      final posts = await _dao.getPosts(
        tab,
        limit: limit,
        offset: offset,
        includeDeleted: includeDeleted,
      );

      // Apply any pending optimistic updates from cache
      return _applyOptimisticUpdates(posts);
    } catch (e, stackTrace) {
      print('[HomePostRepository] Error getting posts for tab $tab: $e');
      print('[HomePostRepository] Stack trace: $stackTrace');

      // Return empty list on error to prevent crashes
      // UI should handle empty state gracefully
      return [];
    }
  }

  /// Fetch fresh posts from API and update local database
  Future<ApiResponse<HomeFeedTabResponse>> fetchFreshPosts(
    String tab, {
    int page = 1,
    int? viewerUserId,
  }) async {
    try {
      // Emit API request
      await _apiClient.emitHomeFetchTab(
        tab: tab,
        page: page,
        viewerUserId: viewerUserId ?? _currentUserId ?? 0,
      );

      // Return success - actual data will come via socket
      return ApiResponse.success(HomeFeedTabResponse(
        tab: tab,
        page: page,
        posts: [], // Empty initially, socket will populate
      ));
    } catch (e) {
      print('[HomePostRepository] Error fetching fresh posts: $e');
      return ApiResponse.error(
        ApiError.networkError('Failed to fetch posts: ${e.toString()}'),
      );
    }
  }

  /// Handle incoming socket data - this is the ONLY way new data enters the system
  Future<void> handleSocketPostData(String tab, List<HomePost> socketPosts) async {
    try {
      // Merge with existing posts to avoid losing optimistic updates
      final existingPosts = await getPostsForTab(tab, limit: 50, offset: 0);
      final mergedPosts = _mergePostsWithSocketData(existingPosts, socketPosts);

      // Save merged data to database
      await _dao.savePosts(tab, mergedPosts);

      // Update timeline metadata
      await _dao.updateTimelineMeta(tab,
        snapshotId: 'socket_${DateTime.now().millisecondsSinceEpoch}',
        nextCursor: mergedPosts.length >= 20 ? 'next_page' : null,
      );

      // Notify UI of the update
      _postUpdateController.add(PostUpdateEvent(
        type: PostUpdateType.refreshed,
        tab: tab,
      ));

      print('[HomePostRepository] Processed socket data for tab $tab: ${mergedPosts.length} posts');
    } catch (e, stackTrace) {
      print('[HomePostRepository] Error handling socket data for tab $tab: $e');
      print('[HomePostRepository] Stack trace: $stackTrace');

      // Attempt recovery - at least notify UI that something went wrong
      try {
        _postUpdateController.add(PostUpdateEvent(
          type: PostUpdateType.refreshed,
          tab: tab,
        ));
      } catch (notifyError) {
        print('[HomePostRepository] Failed to notify UI of socket error: $notifyError');
      }
    }
  }

  /// Handle post update from socket (new post OR existing post update)
  Future<void> handlePostUpdate(HomePost updatedPost) async {
    final relevantTabs = ['for_you', 'nearby_moment', 'following'];

    for (final tab in relevantTabs) {
      try {
        // Check if post already exists in this tab
        final existingPosts = await getPostsForTab(tab, limit: 1000, offset: 0);
        final existingPostIndex = existingPosts.indexWhere((p) => p.id == updatedPost.id);

        if (existingPostIndex >= 0) {
          // Post exists - update it
          await _dao.savePosts(tab, [updatedPost]); // savePosts does replace on conflict

          // Notify UI of update
          _postUpdateController.add(PostUpdateEvent(
            type: PostUpdateType.updated,
            post: updatedPost,
            tab: tab,
          ));

          print('[HomePostRepository] Updated existing post ${updatedPost.id} in tab $tab');
        } else {
          // Post doesn't exist - add as new
          await _dao.savePosts(tab, [updatedPost]);

          // Notify UI of new post
          _postUpdateController.add(PostUpdateEvent(
            type: PostUpdateType.added,
            post: updatedPost,
            tab: tab,
          ));

          print('[HomePostRepository] Added new post ${updatedPost.id} to tab $tab');
        }
      } catch (e) {
        print('[HomePostRepository] Error handling post update for tab $tab: $e');
      }
    }
  }

  /// Get cached posts from local DB
  Future<List<HomePost>> getCachedPosts(
    String tab, {
    int? limit,
    int? offset,
  }) async {
    return await _dao.getPosts(tab, limit: limit, offset: offset);
  }

  /// Clear old posts to save space
  Future<void> clearOldPosts(String tab, {int keepCount = 100}) async {
    await _dao.clearOldPosts(tab, keepCount: keepCount);
  }

  /// Refresh timeline (force API call)
  Future<ApiResponse<HomeFeedTabResponse>> refreshTimeline(
    String tab, {
    int? viewerUserId,
  }) async {
    return await fetchFreshPosts(tab, page: 1, viewerUserId: viewerUserId);
  }

  /// Preload posts for multiple tabs (useful for tab switching performance)
  Future<void> preloadTabs(List<String> tabs, {int? viewerUserId}) async {
    for (final tab in tabs) {
      // Only preload if we don't have cached data
      final cachedCount = await getPostCount(tab);
      if (cachedCount < 10) {
        await fetchFreshPosts(tab, page: 1, viewerUserId: viewerUserId);
      }
    }
  }

  /// Save posts directly to database (used by socket events)
  Future<void> savePostsToDatabase(String timelineKey, List<HomePost> posts) async {
    await _dao.savePosts(timelineKey, posts);
  }

  /// Update post like status - centralized method
  Future<void> updatePostLike(String tab, int postId, bool isLiked, int likeCount) async {
    await _dao.updatePostLike(postId, isLiked, likeCount);

    // Notify UI of the update
    _postUpdateController.add(PostUpdateEvent(
      type: PostUpdateType.liked,
      postId: postId,
      tab: tab,
    ));
  }

  /// Update post comment count - centralized method
  Future<void> updatePostCommentCount(String tab, int postId, int commentCount) async {
    await _dao.updatePostCommentCount(postId, commentCount);

    // Notify UI of the update
    _postUpdateController.add(PostUpdateEvent(
      type: PostUpdateType.commented,
      postId: postId,
      tab: tab,
    ));
  }

  /// Update follow status for user - optimized to only update relevant tabs
  Future<void> updateUserFollowStatus(int userId, bool isFollowing) async {
    final affectedTabs = ['for_you', 'nearby_moment', 'nearby', 'online', 'following', 'new', 'family'];

    await _dao.updateUserFollowStatus(userId, isFollowing);

    // Notify UI of follow update
    _followUpdateController.add(FollowUpdateEvent(
      userId: userId,
      isFollowing: isFollowing,
      affectedTabs: affectedTabs,
    ));

    print('[HomePostRepository] Updated follow status for user $userId');
  }

  /// Mark post as deleted
  Future<void> markPostAsDeleted(int postId) async {
    _deletedPostIds.add(postId);
    await _dao.markPostAsDeleted(postId);

    // Notify all tabs that this post was deleted
    final tabs = [
      'for_you',
      'nearby_moment',
      'nearby',
      'online',
      'following',
      'new',
      'family',
    ];
    for (final tab in tabs) {
      _postUpdateController.add(PostUpdateEvent(
        type: PostUpdateType.deleted,
        postId: postId,
        tab: tab,
      ));
    }
  }

  /// Apply optimistic like/comment updates to posts
  Future<void> applyOptimisticPostUpdate({
    required String tab,
    required int postId,
    bool? isLiked,
    int? likeCount,
    int? commentCount,
  }) async {
    // Store current state for rollback
    final currentPosts = await getPostsForTab(tab, limit: 100, offset: 0);
    final existingPost = currentPosts.cast<HomePost?>().firstWhere(
      (p) => p?.id == postId,
      orElse: () => null,
    );

    if (existingPost != null) {
      // Store original state
      _optimisticPostStates[postId] = PostStateCache(
        isLiked: existingPost.isLiked,
        likeCount: existingPost.likeCount,
        commentCount: existingPost.commentCount,
      );

      // Apply optimistic update
      final updatedPost = existingPost.copyWith(
        isLiked: isLiked ?? existingPost.isLiked,
        likeCount: likeCount ?? existingPost.likeCount,
        commentCount: commentCount ?? existingPost.commentCount,
      );

      // Update in database
      await updatePostLike(tab, postId, updatedPost.isLiked, updatedPost.likeCount);
      if (commentCount != null) {
        await updatePostCommentCount(tab, postId, commentCount);
      }

      // Notify UI
      _postUpdateController.add(PostUpdateEvent(
        type: PostUpdateType.updated,
        post: updatedPost,
        tab: tab,
      ));
    }
  }

  /// Rollback optimistic update on failure
  Future<void> rollbackOptimisticUpdate(String tab, int postId) async {
    final originalState = _optimisticPostStates[postId];
    if (originalState != null) {
      // Restore original state
      await updatePostLike(tab, postId, originalState.isLiked, originalState.likeCount);
      await updatePostCommentCount(tab, postId, originalState.commentCount);

      // Notify UI
      _postUpdateController.add(PostUpdateEvent(
        type: PostUpdateType.updated,
        postId: postId,
        tab: tab,
      ));

      // Clean up
      _optimisticPostStates.remove(postId);
    }
  }

  /// Confirm optimistic update (remove from rollback tracking)
  void confirmOptimisticUpdate(int postId) {
    _optimisticPostStates.remove(postId);
  }

  /// Helper: Merge socket data with existing posts intelligently
  List<HomePost> _mergePostsWithSocketData(List<HomePost> existing, List<HomePost> socketPosts) {
    final merged = <HomePost>[];
    final socketIds = socketPosts.map((p) => p.id).toSet();

    // Keep existing posts that aren't in socket data (preserve optimistic updates)
    for (final post in existing) {
      if (!socketIds.contains(post.id)) {
        merged.add(post);
      }
    }

    // Add/update with socket posts
    merged.addAll(socketPosts);

    // Sort by creation date (newest first)
    merged.sort((a, b) => (b.createdAt ?? DateTime.now())
        .compareTo(a.createdAt ?? DateTime.now()));

    return merged;
  }

  /// Get post count for a tab
  Future<int> getPostCount(String tab) async {
    return await _dao.getPostCount(tab);
  }

  /// Check if tab has more data
  Future<bool> hasMoreData(String tab) async {
    return await _dao.hasMoreData(tab);
  }

  /// Load more posts for pagination
  Future<List<HomePost>> loadMorePosts(String tab, {int limit = 20, int offset = 0}) async {
    return await getPostsForTab(tab, limit: limit, offset: offset);
  }

  /// Cleanup resources
  void dispose() {
    _postUpdateController.close();
    _followUpdateController.close();
  }

  /// Helper: Apply optimistic updates to posts before returning to UI
  List<HomePost> _applyOptimisticUpdates(List<HomePost> posts) {
    // For now, just return posts as-is
    // In future, we could apply pending optimistic updates from a temporary cache
    return posts;
  }
}

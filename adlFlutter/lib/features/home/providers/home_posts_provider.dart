import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:state_notifier/state_notifier.dart';
import '../../../features/profile/providers/local_user_provider.dart';
import '../../../features/social_media/providers/post_state_cache_provider.dart';
import '../models/home_feed_models.dart';
import '../providers/home_socket_provider.dart';
import '../repository/home_post_repository.dart';

// Enum for frontend filter types
enum PostFilterType {
  online,
  following,
  newest,
}

// Provider for managing frontend filtering
final homePostsFilterProvider = StateNotifierProvider<HomePostsFilterNotifier, PostFilterType>((ref) {
  return HomePostsFilterNotifier();
});

class HomePostsFilterNotifier extends StateNotifier<PostFilterType> {
  HomePostsFilterNotifier() : super(PostFilterType.newest);

  void setFilter(PostFilterType filter) {
    state = filter;
  }

  PostFilterType getFilter() => state;
}

// Provider for HomePostRepository - Single Source of Truth
final homePostRepositoryProvider = Provider<HomePostRepository>((ref) {
  return HomePostRepository();
});

// Provider for repository with user context
final homePostRepositoryWithContextProvider = Provider<HomePostRepository>((ref) {
  final repository = ref.watch(homePostRepositoryProvider);

  // Set current user ID when available
  final userAsync = ref.watch(localUserProvider);
  userAsync.whenData((user) {
    repository.setCurrentUserId(user?.id);
  });

  return repository;
});

// Simplified state class - UI only needs to know about loading and errors
class HomePostsState {
  const HomePostsState({
    required this.posts,
    required this.isLoading,
    required this.hasMore,
    required this.error,
    required this.lastUpdated,
  });

  final List<HomePost> posts;
  final bool isLoading;
  final bool hasMore;
  final String? error;
  final DateTime? lastUpdated;

  HomePostsState copyWith({
    List<HomePost>? posts,
    bool? isLoading,
    bool? hasMore,
    String? error,
    DateTime? lastUpdated,
  }) {
    return HomePostsState(
      posts: posts ?? this.posts,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
      error: error ?? this.error,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  // Initial empty state
  factory HomePostsState.initial() {
    return const HomePostsState(
      posts: [],
      isLoading: false,
      hasMore: true,
      error: null,
      lastUpdated: null,
    );
  }
}

// Simplified Notifier - Only manages UI state, data comes from repository
class HomeTabPostsNotifier extends StateNotifier<HomePostsState> {
  HomeTabPostsNotifier(
    this._ref,
    this._repository,
    this._tab,
  ) : super(HomePostsState.initial()) {
    // Listen to repository updates for this tab
    _postSubscription = _repository.postUpdates
        .where((event) => event.tab == _tab)
        .listen((event) {
          _handlePostUpdate(event);
        });

    // Also listen to follow updates that might affect this tab
    _followSubscription = _repository.followUpdates
        .where((event) => event.affectedTabs.contains(_tab))
        .listen((event) {
          // Update follow status for all posts by this user, don't refresh everything
          _updateFollowStatusForUser(event.userId, event.isFollowing);
        });
  }

  final Ref _ref;
  final HomePostRepository _repository;
  final String _tab;
  StreamSubscription<PostUpdateEvent>? _postSubscription;
  StreamSubscription<FollowUpdateEvent>? _followSubscription;

  static const int _batchSize = 10;
  bool _isLoadingMore = false;

  // Load initial batch of posts
  Future<void> loadInitialBatch() async {
    if (state.isLoading || state.posts.isNotEmpty) return;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final posts = await _repository.getPostsForTab(_tab, limit: _batchSize, offset: 0);
      final totalCount = await _repository.getPostCount(_tab);
      final hasMore = posts.length < totalCount;

      state = state.copyWith(
        posts: posts,
        isLoading: false,
        hasMore: hasMore,
        lastUpdated: DateTime.now(),
      );
    } catch (e, stackTrace) {
      print('[HomeTabPostsNotifier] Error loading initial batch for tab $_tab: $e');
      print('[HomeTabPostsNotifier] Stack trace: $stackTrace');

      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load posts. Please try again.',
      );
    }
  }

  // Refresh posts - just reload from repository (which has latest data)
  Future<void> refresh() async {
    if (state.isLoading) return;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final posts = await _repository.getPostsForTab(_tab, limit: _batchSize, offset: 0);
      final hasMore = await _repository.hasMoreData(_tab);

      state = state.copyWith(
        posts: posts,
        isLoading: false,
        hasMore: hasMore,
        error: null,
        lastUpdated: DateTime.now(),
      );
    } catch (e, stackTrace) {
      print('[HomeTabPostsNotifier] Error refreshing posts for tab $_tab: $e');
      print('[HomeTabPostsNotifier] Stack trace: $stackTrace');

      state = state.copyWith(
        isLoading: false,
        error: 'Failed to refresh posts. Please try again.',
      );
    }
  }

  // Load more posts for pagination
  Future<void> loadMore() async {
    if (!state.hasMore || _isLoadingMore || state.isLoading) return;

    _isLoadingMore = true;

    try {
      final currentCount = state.posts.length;
      final newPosts = await _repository.loadMorePosts(
        _tab,
        limit: _batchSize,
        offset: currentCount,
      );

      if (newPosts.isNotEmpty) {
        final hasMore = await _repository.hasMoreData(_tab);
        state = state.copyWith(
          posts: [...state.posts, ...newPosts],
          hasMore: hasMore,
          lastUpdated: DateTime.now(),
        );
      } else {
        state = state.copyWith(hasMore: false);
      }
    } catch (e) {
      print('Error loading more posts for $_tab: $e');
      state = state.copyWith(hasMore: false);
    } finally {
      _isLoadingMore = false;
    }
  }

  // Update follow status for all posts by a specific user
  void _updateFollowStatusForUser(int userId, bool isFollowing) {
    final updatedPosts = state.posts.map((post) {
      if (post.userId == userId) {
        return post.copyWith(isFollowing: isFollowing);
      }
      return post;
    }).toList();

    state = state.copyWith(
      posts: updatedPosts,
      lastUpdated: DateTime.now(),
    );
  }

  // Handle real-time updates from repository
  void _handlePostUpdate(PostUpdateEvent event) {
    switch (event.type) {
      case PostUpdateType.added:
        if (event.post != null && !state.posts.any((p) => p.id == event.post!.id)) {
          state = state.copyWith(
            posts: [event.post!, ...state.posts],
            lastUpdated: DateTime.now(),
          );
        }
        break;

      case PostUpdateType.updated:
        if (event.post != null) {
          final updatedPosts = state.posts.map((post) {
            return post.id == event.post!.id ? event.post! : post;
          }).toList();
          state = state.copyWith(
            posts: updatedPosts,
            lastUpdated: DateTime.now(),
          );

          // Update post state cache with fresh server data
          final cacheController = _ref.read(postStateCacheProvider.notifier);
          cacheController.updatePostState(
            postId: event.post!.id,
            isLiked: event.post!.isLiked,
            likeCount: event.post!.likeCount,
            commentCount: event.post!.commentCount,
            isOptimistic: false, // Server data is authoritative
          );
        }
        break;

      case PostUpdateType.deleted:
        if (event.postId != null) {
          final filteredPosts = state.posts.where((post) => post.id != event.postId).toList();
          state = state.copyWith(
            posts: filteredPosts,
            lastUpdated: DateTime.now(),
          );
        }
        break;

      case PostUpdateType.refreshed:
        // Repository has new data, refresh our local state
        refresh();
        break;

      default:
        // For like/comment updates, the posts will be updated via repository
        break;
    }
  }

  @override
  void dispose() {
    _postSubscription?.cancel();
    _followSubscription?.cancel();
    super.dispose();
  }

  // Apply frontend filter to posts
  List<HomePost> _applyFilter(List<HomePost> posts, PostFilterType filter) {
    switch (filter) {
      case PostFilterType.online:
        // Filter posts from users who are currently online
        // Get online users from the socket state
        final socketState = _ref.read(homeSocketControllerProvider);
        final onlineUserIds = socketState.activeUsers.map((user) => user.id).toSet();

        return posts.where((post) => onlineUserIds.contains(post.userId)).toList();

      case PostFilterType.following:
        // Filter posts from users that the current user is following
        return posts.where((post) => post.isFollowing == true).toList();

      case PostFilterType.newest:
        // Return posts sorted by newest first (this is the default behavior)
        final sortedPosts = List<HomePost>.from(posts);
        sortedPosts.sort((a, b) => (b.createdAt ?? DateTime.now())
            .compareTo(a.createdAt ?? DateTime.now()));
        return sortedPosts;
    }
  }

  // Get filtered posts
  List<HomePost> getFilteredPosts(PostFilterType filter) {
    return _applyFilter(state.posts, filter);
  }

  // Get current post count
  Future<int> getPostCount() async {
    return await _repository.getPostCount(_tab);
  }
}

// Provider for posts of a specific tab - Simplified to use centralized repository
final homeTabPostsProvider = StateNotifierProvider.family<HomeTabPostsNotifier, HomePostsState, String>(
  (ref, tab) {
    final repository = ref.watch(homePostRepositoryWithContextProvider);

    return HomeTabPostsNotifier(ref, repository, tab);
  },
);


final homeAllTabsPostsProvider = Provider<Map<String, HomePostsState>>((ref) {
  const tabs = ['for_you', 'nearby_moment', 'nearby', 'online', 'following', 'new', 'family'];

  final tabStates = <String, HomePostsState>{};
  for (final tab in tabs) {
    final state = ref.watch(homeTabPostsProvider(tab));
    tabStates[tab] = state;
  }

  return tabStates;
});

// Provider for filtered posts based on current tab and filter
final homeFilteredPostsProvider = Provider.family<List<HomePost>, String>((ref, tab) {
  final currentFilter = ref.watch(homePostsFilterProvider);

  // Get the notifier to access filtering method
  final notifier = ref.read(homeTabPostsProvider(tab).notifier);

  return notifier.getFilteredPosts(currentFilter);
});

// Provider for refreshing all tabs
final refreshAllTabsProvider = FutureProvider.family<void, int?>((ref, viewerUserId) async {
  const tabs = ['for_you', 'nearby_moment', 'nearby', 'online', 'following', 'new', 'family'];

  final refreshFutures = tabs.map((tab) async {
    final notifier = ref.read(homeTabPostsProvider(tab).notifier);
    return notifier.refresh();
  }).toList();

  await Future.wait(refreshFutures);
});

// Provider for preloading tabs
final preloadTabsProvider = FutureProvider.family<void, int?>((ref, viewerUserId) async {
  final repository = ref.read(homePostRepositoryProvider);
  const tabs = ['for_you', 'nearby_moment', 'nearby', 'online', 'following', 'new', 'family'];

  await repository.preloadTabs(tabs, viewerUserId: viewerUserId);
});

class DeletedPostIdsNotifier extends StateNotifier<Set<int>> {
  DeletedPostIdsNotifier(HomePostRepository repository)
      : super(Set<int>.from(repository.deletedPostIds)) {
    _subscription = repository.postUpdates.listen((event) {
      if (event.type == PostUpdateType.deleted && event.postId != null) {
        if (!mounted || state.contains(event.postId)) return;
        state = {...state, event.postId!};
      }
    });
  }

  StreamSubscription<PostUpdateEvent>? _subscription;

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

final deletedPostIdsProvider =
    StateNotifierProvider<DeletedPostIdsNotifier, Set<int>>((ref) {
  final repository = ref.watch(homePostRepositoryProvider);
  return DeletedPostIdsNotifier(repository);
});

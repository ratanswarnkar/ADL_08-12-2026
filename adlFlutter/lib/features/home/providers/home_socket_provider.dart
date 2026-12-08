import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:state_notifier/state_notifier.dart';

import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/features/home/models/home_feed_models.dart';
import 'package:grandMastii/features/home/providers/home_socket_state.dart';
import 'package:grandMastii/features/home/providers/home_posts_provider.dart';
import 'package:grandMastii/features/home/repository/home_post_repository.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';

// Stream provider for new post notifications
final newPostStreamProvider = StreamProvider<HomePost>((ref) {
  final socketController = ref.watch(homeSocketControllerProvider.notifier);
  return socketController.newPostStream;
});

final homeSocketControllerProvider =
    StateNotifierProvider<HomeSocketController, HomeSocketState>((ref) {
      final homePostRepository = ref.watch(homePostRepositoryProvider);
      final controller = HomeSocketController(
        apiClient: ApiClient.instance,
        homePostRepository: homePostRepository,
      );

      // ref.onDispose(() {
      //   controller.disconnect();
      // });

      final userAsync = ref.watch(localUserProvider);
      userAsync.whenData((user) {
        controller.updateUserId(user?.id);
      });

      return controller;
    });

class HomeSocketController extends StateNotifier<HomeSocketState> {
  HomeSocketController({
    required ApiClient apiClient,
    required HomePostRepository homePostRepository,
  }) : _apiClient = apiClient,
       _homePostRepository = homePostRepository,
       super(const HomeSocketState()) {
    // Forward repository's new post stream to maintain compatibility
    _newPostStreamSubscription = _homePostRepository.postUpdates
        .where((event) => event.type == PostUpdateType.added)
        .listen((event) {
          if (event.post != null && !_newPostController.isClosed) {
            _newPostController.add(event.post!);
          }
        });
  }

  final ApiClient _apiClient;
  final HomePostRepository _homePostRepository;
  final StreamController<HomePost> _newPostController =
      StreamController<HomePost>.broadcast();
  StreamSubscription<PostUpdateEvent>? _newPostStreamSubscription;
  int? _userId;

  Stream<HomePost> get newPostStream => _newPostController.stream;
  bool _listenerAttached = false;
  bool _activeUsersListenerAttached = false;
  bool _newPostListenerAttached = false;
  bool _postDeletedListenerAttached = false;
  Future<void>? _connectFuture;
  void Function(dynamic)? _tabDataHandler;
  void Function(dynamic)? _activeUsersHandler;
  void Function(dynamic)? _newPostHandler;
  void Function(dynamic)? _postDeletedHandler;
  bool _pendingInitialFetch = false;
  String _initialTab = HomeSocketState.defaultTab;
  int _initialPage = 1;

  void updateUserId(int? userId) {
    if (_userId == userId) {
      print("userId is the same $userId");
      return;
    }
    _userId = userId;
    if (userId == null) return;

    // Check if disposed before proceeding
    if (!mounted) return;

    if (state.status == HomeSocketConnectionStatus.connected) {
      _apiClient.emitHomeSubscribe(userId: userId);
      if (_pendingInitialFetch) {
        unawaited(
          initialize(tab: _initialTab, page: _initialPage, force: true),
        );
      }
    } else {
      _pendingInitialFetch = true;
      unawaited(initialize(tab: _initialTab, page: _initialPage, force: true));
    }
  }

  Future<void> initialize({
    String tab = HomeSocketState.defaultTab,
    int page = 1,
    bool force = false,
  }) async {
    _initialTab = tab;
    _initialPage = page;

    if (_userId == null) {
      _pendingInitialFetch = true;
      return;
    }

    // If socket is already connected and we have data, don't re-fetch unless forced
    if (!force &&
        state.status == HomeSocketConnectionStatus.connected &&
        state.tabPayloads[tab]?.posts.isNotEmpty == true) {
      _attachPostDeletedListener();
      return;
    }

    _pendingInitialFetch = false;
    await connectAndSubscribe();

    // Only fetch if we don't have data for this tab, or if forced
    if (force || state.tabPayloads[tab]?.posts.isEmpty != false) {
      await fetchTab(tab: tab, page: page);
    }
  }

  Future<void> connectAndSubscribe({bool forceNewConnection = false}) async {
    if (_userId == null) {
      return;
    }

    if (!forceNewConnection &&
        state.status == HomeSocketConnectionStatus.connected) {
      _attachPostDeletedListener();
      return;
    }
    if (_connectFuture != null) {
      await _connectFuture;
      return;
    }

    // Check if disposed before proceeding
    if (!mounted) return;

    state = state.copyWith(
      status: HomeSocketConnectionStatus.connecting,
      lastError: null,
    );

    _connectFuture = _apiClient
        .connectSocket()
        .then((_) {
          // Check if disposed before continuing
          if (!mounted) return;

          _attachTabDataListener();
          _attachActiveUsersListener();
          _attachNewPostListener();
          _attachPostDeletedListener();
          _apiClient.emitHomeSubscribe(userId: _userId);
          if (_pendingInitialFetch) {
            _pendingInitialFetch = false;
            unawaited(fetchTab(tab: _initialTab, page: _initialPage));
          }
          unawaited(_emitActiveUsersRequest());
          state = state.copyWith(status: HomeSocketConnectionStatus.connected);
        })
        .catchError((error, stackTrace) {
          // Check if disposed before updating state
          if (!mounted) return;

          state = state.copyWith(
            status: HomeSocketConnectionStatus.error,
            lastError: error.toString(),
          );
        })
        .whenComplete(() {
          _connectFuture = null;
        });

    await _connectFuture;
  }

  Future<void> fetchTab({
    required String tab,
    int page = 1,
    int? viewerUserId,
  }) async {
    // Check if disposed before proceeding
    if (!mounted) return;

    final userId = viewerUserId ?? _userId;
    if (userId == null) {
      state = state.copyWith(lastError: 'Missing viewer user id for tab fetch');
      return;
    }

    await connectAndSubscribe();

    // Check if disposed before updating state
    if (!mounted) return;

    state = state.copyWith(activeTab: tab, activePage: page, lastError: null);

    try {
      await _apiClient.emitHomeFetchTab(
        tab: tab,
        page: page,
        viewerUserId: userId,
      );
    } catch (error) {
      // Check if disposed before updating state
      if (!mounted) return;

      state = state.copyWith(isFetching: false, lastError: error.toString());
    }
  }

  Future<void> refreshActiveUsers() async {
    await connectAndSubscribe();
    await _emitActiveUsersRequest();
  }

  void _attachTabDataListener() {
    if (_listenerAttached) return;
    _tabDataHandler = (dynamic payload) {
      // Check if disposed before processing
      if (!mounted) return;

      Map<String, dynamic>? raw;
      if (payload is Map<String, dynamic>) {
        raw = payload;
      } else if (payload is Map) {
        raw = payload.map((key, value) => MapEntry(key.toString(), value));
      }

      if (raw == null || raw.isEmpty) return;

      final response = HomeFeedTabResponse.fromJson(raw);
      final resolvedTab = response.tab.isNotEmpty
          ? response.tab
          : (state.activeTab ?? HomeSocketState.defaultTab);

      // Route socket data through centralized repository - this is the ONLY way data enters the system
      _homePostRepository.handleSocketPostData(resolvedTab, response.posts);

      // Check if disposed before updating state
      if (!mounted) return;

      state = state.copyWith(
        isFetching: false,
        lastError: null,
        lastUpdatedAt: DateTime.now(),
      );
    };

    _apiClient.onHomeTabData(_tabDataHandler!, replaceExisting: true);
    _listenerAttached = true;
  }

  void _attachActiveUsersListener() {
    if (_activeUsersListenerAttached) return;
    _activeUsersHandler = (dynamic payload) {
      // Check if disposed before processing
      if (!mounted) return;

      if (payload is! Map) return;
      final response = HomeActiveUsersResponse.fromJson(
        Map<String, dynamic>.from(payload),
      );

      state = state.copyWith(
        activeUserCount: response.userCount,
        activeUsers: response.userList,
        isFetchingActiveUsers: false,
        activeUsersError: null,
      );
    };

    _apiClient.onHomeActiveUsers(_activeUsersHandler!, replaceExisting: true);
    _activeUsersListenerAttached = true;
  }

  void _attachNewPostListener() {
    if (_newPostListenerAttached) return;
    _newPostHandler = (dynamic payload) async {
      Map<String, dynamic>? raw;
      if (payload is Map<String, dynamic>) {
        raw = payload;
      } else if (payload is Map) {
        raw = payload.map((key, value) => MapEntry(key.toString(), value));
      }

      if (raw == null || raw.isEmpty) return;

      try {
        // Extract the "post" object from the payload
        final postData = raw['post'];
        if (postData == null || postData is! Map) {
          print('Error: new_post payload missing "post" key');
          return;
        }

        // Convert Map to Map<String, dynamic>
        Map<String, dynamic> postMap;
        if (postData is Map<String, dynamic>) {
          postMap = postData;
        } else {
          postMap = postData.map(
            (key, value) => MapEntry(key.toString(), value),
          );
        }

        // Transform "userDetail" to "user" to match HomePost.fromJson expectations
        if (postMap.containsKey('userDetail')) {
          postMap['user'] = postMap['userDetail'];
          postMap.remove('userDetail');
        }

        final updatedPost = HomePost.fromJson(postMap);

        // Route post update through centralized repository - handles both new and existing posts
        await _homePostRepository.handlePostUpdate(updatedPost);

        // Repository will handle all UI updates through its streams
      } catch (error) {
        // Log error but don't crash
        print('Error parsing new post: $error');
      }
    };

    _apiClient.onHomeNewPost(_newPostHandler!, replaceExisting: true);
    _newPostListenerAttached = true;
  }

  void _attachPostDeletedListener() {
    if (_postDeletedListenerAttached) return;
    _postDeletedHandler = (dynamic payload) async {
      Map<String, dynamic>? raw;
      if (payload is Map<String, dynamic>) {
        raw = payload;
      } else if (payload is Map) {
        raw = payload.map((key, value) => MapEntry(key.toString(), value));
      }

      if (raw == null || raw.isEmpty) return;

      final rawId = raw['post_id'] ?? raw['postId'];
      final postId = rawId is int
          ? rawId
          : (rawId is num
                ? rawId.toInt()
                : int.tryParse(rawId?.toString() ?? ''));
      if (postId == null) return;

      try {
        await _homePostRepository.markPostAsDeleted(postId);
      } catch (error) {
        print('Error handling post_deleted: $error');
      }
    };

    _apiClient.onHomePostDeleted(_postDeletedHandler!, replaceExisting: true);
    _postDeletedListenerAttached = true;
  }

  Future<void> _emitActiveUsersRequest() async {
    // Check if disposed before proceeding
    if (!mounted) return;

    state = state.copyWith(activeUsersError: null);
    try {
      await _apiClient.emitHomeGetActiveUsers();
    } catch (error) {
      // Check if disposed before updating state
      if (!mounted) return;

      state = state.copyWith(
        isFetchingActiveUsers: false,
        activeUsersError: error.toString(),
      );
    }
  }

  Future<void> disconnect() async {
    _apiClient.offHomeTabData(_tabDataHandler);
    _listenerAttached = false;
    _tabDataHandler = null;
    _apiClient.offHomeActiveUsers(_activeUsersHandler);
    _activeUsersListenerAttached = false;
    _activeUsersHandler = null;
    _apiClient.offHomeNewPost(_newPostHandler);
    _newPostListenerAttached = false;
    _newPostHandler = null;
    _apiClient.offHomePostDeleted(_postDeletedHandler);
    _postDeletedListenerAttached = false;
    _postDeletedHandler = null;
    _apiClient.disconnectSocket();
    print("qwertyuiop;${_apiClient.disconnectSocket}");

    // Delay state update to avoid modifying provider during widget tree building
    Future(() {
      if (mounted) {
        state = state.copyWith(
          status: HomeSocketConnectionStatus.disconnected,
          isFetching: false,
        );
      }
    });
  }

  @override
  void dispose() {
    _apiClient.offHomeTabData(_tabDataHandler);
    _tabDataHandler = null;
    _apiClient.offHomeActiveUsers(_activeUsersHandler);
    _activeUsersHandler = null;
    _apiClient.offHomeNewPost(_newPostHandler);
    _newPostHandler = null;
    _apiClient.offHomePostDeleted(_postDeletedHandler);
    _postDeletedHandler = null;
    _newPostController.close();
    _newPostStreamSubscription?.cancel();
    super.dispose();
  }
}

import '../models/home_feed_models.dart';

enum HomeSocketConnectionStatus {
  disconnected,
  connecting,
  connected,
  error,
}

class HomeSocketState {
  const HomeSocketState({
    this.status = HomeSocketConnectionStatus.disconnected,
    this.tabPayloads = const {},
    this.activeTab,
    this.activePage = 1,
    this.isFetching = false,
    this.activeUserCount,
    this.activeUsers = const [],
    this.isFetchingActiveUsers = false,
    this.activeUsersError,
    this.lastError,
    this.lastUpdatedAt,
  });

  static const String defaultTab = 'for_you';

  final HomeSocketConnectionStatus status;
  final Map<String, HomeFeedTabResponse> tabPayloads;
  final String? activeTab;
  final int activePage;
  final bool isFetching;
  final int? activeUserCount;
  final List<HomeActiveUser> activeUsers;
  final bool isFetchingActiveUsers;
  final String? activeUsersError;
  final String? lastError;
  final DateTime? lastUpdatedAt;

  HomeSocketState copyWith({
    HomeSocketConnectionStatus? status,
    Map<String, HomeFeedTabResponse>? tabPayloads,
    String? activeTab,
    int? activePage,
    bool? isFetching,
    int? activeUserCount,
    List<HomeActiveUser>? activeUsers,
    bool? isFetchingActiveUsers,
    String? activeUsersError,
    String? lastError,
    DateTime? lastUpdatedAt,
  }) {
    return HomeSocketState(
      status: status ?? this.status,
      tabPayloads: tabPayloads ?? this.tabPayloads,
      activeTab: activeTab ?? this.activeTab,
      activePage: activePage ?? this.activePage,
      isFetching: isFetching ?? this.isFetching,
      activeUserCount: activeUserCount ?? this.activeUserCount,
      activeUsers: activeUsers ?? this.activeUsers,
      isFetchingActiveUsers:
          isFetchingActiveUsers ?? this.isFetchingActiveUsers,
      activeUsersError: activeUsersError,
      lastError: lastError,
      lastUpdatedAt: lastUpdatedAt ?? this.lastUpdatedAt,
    );
  }
}


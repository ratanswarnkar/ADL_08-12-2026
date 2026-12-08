import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../providers/local_user_provider.dart';
import '../../social_media/repository/social_media_repository.dart';
import '../models/follower_user.dart';
import '../models/visitor_user.dart';
import '../repository/profile_repository.dart';
/// State for a single user's followers/following data
class FollowersFollowingState {
  List<FollowerUser> followers = [];
  List<FollowerUser> followings = [];
  List<FollowerUser> friends = [];
  List<VisitorUser> visitors = [];
  bool isLoading = false;
  bool isLoaded = false;
  String? error;

  FollowersFollowingState({
    this.followers = const [],
    this.followings = const [],
    this.friends = const [],
    this.visitors = const [],
    this.isLoading = false,
    this.isLoaded = false,
    this.error,
  });
}


/// Provider for managing followers/following state
/// Ensures reliable data fetching and state management across different users
class FollowersFollowingProvider extends ChangeNotifier {
  final ProfileRepository _profileRepository;
  final SocialMediaRepository _socialMediaRepository;
  final Ref ref;

  // State for different users to handle nested user scenarios
  final Map<int, FollowersFollowingState> _userStates = {};

  FollowersFollowingProvider(this._profileRepository, this._socialMediaRepository, this.ref);

  /// Get the state for a specific user
  FollowersFollowingState _getUserState(int userId) {
    return _userStates[userId] ??= FollowersFollowingState();
  }

  /// Get followers for a user
  List<FollowerUser> getFollowers(int userId) {
    return _getUserState(userId).followers;
  }

  /// Get followings for a user
  List<FollowerUser> getFollowings(int userId) {
    return _getUserState(userId).followings;
  }

  /// Get friends for a user
  List<FollowerUser> getFriends(int userId) {
    return _getUserState(userId).friends;
  }

  /// Get visitors for a user
  List<VisitorUser> getVisitors(int userId) {
    return _getUserState(userId).visitors;
  }

  /// Check if data is loading for a user
  bool isLoading(int userId) {
    return _getUserState(userId).isLoading;
  }

  /// Check if there's an error for a user
  String? getError(int userId) {
    return _getUserState(userId).error;
  }

  /// Check if data has been loaded for a user
  bool isLoaded(int userId) {
    return _getUserState(userId).isLoaded;
  }

  /// Fetch followers and following data for a user
  /// This method ensures reliable fetching across different and nested users
  Future<void> fetchFollowersFollowing(int userId) async {
    final userState = _getUserState(userId);

    // Prevent multiple simultaneous fetches for the same user
    if (userState.isLoading) {
      debugPrint('[FollowersFollowingProvider] Already loading for user $userId');
      return;
    }

    userState.isLoading = true;
    userState.error = null;
    notifyListeners();

    try {
      final response = await _profileRepository.fetchFollowersFollowing(userId);

      if (response.isSuccess && response.data != null) {
        userState.followers = response.data!.followers;
        userState.followings = response.data!.followings;
        userState.friends = response.data!.friends;
        userState.visitors = response.data!.visitors;
        userState.isLoaded = true;
        userState.error = null;
        debugPrint('[FollowersFollowingProvider] Successfully loaded data for user $userId: ${userState.followers.length} followers, ${userState.followings.length} followings, ${userState.friends.length} friends');
      } else {
        userState.error = response.error?.message ?? 'Failed to load followers/following data';
        debugPrint('[FollowersFollowingProvider] Failed to load data for user $userId: ${userState.error}');
      }
    } catch (e) {
      userState.error = 'Unexpected error: ${e.toString()}';
      debugPrint('[FollowersFollowingProvider] Exception loading data for user $userId: $e');
    } finally {
      userState.isLoading = false;
      notifyListeners();
    }
  }

  /// Refresh data for a user (force fetch, ignore cache)
  Future<void> refreshFollowersFollowing(int userId) async {
    // Clear cache for this user
    _profileRepository.clearFollowersFollowingCache(userId);

    // Reset local state
    final userState = _getUserState(userId);
    userState.isLoaded = false;

    // Fetch fresh data
    await fetchFollowersFollowing(userId);
  }

  /// Clear data for a specific user
  void clearUserData(int userId) {
    _userStates.remove(userId);
    notifyListeners();
  }

  /// Clear all cached data
  void clearAllData() {
    _userStates.clear();
    _profileRepository.clearAllFollowersFollowingCache();
    notifyListeners();
  }

  /// Get follower count for a user
  int getFollowerCount(int userId) {
    return getFollowers(userId).length;
  }

  /// Get following count for a user
  int getFollowingCount(int userId) {
    return getFollowings(userId).length;
  }

  /// Get friends count for a user
  int getFriendsCount(int userId) {
    return getFriends(userId).length;
  }

  /// Check if current user is following a specific user
  /// This requires the current user's following list to be loaded
  bool isCurrentUserFollowing(int currentUserId, int targetUserId) {
    final followings = getFollowings(currentUserId);
    return followings.any((user) => user.id == targetUserId);
  }

  /// Check if a specific user is followed by current user
  bool isUserFollowedBy(int targetUserId, int currentUserId) {
    return isCurrentUserFollowing(currentUserId, targetUserId);
  }

  /// Follow a user
  Future<bool> followUser(int currentUserId, int targetUserId) async {
    try {
      final response = await _socialMediaRepository.followUser(
        userId: currentUserId,
        followerId: targetUserId,
      );

      if (response.isSuccess) {
        // Update local following status
        _updateFollowStatus(currentUserId, targetUserId, true);
        // Refresh followers/following data after successful follow
        await _refreshFollowersFollowingData(currentUserId);
        // Refresh current user's profile to update follower/following counts
        await _refreshCurrentUserProfile(currentUserId);
        debugPrint('[FollowersFollowingProvider] Successfully followed user $targetUserId');
        return true;
      } else {
        debugPrint('[FollowersFollowingProvider] Failed to follow user $targetUserId: ${response.error?.message}');
        return false;
      }
    } catch (e) {
      debugPrint('[FollowersFollowingProvider] Error following user $targetUserId: $e');
      return false;
    }
  }

  /// Unfollow a user
  Future<bool> unfollowUser(int currentUserId, int targetUserId) async {
    try {
      final response = await _socialMediaRepository.unfollowUser(
        userId: currentUserId,
        followerId: targetUserId,
      );

      if (response.isSuccess) {
        // Update local following status
        _updateFollowStatus(currentUserId, targetUserId, false);
        // Refresh followers/following data after successful unfollow
        await _refreshFollowersFollowingData(currentUserId);
        // Refresh current user's profile to update follower/following counts
        await _refreshCurrentUserProfile(currentUserId);
        debugPrint('[FollowersFollowingProvider] Successfully unfollowed user $targetUserId');
        return true;
      } else {
        debugPrint('[FollowersFollowingProvider] Failed to unfollow user $targetUserId: ${response.error?.message}');
        return false;
      }
    } catch (e) {
      debugPrint('[FollowersFollowingProvider] Error unfollowing user $targetUserId: $e');
      return false;
    }
  }

  /// Toggle follow status for a user (follow if not following, unfollow if following)
  Future<void> toggleFollow(int targetUserId) async {
    final currentUserId = _getCurrentUserId();
    if (currentUserId == null) return;

    final isCurrentlyFollowing = isCurrentUserFollowing(currentUserId, targetUserId);

    if (isCurrentlyFollowing) {
      await unfollowUser(currentUserId, targetUserId);
    } else {
      await followUser(currentUserId, targetUserId);
    }
  }

  /// Get current user ID (helper method)
  int? _getCurrentUserId() {
    try {
      final userAsync = ref.read(localUserProvider);
      return userAsync.value?.id;
    } catch (e) {
      debugPrint('[FollowersFollowingProvider] Error getting current user ID: $e');
      return null;
    }
  }

  /// Update follow status in local data (used for optimistic updates)
  void _updateFollowStatus(int currentUserId, int targetUserId, bool isFollowing) {
    // Update following list for current user
    final currentUserState = _getUserState(currentUserId);
    final followings = List<FollowerUser>.from(currentUserState.followings);

    if (isFollowing) {
      // Add to following list if not already there
      if (!followings.any((user) => user.id == targetUserId)) {
        // Note: We don't have full user data here, so we'll need to refresh the data
        // This is a simplified implementation - in practice you'd want to add the user data
        debugPrint('[FollowersFollowingProvider] Follow status updated locally, refresh needed for complete data');
      }
    } else {
      // Remove from following list
      followings.removeWhere((user) => user.id == targetUserId);
      currentUserState.followings = followings;
      notifyListeners();
    }
  }

  /// Refresh followers/following data for a user (clears cache and fetches fresh data)
  Future<void> _refreshFollowersFollowingData(int userId) async {
    try {
      debugPrint('[FollowersFollowingProvider] Refreshing followers/following data for user $userId');

      // Clear ProfileRepository cache so we get fresh data (updated friends list after follow back)
      _profileRepository.clearFollowersFollowingCache(userId);

      // Clear provider state for this user
      _userStates.remove(userId);

      // Fetch fresh data from API
      await fetchFollowersFollowing(userId);

      debugPrint('[FollowersFollowingProvider] Successfully refreshed data for user $userId');
    } catch (e) {
      debugPrint('[FollowersFollowingProvider] Error refreshing data for user $userId: $e');
    }
  }

  /// Force refresh data for a user (public method for manual refresh)
  Future<void> forceRefreshData(int userId) async {
    await _refreshFollowersFollowingData(userId);
  }

  /// Refresh current user's profile data to update follower/following counts
  Future<void> _refreshCurrentUserProfile(int currentUserId) async {
    try {
      debugPrint('[FollowersFollowingProvider] Refreshing current user profile for user $currentUserId');

      // Use ProfileRepository to fetch and save profile data
      final response = await _profileRepository.fetchAndSaveProfile(currentUserId, currentUserId);

      if (response.isSuccess) {
        debugPrint('[FollowersFollowingProvider] Successfully refreshed profile data for user $currentUserId');
      } else {
        debugPrint('[FollowersFollowingProvider] Failed to refresh profile data for user $currentUserId: ${response.error?.message}');
      }
    } catch (e) {
      debugPrint('[FollowersFollowingProvider] Error refreshing profile data for user $currentUserId: $e');
    }
  }
}

/// Riverpod provider for FollowersFollowingProvider
final followersFollowingProvider = ChangeNotifierProvider<FollowersFollowingProvider>((ref) {
  final profileRepository = ref.watch(profileRepositoryProvider);
  final socialMediaRepository = ref.watch(socialMediaRepositoryProvider);
  return FollowersFollowingProvider(profileRepository, socialMediaRepository, ref);
});

/// Provider for ProfileRepository
final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository();
});

/// Provider for SocialMediaRepository
final socialMediaRepositoryProvider = Provider<SocialMediaRepository>((ref) {
  return SocialMediaRepository();
});

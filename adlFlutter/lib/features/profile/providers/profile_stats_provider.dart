import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/core/api/services/subscription_manager.dart';
import 'package:grandMastii/features/auth/providers/auth_provider.dart';
import 'package:grandMastii/features/auth/data_source/auth_local_data_source.dart';
import 'package:grandMastii/features/profile/repository/profile_repository.dart';

/// Provider that fetches profile stats (followers, following) from API
final profileStatsProvider = FutureProvider<Map<String, int>>((ref) async {
  // Watch auth state - only fetch if authenticated
  final authState = ref.watch(authControllerProvider);

  if (!authState.isAuthenticated) {
    print('[profileStatsProvider] User not authenticated, returning 0,0');
    return {'followers': 0, 'following': 0};
  }

  // Get current user ID
  final dataSource = AuthLocalDataSource();
  final user = await dataSource.getCurrentUser();

  if (user == null) {
    print('[profileStatsProvider] No user found in local database, returning 0,0');
    return {'followers': 0, 'following': 0};
  }

  print('[profileStatsProvider] Fetching profile stats for user ${user.id}');

  // Fetch profile from API to get latest stats
  final profileRepository = ProfileRepository();
  final response = await profileRepository.fetchAndSaveProfile(user.id, user.id);

  if (response.isSuccess && response.data != null) {
    final profile = response.data!;

    print('[profileStatsProvider] Profile stats fetched successfully: followers=${profile.followers}, following=${profile.following}');

    // Sync follower subscriptions in background (don't await to avoid blocking)
    try {
      // Extract following user IDs from profile posts or following data
      // For now, we'll need to implement this based on your profile structure
      // This is a placeholder - implement based on your actual profile data structure
      print('[profileStatsProvider] Profile fetched successfully - implement follower sync here');
    } catch (e) {
      print('[profileStatsProvider] Failed to sync follower subscriptions: $e');
    }

    return {
      'followers': profile.followers,
      'following': profile.following,
    };
  }

  print('[profileStatsProvider] Failed to fetch profile stats, returning 0,0');
  return {'followers': 0, 'following': 0};
});


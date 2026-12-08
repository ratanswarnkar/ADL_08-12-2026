import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/features/auth/providers/auth_provider.dart';
import 'package:grandMastii/features/auth/data_source/auth_local_data_source.dart';
import '../repository/user_level_repository.dart';
import '../models/user_level_response.dart';

// Re-export models for convenience
export '../models/user_level_response.dart';

/// Provider that fetches user level data from API
final userLevelProvider = FutureProvider<UserLevelResponse?>((ref) async {
  // Watch auth state - only fetch if authenticated
  final authState = ref.watch(authControllerProvider);

  if (!authState.isAuthenticated) {
    print('[userLevelProvider] User not authenticated, returning null');
    return null;
  }

  // Prefer logged-in uid from auth (fresh right after login); fall back to SQLite.
  var userId = int.tryParse(authState.user?.uid ?? '');
  if (userId == null || userId <= 0) {
    final authDataSource = AuthLocalDataSource();
    final currentUser = await authDataSource.getCurrentUser();
    userId = currentUser?.id;
  }

  if (userId == null || userId <= 0) {
    print('[userLevelProvider] No current user id, returning null');
    return null;
  }

  print('[userLevelProvider] Fetching user level data for user ID: $userId');

  final repository = UserLevelRepository();
  final response = await repository.fetchUserLevelData(userId);

  if (response.isSuccess && response.data != null) {
    print('[userLevelProvider] User level data fetched successfully');
    print('[userLevelProvider] Current Level: ${response.data!.data.userInfo.level}');
    print('[userLevelProvider] EXP: ${response.data!.data.userInfo.expPoints}/${response.data!.data.userInfo.nextLevelExp}');
    return response.data;
  } else {
    print('[userLevelProvider] Failed to fetch user level data: ${response.error?.message}');
    throw Exception(response.error?.message ?? 'Failed to fetch user level data');
  }
});
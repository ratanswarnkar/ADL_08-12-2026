import 'package:grandMastii/core/api/services/token_service.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/features/profile/data_source/profile_remote_data_source.dart';
import 'package:grandMastii/features/profile/models/user_profile_response.dart';
import 'package:grandMastii/features/auth/models/user_data.dart';

/// Provider that fetches a user's profile by ID from API (for viewing other users)
/// Does NOT save to local database - only for viewing
final visitedUserProfileProvider = FutureProvider.family<UserData?, int>((ref, userId) async {
  try {
    final dataSource = ProfileRemoteDataSource();
    final currentUser = await ref.read(localUserProvider.future);
    final tokenUserId = int.tryParse(await TokenService().getUserId() ?? '');
    final requesterId = tokenUserId ?? currentUser?.id ?? 0;
    final response = await dataSource.getProfile(userId, requesterId);
    
    if (response.isSuccess && response.data != null) {
      final profile = response.data!;
      return profile.profileData;
    }
    
    return null;
  } catch (e) {
    return null;
  }
});

/// Provider that fetches profile stats (followers, following) for a visited user
final visitedUserStatsProvider = FutureProvider.family<Map<String, int>, int>((ref, userId) async {
  try {
    final currentUser = await ref.read(localUserProvider.future);
    final tokenUserId = int.tryParse(await TokenService().getUserId() ?? '');
    final requesterId = tokenUserId ?? currentUser?.id ?? 0;
    final dataSource = ProfileRemoteDataSource();
    final response = await dataSource.getProfile(userId, requesterId);
    
    if (response.isSuccess && response.data != null) {
      final profile = response.data!;
      return {
        'followers': profile.followers,
        'following': profile.following,
      };
    }
    
    return {'followers': 0, 'following': 0};
  } catch (e) {
    return {'followers': 0, 'following': 0};
  }
});

/// Provider that fetches complete profile response for a visited user.
/// API only - does NOT save to local DB (profileData, FamilyDetails, vipLevel, etc. are display-only).
final visitedUserProfileResponseProvider = FutureProvider.family<UserProfileResponse?, int>((ref, userId) async {
  try {
    final currentUser = await ref.read(localUserProvider.future);
    final tokenUserId = int.tryParse(await TokenService().getUserId() ?? '');
    final requesterId = tokenUserId ?? currentUser?.id ?? 0;
    final dataSource = ProfileRemoteDataSource();
    final response = await dataSource.getProfile(userId, requesterId);
    
    if (response.isSuccess && response.data != null) {
      return response.data!;
    }
    
    return null;
  } catch (e) {
    return null;
  }
});


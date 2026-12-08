import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:grandMastii/features/auth/data_source/auth_local_data_source.dart';
import 'package:grandMastii/features/auth/models/user_data.dart';
import 'package:grandMastii/features/auth/providers/auth_provider.dart';

/// Provider that watches auth state and automatically refreshes user data
/// Invalidates when auth state changes (login/logout)
final localUserProvider = FutureProvider<UserData?>((ref) async {
  // Watch auth state - when it changes, this provider will refetch
  final authState = ref.watch(authControllerProvider);

  // If user is not authenticated, return null immediately
  if (!authState.isAuthenticated) {
    print('[localUserProvider] User not authenticated, returning null');
    return null;
  }

  print('[localUserProvider] Fetching current user from local database');
  final dataSource = AuthLocalDataSource();
  final user = await dataSource.getCurrentUser();
  print('[localUserProvider] User fetched - id: ${user?.id}, name: ${user?.name}, username: ${user?.username}, email: ${user?.email ?? "null"}');
  return user;
});


import 'dart:async';
import 'package:grandMastii/core/database/database_manager.dart';
import 'package:grandMastii/core/routes/route_config.dart';
import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/api/services/token_service.dart';
import 'package:grandMastii/features/auth/repository/auth_repository.dart';
import 'package:grandMastii/features/auth/providers/auth_provider.dart';
import 'package:grandMastii/features/settings/providers/config_provider.dart';
import 'package:grandMastii/features/settings/providers/config_state.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../settings/providers/wallet_provider.dart';

class SplashController {
  final Ref ref;

  SplashController(this.ref);

  /// Starts initialization, checks session, fetches config, then navigates
  void startSplashTimer(BuildContext context) async {

    try {
      // Store router reference before async operations
      final router = ref.read(appRouterProvider);

      // Initialize database first (this should be lightweight)
      await _initializeDatabase();

      // Check server status FIRST before doing anything else
      final isServerAvailable = await _checkServerStatus();

      if (!isServerAvailable) {
        if (context.mounted) {
          router.go(RoutePath.serverDown);
        }
        return;
      }

      // Run config fetch and session check in parallel but with proper error handling
      // Use a timeout to prevent hanging
      final results = await Future.wait([
        _fetchConfig().timeout(const Duration(seconds: 10)),
        _checkSession(context, router).timeout(const Duration(seconds: 15)),
      ]).catchError((error) {
        // If timeout or other error, return default values
        debugPrint("[SplashController] Operation timeout or error: $error");
        return [true, false]; // Assume config successful, user not authenticated
      });

      // Check if config fetch was successful
      final configFetchSuccessful = results[0] as bool? ?? true;

      // Determine if user was authenticated (from _checkSession result)
      final wasAuthenticated = results[1] as bool? ?? false;

      // Ensure minimum splash display time for better UX
      await Future.delayed(const Duration(milliseconds: 800));

      // Check context is still mounted before navigation
      if (context.mounted) {
        // If server is down (config fetch failed), navigate to server down screen
        if (!configFetchSuccessful) {
          router.go(RoutePath.serverDown);
          return;
        }

        // If not authenticated yet, check auth state one more time
        if (!wasAuthenticated) {
          final authState = ref.read(authControllerProvider);
          if (!authState.isAuthenticated) {
            router.go(RoutePath.intro);
          } else {
            router.go(RoutePath.home);
          }
        }
        // If wasAuthenticated is true, navigation already happened in _checkSession
      }
    } catch (e) {

      // Check if this is a server down error
      if (e.toString().contains('503') || e.toString().contains('Service Unavailable')) {
        if (context.mounted) {
          final router = ref.read(appRouterProvider);
          router.go(RoutePath.serverDown);
        }
        return;
      }

      // On other errors, navigate to intro
      if (context.mounted) {
        final router = ref.read(appRouterProvider);
        router.go(RoutePath.intro);
      }
    }
  }

  /// Initialize database
  Future<void> _initializeDatabase() async {
    try {
      // Database will be initialized when first accessed
      // This ensures it's ready before any operations
      final dbManager = DatabaseManager();
      await dbManager.database;
    } catch (e) {
      debugPrint("[SplashController] Database initialization error: $e");
    }
  }

  /// Check user session and restore if exists
  /// Returns true if user was authenticated, false otherwise
  Future<bool> _checkSession(BuildContext context, GoRouter router) async {
    try {
      final tokenService = TokenService();
      final hasToken = await tokenService.hasAccessToken();
      
      if (hasToken) {
        final authRepository = AuthRepository();
        final localUser = await authRepository.getLocalUser();
        
        if (localUser != null) {
          // Update auth state with local user
          final authController = ref.read(authControllerProvider.notifier);
          await authController.restoreSession(localUser);

          // Sync profile + wallet before home (avoids showing 0 until wallet screen visit)
          unawaited(_bootstrapWalletAndProfile(localUser.id));

          // Invalidate localUserProvider to refresh with new data
          ref.invalidate(localUserProvider);

          // Navigate to home immediately without waiting for background tasks
          if (context.mounted) {
            router.go(RoutePath.home);
            return true; // User was authenticated
          }
        } else {
          // Clear invalid token
          await tokenService.clearTokens();
        }
      } else {
      }
      
      return false; // User not authenticated
    } catch (e) {
      debugPrint("[SplashController] Session check error: $e");
      // Continue to intro screen on error
      return false;
    }
  }

  /// Fetch config from API and save to local database
  /// Returns true if config fetch was successful, false if server is down (503)
  Future<bool> _fetchConfig() async {

    try {
      // Check if ref is still mounted before reading
      if (!ref.mounted) {
        return false;
      }

      // Server status was already checked in startSplashTimer(), so proceed directly to fetch config
      final configController = ref.read(configControllerProvider.notifier);
      await configController.fetchConfig();

      // Check if ref is still mounted after async operation
      if (!ref.mounted) {
        return false;
      }

      // Check the config state to see if there was an error
      final configState = ref.read(configControllerProvider);

      if (configState.status == ConfigStatus.error) {
        final errorMessage = configState.errorMessage ?? '';

        // Check if this is a server error (case insensitive)
        final lowerErrorMessage = errorMessage.toLowerCase();
        if (lowerErrorMessage.contains('503') ||
            lowerErrorMessage.contains('service unavailable') ||
            lowerErrorMessage.contains('server error')) {
          return false;
        }
      }

      return true;
    } catch (e) {
      // If there's an exception, assume server is down
      return false;
    }
  }

  /// Check server status - simplified to avoid duplicate config API calls
  /// Since config fetching will happen anyway, we'll determine server status from that
  Future<bool> _checkServerStatus() async {
    // For now, assume server is available and let config fetching determine the actual status
    // This prevents duplicate config API calls
    return true;
  }

  /// Fetch profile from API, sync wallet to DB, and refresh wallet provider.
  Future<void> _bootstrapWalletAndProfile(int userId) async {
    try {
      if (!ref.mounted) return;
      await ref.read(walletControllerProvider.notifier).bootstrap(
            userId,
            forceRefresh: true,
          );
      if (ref.mounted) {
        ref.invalidate(localUserProvider);
      }
    } catch (e) {
      debugPrint('[SplashController] Wallet bootstrap error: $e');
    }
  }
}

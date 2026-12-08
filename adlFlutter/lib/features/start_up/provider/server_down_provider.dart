import 'dart:async';
import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/routes/route_config.dart';
import 'package:grandMastii/core/routes/route_name.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:state_notifier/state_notifier.dart';
import 'package:intl/intl.dart';

class ServerDownState {
  final bool isChecking;
  final bool isServerAvailable;
  final String? lastCheckedAt;
  final String? errorMessage;

  const ServerDownState({
    this.isChecking = false,
    this.isServerAvailable = false,
    this.lastCheckedAt,
    this.errorMessage,
  });

  ServerDownState copyWith({
    bool? isChecking,
    bool? isServerAvailable,
    String? lastCheckedAt,
    String? errorMessage,
  }) {
    return ServerDownState(
      isChecking: isChecking ?? this.isChecking,
      isServerAvailable: isServerAvailable ?? this.isServerAvailable,
      lastCheckedAt: lastCheckedAt ?? this.lastCheckedAt,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class ServerDownController extends StateNotifier<ServerDownState> {
  final Ref ref;

  ServerDownController(this.ref) : super(const ServerDownState()) {
    // Initialize state
  }

  /// Check server status by attempting to fetch config
  Future<void> checkServerStatus() async {
    if (state.isChecking) return;

    state = state.copyWith(
      isChecking: true,
      errorMessage: null,
    );

    try {
      print('[ServerDownController] Checking server status...');

      final apiClient = ApiClient.instance;
      final response = await apiClient.get<Map<String, dynamic>>(ApiConfig.config);

      final now = DateFormat('HH:mm:ss').format(DateTime.now());

      if (response.isSuccess) {
        print('[ServerDownController] Server is available!');
        state = state.copyWith(
          isChecking: false,
          isServerAvailable: true,
          lastCheckedAt: now,
        );

        // Navigate back to splash screen to restart the app initialization
        final router = ref.read(appRouterProvider);
        router.go(RoutePath.splash);
      } else {
        print('[ServerDownController] Server still unavailable: ${response.error?.message}');
        state = state.copyWith(
          isChecking: false,
          isServerAvailable: false,
          lastCheckedAt: now,
          errorMessage: response.error?.message ?? 'Server is still unavailable',
        );
      }
    } catch (e) {
      print('[ServerDownController] Error checking server status: $e');
      final now = DateFormat('HH:mm:ss').format(DateTime.now());
      state = state.copyWith(
        isChecking: false,
        isServerAvailable: false,
        lastCheckedAt: now,
        errorMessage: 'Unable to connect to server',
      );
    }
  }
}

final serverDownProvider =
    StateNotifierProvider<ServerDownController, ServerDownState>(
  (ref) => ServerDownController(ref),
);
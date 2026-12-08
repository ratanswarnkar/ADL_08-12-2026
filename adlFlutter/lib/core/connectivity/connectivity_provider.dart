import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'connectivity_service.dart';

/// Provider for ConnectivityService singleton
final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  final service = ConnectivityService();
  
  // Start monitoring when provider is first accessed
  service.startMonitoring();
  
  // Cleanup when provider is disposed
  ref.onDispose(() {
    // Note: We don't stop monitoring here as service might be used elsewhere
    // The service will handle its own lifecycle
  });
  
  return service;
});

/// Provider for current connectivity status
/// Automatically updates when connectivity changes
final connectivityStatusProvider = StreamProvider<ConnectivityStatus>((ref) {
  final service = ref.watch(connectivityServiceProvider);
  return service.statusStream;
});

/// Provider for current connectivity status (synchronous, latest value)
final connectivityStatusSyncProvider = Provider<ConnectivityStatus>((ref) {
  final asyncStatus = ref.watch(connectivityStatusProvider);
  return asyncStatus.when(
    data: (status) => status,
    loading: () => ConnectivityStatus.unknown,
    error: (_, __) => ConnectivityStatus.unknown,
  );
});

/// Provider for boolean connectivity status (true = connected, false = disconnected)
final isConnectedProvider = Provider<bool>((ref) {
  final status = ref.watch(connectivityStatusSyncProvider);
  return status.isConnected;
});

/// Provider for boolean disconnected status
final isDisconnectedProvider = Provider<bool>((ref) {
  final status = ref.watch(connectivityStatusSyncProvider);
  return status.isDisconnected;
});


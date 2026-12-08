// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
// import 'package:state_notifier/state_notifier.dart';
// import 'package:grandMastii/core/utils/cache_manager.dart';
//
// /// Provider for cache size state
// final cacheSizeProvider = FutureProvider<String>((ref) async {
//   final cacheManager = CacheManager.instance;
//   final sizeInBytes = await cacheManager.getTotalCacheSize();
//   return cacheManager.formatBytes(sizeInBytes);
// });
//
// /// Provider for cache clearing state
// final cacheClearingProvider = StateNotifierProvider<CacheClearingNotifier, bool>(
//   (ref) => CacheClearingNotifier(ref),
// );
//
// class CacheClearingNotifier extends StateNotifier<bool> {
//   CacheClearingNotifier(this.ref) : super(false);
//
//   final Ref ref;
//   final CacheManager _cacheManager = CacheManager.instance;
//
//   Future<bool> clearCache() async {
//     state = true;
//     try {
//       final success = await _cacheManager.clearAllCache();
//
//       // Refresh cache size after clearing
//       ref.invalidate(cacheSizeProvider);
//
//       return success;
//     } finally {
//       state = false;
//     }
//   }
// }
//
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:state_notifier/state_notifier.dart';

import '../../../core/utils/cache_manager.dart';

/// Provider for cache size state
final cacheSizeProvider = FutureProvider<String>((ref) async {
  final cacheService = AppCacheService.instance;
  final sizeInBytes = await cacheService.getTotalCacheSize();
  return cacheService.formatBytes(sizeInBytes);
});

/// Provider for cache clearing state
final cacheClearingProvider =
    StateNotifierProvider<CacheClearingNotifier, bool>(
      (ref) => CacheClearingNotifier(ref),
    );

class CacheClearingNotifier extends StateNotifier<bool> {
  CacheClearingNotifier(this.ref) : super(false);

  final Ref ref;
  final AppCacheService _cacheService = AppCacheService.instance;

  Future<bool> clearCache() async {
    state = true;
    try {
      final success = await _cacheService.clearAllCache();
      ref.invalidate(cacheSizeProvider);
      return success;
    } finally {
      state = false;
    }
  }
}

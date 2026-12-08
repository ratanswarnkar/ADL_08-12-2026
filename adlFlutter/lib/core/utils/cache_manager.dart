// import 'dart:io';
// import 'package:flutter_cache_manager/flutter_cache_manager.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:grandMastii/core/api/api_client.dart';
// import 'package:grandMastii/core/api/interceptors/cache_interceptor.dart';
// import 'package:logger/logger.dart';
//
// /// Utility class for managing app cache
// class CacheManager {
//   static final CacheManager _instance = CacheManager._internal();
//   factory CacheManager() => _instance;
//   CacheManager._internal();
//
//   static CacheManager get instance => _instance;
//   final Logger _logger = Logger();
//
//   /// Get total cache size in bytes
//   Future<int> getTotalCacheSize() async {
//     int totalSize = 0;
//
//     try {
//       // 1. Get API cache size from SharedPreferences
//       totalSize += await _getSharedPreferencesCacheSize();
//
//       // 2. Get image cache size from flutter_cache_manager
//       totalSize += await _getImageCacheSize();
//
//       // 3. Get temporary files size
//       totalSize += await _getTempFilesSize();
//     } catch (e) {
//       _logger.e('Error calculating cache size: $e');
//     }
//
//     return totalSize;
//   }
//
//   /// Get cache size from SharedPreferences (API cache)
//   Future<int> _getSharedPreferencesCacheSize() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       int totalSize = 0;
//
//       // Get all keys
//       final keys = prefs.getKeys();
//
//       for (final key in keys) {
//         // Only count cache-related keys
//         if (key.startsWith('api_cache_') || key.startsWith('cache_timestamp_')) {
//           final value = prefs.get(key);
//           if (value is String) {
//             totalSize += value.length * 2; // UTF-16 encoding
//           }
//           // Add key size
//           totalSize += key.length * 2;
//         }
//       }
//
//       return totalSize;
//     } catch (e) {
//       _logger.e('Error getting SharedPreferences cache size: $e');
//       return 0;
//     }
//   }
//
//   /// Get image cache size from flutter_cache_manager
//   Future<int> _getImageCacheSize() async {
//     try {
//       // Get cache directory - DefaultCacheManager stores images in temp directory
//       final cacheDirectory = await _getCacheDirectory();
//       if (cacheDirectory != null) {
//         // Check for image cache subdirectory
//         final imageCacheDir = Directory('${cacheDirectory.path}/imageCache');
//         if (imageCacheDir.existsSync()) {
//           return await _getDirectorySize(imageCacheDir);
//         }
//         // Also check the libCachedImageData directory used by flutter_cache_manager
//         final libCacheDir = Directory('${cacheDirectory.path}/libCachedImageData');
//         if (libCacheDir.existsSync()) {
//           return await _getDirectorySize(libCacheDir);
//         }
//       }
//
//       return 0;
//     } catch (e) {
//       _logger.e('Error getting image cache size: $e');
//       return 0;
//     }
//   }
//
//   /// Get temporary files size
//   Future<int> _getTempFilesSize() async {
//     try {
//       final tempDir = await getTemporaryDirectory();
//       if (tempDir.existsSync()) {
//         return await _getDirectorySize(tempDir);
//       }
//       return 0;
//     } catch (e) {
//       _logger.e('Error getting temp files size: $e');
//       return 0;
//     }
//   }
//
//   /// Get cache directory path for images
//   Future<Directory?> _getCacheDirectory() async {
//     try {
//       // Try to get cache directory (for images)
//       final cacheDir = await getTemporaryDirectory();
//       // flutter_cache_manager typically stores images in temp directory
//       return cacheDir;
//     } catch (e) {
//       _logger.e('Error getting cache directory: $e');
//       return null;
//     }
//   }
//
//   /// Calculate directory size recursively
//   Future<int> _getDirectorySize(Directory directory) async {
//     int totalSize = 0;
//
//     try {
//       if (!directory.existsSync()) {
//         return 0;
//       }
//
//       await for (final entity in directory.list(recursive: true)) {
//         if (entity is File) {
//           try {
//             totalSize += await entity.length();
//           } catch (e) {
//             // File might be deleted, skip it
//           }
//         }
//       }
//     } catch (e) {
//       _logger.e('Error calculating directory size: $e');
//     }
//
//     return totalSize;
//   }
//
//   /// Format bytes to human-readable string
//   String formatBytes(int bytes) {
//     if (bytes < 1024) {
//       return '$bytes B';
//     } else if (bytes < 1024 * 1024) {
//       return '${(bytes / 1024).toStringAsFixed(1)} KB';
//     } else if (bytes < 1024 * 1024 * 1024) {
//       return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
//     } else {
//       return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
//     }
//   }
//
//   /// Clear all cache
//   Future<bool> clearAllCache() async {
//     try {
//       // 1. Clear API cache from SharedPreferences
//       await _clearSharedPreferencesCache();
//
//       // 2. Clear image cache
//       await _clearImageCache();
//
//       // 3. Clear temporary files
//       await _clearTempFiles();
//
//       _logger.i('All cache cleared successfully');
//       return true;
//     } catch (e) {
//       _logger.e('Error clearing cache: $e');
//       return false;
//     }
//   }
//
//   /// Clear SharedPreferences cache (API cache)
//   Future<void> _clearSharedPreferencesCache() async {
//     try {
//       // Get CacheInterceptor and clear its cache
//       final dio = ApiClient.instance.dio;
//
//       for (final interceptor in dio.interceptors) {
//         if (interceptor is CacheInterceptor) {
//           await interceptor.clearCache();
//           break;
//         }
//       }
//
//       // Also clear any remaining cache keys manually
//       final prefs = await SharedPreferences.getInstance();
//       final keys = prefs.getKeys();
//
//       for (final key in keys) {
//         if (key.startsWith('api_cache_') || key.startsWith('cache_timestamp_')) {
//           await prefs.remove(key);
//         }
//       }
//     } catch (e) {
//       _logger.e('Error clearing SharedPreferences cache: $e');
//     }
//   }
//
//   /// Clear image cache
//   Future<void> _clearImageCache() async {
//     try {
//       final cacheManager = DefaultCacheManager();
//       await cacheManager.emptyCache();
//     } catch (e) {
//       _logger.e('Error clearing image cache: $e');
//     }
//   }
//
//   /// Clear temporary files
//   Future<void> _clearTempFiles() async {
//     try {
//       final tempDir = await getTemporaryDirectory();
//       if (tempDir.existsSync()) {
//         await tempDir.delete(recursive: true);
//         // Recreate the directory
//         await tempDir.create(recursive: true);
//       }
//     } catch (e) {
//       _logger.e('Error clearing temp files: $e');
//     }
//   }
// }
//

import 'dart:io';

import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:logger/logger.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/api_client.dart';
import '../api/interceptors/cache_interceptor.dart';

class AppCacheService {
  AppCacheService._internal();
  static final AppCacheService _instance = AppCacheService._internal();
  factory AppCacheService() => _instance;
  static AppCacheService get instance => _instance;

  final Logger _logger = Logger();

  Future<int> getTotalCacheSize() async {
    int total = 0;
    try {
      total += await _getSharedPreferencesCacheSize();
      total += await _getImageCacheSize();
      total += await _getTempFilesSize();
    } catch (e) {
      _logger.e('Error calculating cache size: $e');
    }
    return total;
  }

  Future<int> _getSharedPreferencesCacheSize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      int total = 0;
      for (final key in prefs.getKeys()) {
        if (key.startsWith('api_cache_') ||
            key.startsWith('cache_timestamp_')) {
          final value = prefs.get(key);
          total += key.length * 2;
          if (value is String) total += value.length * 2;
        }
      }
      return total;
    } catch (e) {
      _logger.e('Error getting SharedPreferences cache size: $e');
      return 0;
    }
  }

  Future<int> _getImageCacheSize() async {
    try {
      final tempDir = await getTemporaryDirectory();
      int total = 0;

      final imageCacheDir = Directory('${tempDir.path}/imageCache');
      if (await imageCacheDir.exists()) {
        total += await _getDirectorySize(imageCacheDir);
      }

      final libCacheDir = Directory('${tempDir.path}/libCachedImageData');
      if (await libCacheDir.exists()) {
        total += await _getDirectorySize(libCacheDir);
      }

      return total;
    } catch (e) {
      _logger.e('Error getting image cache size: $e');
      return 0;
    }
  }

  Future<int> _getTempFilesSize() async {
    try {
      final tempDir = await getTemporaryDirectory();
      if (!await tempDir.exists()) return 0;
      return _getDirectorySize(tempDir);
    } catch (e) {
      _logger.e('Error getting temp files size: $e');
      return 0;
    }
  }

  Future<int> _getDirectorySize(Directory directory) async {
    int total = 0;
    try {
      await for (final entity in directory.list(
        recursive: true,
        followLinks: false,
      )) {
        if (entity is File) {
          try {
            total += await entity.length();
          } catch (_) {}
        }
      }
    } catch (e) {
      _logger.e('Error calculating directory size: $e');
    }
    return total;
  }

  String formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024)
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  Future<bool> clearAllCache() async {
    try {
      await _clearSharedPreferencesCache();
      await _clearImageCache();
      await _clearTempCacheSafely();
      _logger.i('All cache cleared successfully');
      return true;
    } catch (e) {
      _logger.e('Error clearing cache: $e');
      return false;
    }
  }

  Future<void> _clearSharedPreferencesCache() async {
    try {
      final dio = ApiClient.instance.dio;
      for (final interceptor in dio.interceptors) {
        if (interceptor is CacheInterceptor) {
          await interceptor.clearCache();
          break;
        }
      }

      final prefs = await SharedPreferences.getInstance();
      for (final key in prefs.getKeys()) {
        if (key.startsWith('api_cache_') ||
            key.startsWith('cache_timestamp_')) {
          await prefs.remove(key);
        }
      }
    } catch (e) {
      _logger.e('Error clearing SharedPreferences cache: $e');
    }
  }

  Future<void> _clearImageCache() async {
    try {
      await DefaultCacheManager().emptyCache();
    } catch (e) {
      _logger.e('Error clearing image cache: $e');
    }
  }

  Future<void> _clearTempCacheSafely() async {
    try {
      final tempDir = await getTemporaryDirectory();
      final targets = <String>['imageCache', 'libCachedImageData'];

      for (final folder in targets) {
        final dir = Directory('${tempDir.path}/$folder');
        if (await dir.exists()) {
          await dir.delete(recursive: true);
        }
      }
    } catch (e) {
      _logger.e('Error clearing temp cache folders: $e');
    }
  }
}

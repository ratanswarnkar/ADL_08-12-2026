import 'dart:io';

import 'package:cloudinary_api/uploader/cloudinary_uploader.dart';
import 'package:cloudinary_api/src/request/model/uploader_params.dart';
import 'package:cloudinary_url_gen/cloudinary.dart';
import 'package:flutter/foundation.dart';
import '../config/cloudinary_config.dart';

/// Service for uploading media files to Cloudinary
///
/// Uses organized folder structure: posts/{userId}/{year}/{month}/{mediaType}/{uniqueFilename}
///
/// File size limits:
/// - Audio files: 20MB maximum
class CloudinaryService {
  /// Validate file size before upload (audio files only)
  /// Returns null if valid, error message if invalid
  static Future<String?> validateFileSize(String filePath, String resourceType) async {
    // Only validate audio files (video resource type)
    if (resourceType != 'video') {
      return null; // No validation for non-audio files
    }

    try {
      final file = File(filePath);
      if (!await file.exists()) {
        return 'File does not exist';
      }

      final fileSize = await file.length();
      final fileSizeMB = fileSize / (1024 * 1024); // Convert bytes to MB

      if (fileSizeMB > 20.0) {
        return 'Audio file too large (${fileSizeMB.toStringAsFixed(2)}MB). Maximum allowed: 20MB';
      }

      return null; // Valid
    } catch (e) {
      return 'Error checking file size: $e';
    }
  }

  /// Upload a single image (legacy method - use uploadPostImage for posts)
  static Future<String?> uploadImage(String imagePath) async {
    return _uploadFile(imagePath, resourceType: 'image');
  }

  /// Upload a file with custom folder path (for chat, etc.)
  static Future<String?> uploadFileWithFolder({
    required String filePath,
    required String resourceType,
    required String folderPath,
    int? fileIndex,
  }) async {
    return _uploadFile(
      filePath,
      resourceType: resourceType,
      folderPath: folderPath,
      fileIndex: fileIndex,
    );
  }

  /// Upload multiple images for a post with organized folder structure
  /// 
  /// Structure: posts/{userId}/{year}/{month}/images/{uniqueFilename}
  static Future<List<String>> uploadPostImages({
    required List<String> imagePaths,
    required int userId,
  }) async {
    return _uploadPostFiles(
      imagePaths,
      resourceType: 'image',
      userId: userId,
      mediaType: 'images',
    );
  }

  /// Upload multiple audio files for a post with organized folder structure
  /// 
  /// Structure: posts/{userId}/{year}/{month}/audio/{uniqueFilename}
  static Future<List<String>> uploadPostAudios({
    required List<String> audioPaths,
    required int userId,
  }) async {
    return _uploadPostFiles(
      audioPaths,
      resourceType: 'video',
      userId: userId,
      mediaType: 'audio',
    );
  }

  /// Legacy methods (kept for backward compatibility)
  static Future<List<String>> uploadImages(List<String> imagePaths) async {
    return _uploadFiles(imagePaths, resourceType: 'image');
  }

  static Future<List<String>> uploadAudios(List<String> audioPaths) async {
    return _uploadFiles(audioPaths, resourceType: 'video');
  }

  /// Upload files for posts with organized folder structure
  static Future<List<String>> _uploadPostFiles(
    List<String> filePaths, {
    required String resourceType,
    required int userId,
    required String mediaType,
  }) async {
    if (filePaths.isEmpty) return [];
    
    // Generate folder path: posts/{userId}/{year}/{month}/{mediaType}
    final now = DateTime.now();
    final year = now.year.toString();
    final month = now.month.toString().padLeft(2, '0');
    final folderPath = 'posts/$userId/$year/$month/$mediaType';
    
    final uploadFutures = filePaths.asMap().entries.map(
      (entry) => _uploadFile(
        entry.value,
        resourceType: resourceType,
        folderPath: folderPath,
        fileIndex: entry.key,
      ),
    );
    final results = await Future.wait(uploadFutures);
    return results.whereType<String>().toList();
  }

  /// Legacy method for uploading files without folder structure
  static Future<List<String>> _uploadFiles(
    List<String> filePaths, {
    required String resourceType,
  }) async {
    if (filePaths.isEmpty) return [];
    final uploadFutures = filePaths.map(
      (path) => _uploadFile(path, resourceType: resourceType),
    );
    final results = await Future.wait(uploadFutures);
    return results.whereType<String>().toList();
  }

  /// Upload a single file to Cloudinary and return public URL
  /// 
  /// [folderPath] - Optional folder path for organized storage
  /// [fileIndex] - Optional index for generating unique filenames
  static Future<String?> _uploadFile(
    String filePath, {
    required String resourceType,
    String? folderPath,
    int? fileIndex,
  }) async {
    if (kDebugMode) {
      debugPrint('[CloudinaryService] Uploading file: $filePath');
      if (folderPath != null) {
        debugPrint('[CloudinaryService] Folder path: $folderPath');
      }
    }

    try {
      final cloudinary = Cloudinary.fromStringUrl(
        'cloudinary://${CloudinaryConfig.apiKey}:${CloudinaryConfig.apiSecret}@${CloudinaryConfig.cloudName}',
      );

      final file = File(filePath);
      if (!await file.exists()) {
        if (kDebugMode) {
          debugPrint('[CloudinaryService] File does not exist: $filePath');
        }
        return null;
      }

      // Check file size limits for audio files only (not video files)
      if (resourceType == 'video' && folderPath != null && folderPath.contains('/audio/')) {
        final fileSize = await file.length();
        final fileSizeMB = fileSize / (1024 * 1024); // Convert bytes to MB

        // Audio files: 20MB limit
        if (fileSizeMB > 20.0) {
          if (kDebugMode) {
            debugPrint('[CloudinaryService] ❌ Audio file too large: ${fileSizeMB.toStringAsFixed(2)}MB (max: 20MB)');
          }
          return null;
        }

        if (kDebugMode) {
          debugPrint('[CloudinaryService] Audio file size: ${fileSizeMB.toStringAsFixed(2)}MB');
        }
      }

      // Generate unique filename if folder path is provided
      String? publicId;
      if (folderPath != null) {
        // Generate unique filename: timestamp_index_originalname
        // Cloudinary automatically preserves file extension from the uploaded file
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final fileName = filePath.split('/').last.split('.').first;
        final indexSuffix = fileIndex != null ? '_$fileIndex' : '';
        final uniqueFileName = '$timestamp${indexSuffix}_$fileName';
        publicId = '$folderPath/$uniqueFileName';
        
        if (kDebugMode) {
          debugPrint('[CloudinaryService] Public ID: $publicId');
        }
      }

      final response = await cloudinary.uploader().upload(
        file,
        params: UploadParams(
          resourceType: resourceType,
          publicId: publicId,
        ),
      );

      if (kDebugMode) {
        debugPrint(
          '[CloudinaryService] Response code: ${response?.responseCode}',
        );
        debugPrint('[CloudinaryService] Response data: ${response?.data}');
      }

      if (response?.responseCode == 200) {
        final data = response!.data;
        final url = data?.secureUrl ??
            data?.url?.replaceFirst(RegExp('^http://'), 'https://');

        if (url != null && url.isNotEmpty) {
          if (kDebugMode) {
            debugPrint('[CloudinaryService] ✅ Upload successful: $url');
          }
          return url;
        }

        if (kDebugMode) {
          debugPrint('[CloudinaryService] ❌ No secure_url found in response');
        }
        return null;
      } else {
        if (kDebugMode) {
          debugPrint(
            '[CloudinaryService] ❌ Upload failed with status: ${response?.responseCode} || ${response!.data} || ${response.error!.message}',
          );
        }
        return null;
      }
    } catch (e, stackTrace) {
      if (kDebugMode) {
        debugPrint('[CloudinaryService] ❌ Error uploading: $e');
        debugPrint('[CloudinaryService] Stack trace: $stackTrace');
      }
      return null;
    }
  }
}


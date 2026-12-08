import 'dart:io';
import 'package:grandMastii/core/utils/cloudinary_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:record/record.dart';

/// Service for handling media operations in chat (images, audio)
class ChatMediaService {
  ChatMediaService._();
  static final ChatMediaService instance = ChatMediaService._();

  final AudioRecorder _audioRecorder = AudioRecorder();

  /// Pick image from gallery or camera for chat
  Future<XFile?> pickChatImage({
    required BuildContext context,
    required WidgetRef ref,
    required ImageSource source,
  }) async {
    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(
        source: source,
        maxWidth: 1200, // Reasonable size for chat
        imageQuality: 80,
      );
      return image;
    } catch (e) {
      debugPrint('Error picking image: $e');
      return null;
    }
  }

  /// Upload image to Cloudinary and return URL
  Future<String?> uploadChatImage(String imagePath, int userId) async {
    try {
      // Use chat-specific folder structure: chat/{userId}/{timestamp}
      final now = DateTime.now();
      final timestamp = now.millisecondsSinceEpoch;
      final folderPath = 'chat/$userId/images';

      return await CloudinaryService.uploadFileWithFolder(
        filePath: imagePath,
        resourceType: 'image',
        folderPath: folderPath,
        fileIndex: 0, // Not needed for single uploads
      );
    } catch (e) {
      debugPrint('Error uploading chat image: $e');
      return null;
    }
  }

  /// Start voice recording
  Future<String?> startVoiceRecording() async {
    try {
      // Check permissions
      final hasPermission = await _audioRecorder.hasPermission();
      if (!hasPermission) {
        debugPrint('No microphone permission');
        return null;
      }

      // Generate file path
      final now = DateTime.now();
      final timestamp = now.millisecondsSinceEpoch;
      final filePath = '${Directory.systemTemp.path}/chat_audio_$timestamp.m4a';

      // Start recording
      await _audioRecorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 128000,
          sampleRate: 44100,
        ),
        path: filePath,
      );

      return filePath;
    } catch (e) {
      debugPrint('Error starting voice recording: $e');
      return null;
    }
  }

  /// Stop voice recording and return file path
  Future<String?> stopVoiceRecording() async {
    try {
      final path = await _audioRecorder.stop();
      return path;
    } catch (e) {
      debugPrint('Error stopping voice recording: $e');
      return null;
    }
  }

  /// Upload voice recording to Cloudinary
  Future<String?> uploadVoiceRecording(String audioPath, int userId) async {
    try {
      // Validate file size before upload
      final validationError = await CloudinaryService.validateFileSize(audioPath, 'video');
      if (validationError != null) {
        debugPrint('Voice recording validation failed: $validationError');
        return null;
      }

      // Use chat-specific folder structure: chat/{userId}/audio/{timestamp}
      final folderPath = 'chat/$userId/audio';

      return await CloudinaryService.uploadFileWithFolder(
        filePath: audioPath,
        resourceType: 'video', // Cloudinary uses 'video' for audio files
        folderPath: folderPath,
        fileIndex: 0,
      );
    } catch (e) {
      debugPrint('Error uploading voice recording: $e');
      return null;
    }
  }

  /// Check if currently recording
  Future<bool> isRecording() async {
    return await _audioRecorder.isRecording();
  }

  /// Cancel recording and cleanup
  Future<void> cancelRecording() async {
    try {
      await _audioRecorder.cancel();
    } catch (e) {
      debugPrint('Error canceling recording: $e');
    }
  }

}

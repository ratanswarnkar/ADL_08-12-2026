import 'package:grandMastii/core/localization/localization.dart';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

class MediaPickerService {
  MediaPickerService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<List<XFile>> pickImages({
    required BuildContext context,
    required WidgetRef ref,
    required int remainingSlots,
    double maxWidth = 1600,
    int imageQuality = 85,
  }) async {
    if (remainingSlots <= 0) {
      showErrorMessage(
        context,
        TranslationKeys.socialAttachmentLimit.tr(ref, args: ['0']),
      );
      return const [];
    }

    try {
      final results = await _picker.pickMultiImage(
        maxWidth: maxWidth,
        imageQuality: imageQuality,
      );
      if (results.isEmpty) return const [];
      var trimmed = results;
      if (results.length > remainingSlots) {
        showErrorMessage(
          context,
          TranslationKeys.socialAttachmentLimit
              .tr(ref, args: [remainingSlots.toString()]),
        );
        trimmed = results.sublist(0, remainingSlots);
      }

      return trimmed;
    } catch (e, stackTrace) {
      debugPrint('MediaPickerService.pickImages error: $e');
      debugPrint('$stackTrace');
      showErrorMessage(
        context,
        TranslationKeys.socialMediaError.tr(ref),
      );
      return const [];
    }
  }

  Future<XFile?> pickImageFromCamera({
    required BuildContext context,
    required WidgetRef ref,
    double maxWidth = 1600,
    int imageQuality = 85,
  }) async {
    try {
      final result = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: maxWidth,
        imageQuality: imageQuality,
      );
      return result;
    } catch (e, stackTrace) {
      debugPrint('MediaPickerService.pickImageFromCamera error: $e');
      debugPrint('$stackTrace');
      showErrorMessage(
        context,
        TranslationKeys.socialMediaError.tr(ref),
      );
      return null;
    }
  }
}


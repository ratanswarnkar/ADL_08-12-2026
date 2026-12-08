import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/localization_provider.dart';

/// Extension method for cleaner translation syntax
/// Usage: TranslationKeys.authLogin.tr(ref)
extension TranslationExtension on String {
  /// Translate a key using the extension method
  /// 
  /// Example:
  /// ```dart
  /// Text(TranslationKeys.authLogin.tr(ref))
  /// ```
  String tr(WidgetRef ref, {List<String>? args}) {
    final controller = ref.read(localizationControllerProvider.notifier);
    return controller.translate(this, args: args);
  }
}

/// Extension on TranslationKeys for even cleaner syntax
/// Usage: TranslationKeys.authLogin.tr(ref) or just TranslationKeys.authLogin.tr(ref)
/// This is already covered by TranslationExtension above, but kept for documentation


/// Maps gift category name to API effect_type.
/// Used when applying/wearing purchased gifts (frame, bubble, entry effect, etc.)
/// Same concept as VIP - purchased frame shows where VIP frame shows.
class EffectTypeMapper {
  EffectTypeMapper._();

  /// Effect types used in allAppliedEffect from profile API
  static const String frame = 'frame';
  static const String bubble = 'bubble';
  static const String entryEffect = 'entry';
  static const String ring = 'ring';

  /// Maps category to effect_type. Prefer API effect_type if set.
  /// Returns null if category does not map to any wearable effect.
  static String? getEffectTypeForCategory({
    required String categoryName,
    String? effectTypeFromApi,
  }) {
    if (effectTypeFromApi != null && effectTypeFromApi.trim().isNotEmpty) {
      return effectTypeFromApi;
    }
    return getEffectTypeForCategoryName(categoryName);
  }

  /// Fallback: maps category name (case-insensitive) to effect_type.
  static String? getEffectTypeForCategoryName(String categoryName) {
    final name = categoryName.toLowerCase().trim();
    if (name.contains('frame') || name.contains('profile photo')) {
      return frame;
    }
    if (name.contains('bubble')) {
      return bubble;
    }
    if (name.contains('entry') ||
        name.contains('entrance') ||
        name.contains('animation')) {
      return entryEffect;
    }
    if (name.contains('ring') || name.contains('lover')) {
      return ring;
    }
    return null;
  }
}

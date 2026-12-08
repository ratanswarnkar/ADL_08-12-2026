import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/features/auth/models/applied_effect.dart';
import 'package:grandMastii/features/auth/models/user_data.dart';
import 'package:grandMastii/features/profile/data_source/profile_remote_data_source.dart';
import 'package:grandMastii/features/settings/models/gift.dart';
import 'package:grandMastii/features/store/data_source/store_local_data_source.dart';

/// FutureProvider for applied frame image - use in profile/room seats.
final appliedFrameForUserProvider =
    FutureProvider.family<String?, UserData?>((ref, user) async {
  if (user == null) return null;
  final helper = ref.read(appliedEffectProvider);
  return helper.getFrameImage(user);
});

/// FutureProvider for frame from List<AppliedEffect> - use for real-time room seats.
final appliedFrameFromEffectsProvider =
    FutureProvider.family<String?, List<AppliedEffect>>((ref, effects) async {
  if (effects.isEmpty) return null;
  final helper = ref.read(appliedEffectProvider);
  return helper.getFrameImageFromEffects(effects);
});

/// FutureProvider for applied bubble - use in room chat messages.
final appliedBubbleForUserProvider =
    FutureProvider.family<String?, UserData?>((ref, user) async {
  if (user == null) return null;
  final helper = ref.read(appliedEffectProvider);
  return helper.getBubbleImage(user);
});

/// FutureProvider for applied entry effect - use when user joins room.
final appliedEntryEffectForUserProvider =
    FutureProvider.family<String?, UserData?>((ref, user) async {
  if (user == null) return null;
  final helper = ref.read(appliedEffectProvider);
  return helper.getEntryEffectImage(user);
});

/// FutureProvider for entry effect from List<AppliedEffect> - same as room frames.
final appliedEntryEffectFromEffectsProvider =
    FutureProvider.family<String?, List<AppliedEffect>>((ref, effects) async {
  if (effects.isEmpty) return null;
  final helper = ref.read(appliedEffectProvider);
  return helper.getEntryEffectImageFromEffects(effects);
});

/// Provider for applied effects (purchased frame, bubble, entry effect).
/// Same concept as VIP - purchased frame shows where VIP frame shows.
/// Kept separate so other features are not affected.
final appliedEffectProvider = Provider<AppliedEffectHelper>((ref) {
  return AppliedEffectHelper(StoreLocalDataSource());
});

/// Helper to get frame/bubble/entry image from allAppliedEffect.
/// Uses gift lookup by itemId.
class AppliedEffectHelper {
  final StoreLocalDataSource _storeLocal;

  AppliedEffectHelper(this._storeLocal);

  /// Get frame image URL from allAppliedEffect (effectType: 'frame').
  /// Returns null if no applied frame or gift not found.
  Future<String?> getFrameImage(UserData? user) async {
    return _getImageForEffectType(user, 'frame');
  }

  /// Get frame image URL from list of AppliedEffect (for real-time room member effects).
  Future<String?> getFrameImageFromEffects(List<AppliedEffect> effects) async {
    if (effects.isEmpty) return null;
    return _getImageForEffectTypeFromList(effects, 'frame');
  }

  /// Get bubble image URL from allAppliedEffect (effectType: 'bubble').
  Future<String?> getBubbleImage(UserData? user) async {
    return _getImageForEffectType(user, 'bubble');
  }

  /// Get entry effect media URL from allAppliedEffect (effectType: entry / entry_effect).
  Future<String?> getEntryEffectImage(UserData? user) async {
    return _getImageForEffectType(user, 'entry');
  }

  /// Get entry effect media URL from room member applied_effects.
  Future<String?> getEntryEffectImageFromEffects(
    List<AppliedEffect> effects,
  ) async {
    if (effects.isEmpty) return null;
    return _getImageForEffectTypeFromList(effects, 'entry');
  }

  /// Fetches [userId]'s profile and resolves their worn entry effect URL.
  /// Falls back to that profile's `purchased_gifts` (in memory only) when the
  /// gift is not in this device's local store.
  Future<String?> fetchEntryEffectUrlForUser(
    int userId, {
    required int requesterId,
  }) async {
    final response = await ProfileRemoteDataSource().getProfile(
      userId,
      requesterId,
    );
    final profile = response.data;
    if (!response.isSuccess || profile == null) return null;
    final effects = profile.profileData?.allAppliedEffect;
    if (effects == null || effects.isEmpty) return null;
    return _getImageForEffectTypeFromList(
      effects,
      'entry',
      fallbackGifts: profile.purchasedGifts,
    );
  }

  Future<String?> _getImageForEffectType(UserData? user, String effectType) async {
    if (user == null ||
        user.allAppliedEffect == null ||
        user.allAppliedEffect!.isEmpty) {
      return null;
    }
    return _getImageForEffectTypeFromList(user.allAppliedEffect!, effectType);
  }

  /// Check if effects list has frame-type (for frame priority over VIP).
  static bool hasFrameEffect(List<AppliedEffect> effects) {
    if (effects.isEmpty) return false;
    return effects.any((e) => _isFrameEffect(e));
  }

  /// Extract only effect_type "frame" effects - for real-time frame display.
  static List<AppliedEffect> filterFrameEffects(List<AppliedEffect> effects) {
    if (effects.isEmpty) return [];
    return effects.where((e) => _isFrameEffect(e)).toList();
  }

  /// Extract only entry-effect types from applied_effects / allAppliedEffect.
  static List<AppliedEffect> filterEntryEffects(List<AppliedEffect> effects) {
    if (effects.isEmpty) return [];
    return effects.where((e) => _isEntryEffect(e)).toList();
  }

  static bool _isFrameEffect(AppliedEffect e) {
    if (e.status == 0) return false;
    final t = e.effectType.toLowerCase().trim();
    return t == 'frame' || t == 'profile_frame' || t.contains('frame');
  }

  static bool _isEntryEffect(AppliedEffect e) {
    if (e.status == 0) return false;
    final t = e.effectType.toLowerCase().trim();
    return t == 'entry' ||
        t == 'entry_effect' ||
        t.contains('entry') ||
        t.contains('entrance');
  }

  Future<String?> _getImageForEffectTypeFromList(
    List<AppliedEffect> list,
    String effectType, {
    List<Gift> fallbackGifts = const [],
  }) async {
    // API returns effect_type - match frame/profile_frame or any containing "frame"
    final typeLower = effectType.toLowerCase();
    final filtered = list
        .where((e) {
          // status 1 = active; some APIs use 0 or omit - allow if not explicitly inactive
          if (e.status == 0) return false;
          final eType = e.effectType.toLowerCase().trim();
          if (typeLower == 'frame') {
            return eType == 'frame' ||
                eType == 'profile_frame' ||
                eType.contains('frame');
          }
          if (typeLower == 'entry' || typeLower == 'entry_effect') {
            return eType == 'entry' ||
                eType == 'entry_effect' ||
                eType.contains('entry') ||
                eType.contains('entrance');
          }
          return eType == typeLower || eType.contains(typeLower);
        })
        .toList();
    if (filtered.isEmpty) {
      debugPrint('[AppliedEffect] No match for $effectType. allAppliedEffect: ${list.map((e) => '${e.effectType}(status=${e.status})').join(', ')}');
      return null;
    }
    final effect = filtered.first;
    var gift = await _storeLocal.getGiftById(effect.itemId);
    if (gift == null) {
      for (final g in fallbackGifts) {
        if (g.id == effect.itemId) {
          gift = g;
          break;
        }
      }
    }
    if (gift == null) {
      debugPrint('[AppliedEffect] Gift not found for itemId=${effect.itemId}');
      return null;
    }
    // Try animation, thumbnailImage, icon - use first valid http/https URL
    // (icon can be name like "Golden Red" instead of URL)
    final candidates = [
      gift.animation.trim(),
      gift.thumbnailImage.trim(),
      gift.icon.trim(),
    ];
    for (final c in candidates) {
      if (c.isEmpty) continue;
      if (c.startsWith('http://') || c.startsWith('https://')) return c;
    }
    debugPrint('[AppliedEffect] No valid URL for gift ${gift.id} (icon=${gift.icon}, thumb=${gift.thumbnailImage}, anim=${gift.animation})');
    return null;
  }
}

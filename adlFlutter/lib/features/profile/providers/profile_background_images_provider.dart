import 'dart:convert';

import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:state_notifier/state_notifier.dart';

const _prefix = 'profile_background_images_';

/// Persists and provides profile background/cover images (gallery/camera uploads).
/// Used for the big header area - NOT the avatar/DP.
/// 6 slots: cover, photos of life, travel, slot1, slot2, slot3.
/// Non-empty URLs shown in status-style carousel.
class ProfileBackgroundImagesNotifier
    extends StateNotifier<List<String?>> {
  ProfileBackgroundImagesNotifier(this._userId)
      : super(List.filled(6, null)) {
    _load();
  }

  final int _userId;
  static const int slotCount = 6;

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = '$_prefix$_userId';
      final json = prefs.getString(key);
      if (json == null || json.isEmpty) {
        state = List.filled(slotCount, null);
        return;
      }
      final list = jsonDecode(json) as List<dynamic>?;
      final parsed = <String?>[];
      for (var i = 0; i < slotCount; i++) {
        final v = list != null && i < list.length ? list[i] : null;
        parsed.add(v is String && v.isNotEmpty ? v : null);
      }
      while (parsed.length < slotCount) parsed.add(null);
      state = parsed;
    } catch (_) {
      state = List.filled(slotCount, null);
    }
  }

  Future<void> _save(List<String?> urls) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('$_prefix$_userId', jsonEncode(urls));
    } catch (_) {}
  }

  Future<void> setImageAt(int index, String? url) async {
    if (index < 0 || index >= slotCount) return;
    final current = List<String?>.from(state);
    while (current.length < slotCount) current.add(null);
    current[index] = url;
    state = current;
    await _save(current);
  }
}

final profileBackgroundImagesProvider = StateNotifierProvider.family<
    ProfileBackgroundImagesNotifier, List<String?>, int>(
  (ref, userId) => ProfileBackgroundImagesNotifier(userId),
);

/// Non-empty URLs for status-style carousel
List<String> profileBackgroundUrlsForCarousel(List<String?>? slots) {
  if (slots == null) return [];
  return slots.whereType<String>().where((s) => s.isNotEmpty).toList();
}

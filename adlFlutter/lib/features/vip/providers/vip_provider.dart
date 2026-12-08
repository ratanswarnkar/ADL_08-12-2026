import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:state_notifier/state_notifier.dart';

import '../../settings/models/vip_level.dart';
import '../../settings/models/vip_level_identification_model.dart';
import '../../settings/models/vip_level_privileges.dart';
import '../../settings/providers/config_provider.dart';

// StateNotifier for managing current VIP level
class CurrentVIPLevelNotifier extends StateNotifier<int> {
  CurrentVIPLevelNotifier() : super(1); // Default to first level

  void setCurrentLevel(int levelId) {
    state = levelId;
  }
}

final currentVIPLevelProvider = StateNotifierProvider<CurrentVIPLevelNotifier, int>((ref) {
  return CurrentVIPLevelNotifier();
});

final vipProvider = Provider<VIPProvider>((ref) {
  return VIPProvider(ref);
});

class VIPProvider {
  final Ref ref;

  VIPProvider(this.ref);


  // Get all VIP levels (from config provider)
  List<VIPLevelsModel> vipLevels() {
    return ref.read(vipLevelProvider);
  }

  // Get specific VIP level by ID
  VIPLevelsModel? getVIPLevelById(int id) {
    final levels = vipLevels();
    if (levels.isEmpty) return null;

    try {
      return levels.firstWhere((level) => level.id == id);
    } catch (_) {
      // If the requested level ID does not exist, gracefully fall back
      // to the first available level instead of throwing.
      return levels.first;
    }
  }

  // Get identification for a specific VIP level
  List<VIPLevelIdentificationModel> getVIPLevelIdentification(int levelId) {
    final vipIdentification = ref.read(vipLevelIdentifierProvider);
    return vipIdentification
        .where((ident) => ident.levelId == levelId && ident.status == 1)
        .toList();
  }

  // Get all VIP privileges
  List<VIPLevelPrivileges> getVIPPrivileges() {
    final vipPrivilege = ref.read(vipLevelPrivilegeProvider);
    return vipPrivilege.where((e) => e.status == 1).toList();
  }

  int getMaxVIPPrivileges() {
    final levels = vipLevels();
    if (levels.isEmpty) return 0;
    return levels.length;
  }

  // Get VIP privileges for a specific level
  List<dynamic> getVIPLevelPrivileges(int levelId) {
    final level = getVIPLevelById(levelId);
    if (level == null) return [];
    final levelPrev= jsonDecode(level.availblePrivillages.toString());
    return levelPrev;
  }

  // Current level management
  int getCurrentLevel() {
    return ref.read(currentVIPLevelProvider);
  }

  void setCurrentLevel(int levelId) {
    ref.read(currentVIPLevelProvider.notifier).setCurrentLevel(levelId);
  }

  /// List wheel index for a VIP level id (falls back to 0).
  int indexForLevelId(int levelId) {
    final levels = vipLevels();
    if (levels.isEmpty) return 0;
    final idx = levels.indexWhere((level) => level.id == levelId);
    return idx >= 0 ? idx : 0;
  }

  /// VIP level id at list index (null if out of range / missing id).
  int? levelIdAtIndex(int index) {
    final levels = vipLevels();
    if (index < 0 || index >= levels.length) return null;
    return levels[index].id;
  }

  // Get current level identification (convenience method)
  List<VIPLevelIdentificationModel> getCurrentLevelIdentification() {
    return getVIPLevelIdentification(getCurrentLevel());
  }

  // Get current level privileges (convenience method)
  List<dynamic> getCurrentLevelPrivileges() {
    return getVIPLevelPrivileges(getCurrentLevel());
  }

  // Get current VIP level model
  VIPLevelsModel? getCurrentVIPLevel() {
    return getVIPLevelById(getCurrentLevel());
  }

  /// Find the "VIP Frame" identification image for a given level.
  /// Looks for an identification whose name contains "frame" (case-insensitive).
  String? getVIPFrameImage(int levelId) {
    final identifications = getVIPLevelIdentification(levelId);
    if (identifications.isEmpty) return null;
    for (final ident in identifications) {
      final name = (ident.identificationName ?? '').toLowerCase();
      if (name.contains('frame')) {
        return ident.identificationImage;
      }
    }
    return null;
  }

  /// Find the "VIP Bubble" identification image for a given level.
  /// Looks for an identification whose name contains "bubble" (case-insensitive).
  /// Used for room chat messages - VIP users' messages appear inside their VIP bubble.
  String? getVIPBubbleImage(int levelId) {
    final identifications = getVIPLevelIdentification(levelId);
    if (identifications.isEmpty) return null;
    for (final ident in identifications) {
      final name = (ident.identificationName ?? '').toLowerCase();
      if (name.contains('bubble')) {
        return ident.identificationImage;
      }
    }
    return null;
  }

  /// Find the "VIP Entry Effect" identification image for a given level.
  /// Looks for an identification whose name contains "entry" or "animation" (case-insensitive).
  /// Used when user joins room - shows VIP entry effect with profile pic and name in center.
  String? getVIPEntryEffectImage(int levelId) {
    final identifications = getVIPLevelIdentification(levelId);
    if (identifications.isEmpty) return null;
    for (final ident in identifications) {
      final name = (ident.identificationName ?? '').toLowerCase();
      if (name.contains('entry') || name.contains('animation')) {
        return ident.identificationImage;
      }
    }
    return null;
  }

  /// Find the "VIP Tag" identification image for a given level.
  /// Looks for an identification whose name contains "tag" (case-insensitive).
  /// Used next to UID in profile - shows VIP badge/tag.
  /// Falls back to: frame -> levelImage.
  String? getVIPTagImage(int levelId) {
    final identifications = getVIPLevelIdentification(levelId);
    for (final ident in identifications) {
      final name = (ident.identificationName ?? '').toLowerCase();
      if (name.contains('tag')) {
        return ident.identificationImage;
      }
    }
    // Fallback: try frame image (some configs use frame for tag)
    final frameUrl = getVIPFrameImage(levelId);
    if (frameUrl != null && frameUrl.trim().isNotEmpty) return frameUrl;
    // Fallback: level badge image
    final level = getVIPLevelById(levelId);
    return level?.levelImage;
  }
}
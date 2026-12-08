import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/features/auth/data_source/auth_local_data_source.dart';
import 'package:grandMastii/features/auth/models/applied_effect.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/store/data_source/store_local_data_source.dart';
import '../repository/apply_effect_repository.dart';
import '../utils/effect_type_mapper.dart';
import 'applied_effect_provider.dart';

/// Controller for apply/wear gift. Kept separate so other features are not affected.
final applyEffectControllerProvider =
    Provider<ApplyEffectController>((ref) => ApplyEffectController(ref));

class ApplyEffectController {
  final Ref ref;
  final ApplyEffectRepository _repository = ApplyEffectRepository();
  final AuthLocalDataSource _authLocal = AuthLocalDataSource();
  final StoreLocalDataSource _storeLocal = StoreLocalDataSource();

  ApplyEffectController(this.ref);

  /// Apply/wear a purchased gift. effectType derived from gift category.
  Future<bool> applyEffect({
    required int userId,
    required int itemId,
  }) async {
    final effectType = await _getEffectTypeForItem(itemId);
    if (effectType == null) return false;

    final apiResponse = await _repository.applyEffect(
      userId: userId,
      itemId: itemId,
      effectType: effectType,
    );

    if (apiResponse.isSuccess && apiResponse.data != null) {
      // 1. Try to get allAppliedEffect from API response
      List<AppliedEffect>? newEffects = _parseAllAppliedEffectFromResponse(apiResponse.data!);
      if (newEffects == null) {
        // 2. API didn't return it - update local user optimistically
        final currentUser = await _authLocal.getCurrentUser();
        if (currentUser != null && currentUser.id == userId) {
          final added = AppliedEffect(
            id: 0,
            userId: userId,
            itemId: itemId,
            effectType: effectType,
            appliedAt: DateTime.now().toIso8601String(),
            status: 1,
          );
          final existing = currentUser.allAppliedEffect ?? [];
          final updated = [
            ...existing.where((e) {
              final t = e.effectType.toLowerCase();
              if (effectType.toLowerCase().contains('entry')) {
                return !t.contains('entry') && !t.contains('entrance');
              }
              if (effectType.toLowerCase().contains('frame')) {
                return !t.contains('frame');
              }
              return t != effectType.toLowerCase();
            }),
            added,
          ];
          newEffects = updated;
          await _authLocal.saveUser(currentUser.copyWith(allAppliedEffect: newEffects));
        }
      } else {
        // 3. API returned it - save to local user
        final currentUser = await _authLocal.getCurrentUser();
        if (currentUser != null && currentUser.id == userId) {
          await _authLocal.saveUser(currentUser.copyWith(allAppliedEffect: newEffects));
        }
      }
      ref.invalidate(localUserProvider);
      ref.invalidate(appliedFrameForUserProvider);
      ref.invalidate(appliedEntryEffectForUserProvider);
      ref.invalidate(appliedEntryEffectFromEffectsProvider);
      await ref.read(localUserProvider.future);
      return true;
    }
    return false;
  }

  List<AppliedEffect>? _parseAllAppliedEffectFromResponse(Map<String, dynamic> data) {
    var raw = data['allAppliedEffect'] ?? data['all_applied_effect'] ?? data['data'];
    if (raw is Map) {
      raw = raw['allAppliedEffect'] ?? raw['all_applied_effect'];
    }
    if (raw == null) return null;
    List<dynamic>? list;
    if (raw is List) {
      list = raw;
    } else if (raw is String) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) list = decoded;
      } catch (_) {}
    }
    if (list == null || list.isEmpty) return null;
    final result = <AppliedEffect>[];
    for (final e in list) {
      if (e is Map<String, dynamic>) {
        try {
          result.add(AppliedEffect.fromJson(e));
        } catch (_) {}
      }
    }
    return result.isEmpty ? null : result;
  }

  Future<String?> _getEffectTypeForItem(int itemId) async {
    final gift = await _storeLocal.getGiftById(itemId);
    if (gift == null) return null;
    final category = await _storeLocal.getCategoryById(gift.categoryId);
    if (category == null) return null;
    return EffectTypeMapper.getEffectTypeForCategoryName(category.name);
  }
}

import 'package:grandMastii/core/api/models/api_response.dart';
import '../data_source/apply_effect_remote_data_source.dart';

/// Repository for apply/wear gift effect.
/// Kept separate so other features are not affected.
class ApplyEffectRepository {
  final ApplyEffectRemoteDataSource _remoteDataSource =
      ApplyEffectRemoteDataSource();

  Future<ApiResponse<Map<String, dynamic>>> applyEffect({
    required int userId,
    required int itemId,
    required String effectType,
  }) async {
    return _remoteDataSource.applyEffect(
      userId: userId,
      itemId: itemId,
      effectType: effectType,
    );
  }
}

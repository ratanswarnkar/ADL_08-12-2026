import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/api/api_client.dart';
import '../../../../core/api/api_config.dart';
import '../../../../core/api/models/api_response.dart';
import '../models/spin_game_model.dart';
import '../models/dice_game_model.dart';

final liveGameApiServiceProvider = Provider<LiveGameApiService>((ref) {
  return LiveGameApiService();
});

/// REST API Client for Live Games
class LiveGameApiService {
  final ApiClient _api = ApiClient.instance;

  // ==========================================
  // 1. CARD GAME (Teen Patti Lucky 3)
  // ==========================================
  Future<ApiResponse<Map<String, dynamic>>> getCardGameConfig() async {
    return await _api.get<Map<String, dynamic>>(ApiConfig.cardGameGetConfig);
  }

  Future<ApiResponse<Map<String, dynamic>>> getCardGameLastTen() async {
    return await _api.get<Map<String, dynamic>>(ApiConfig.cardGameGetLastTen);
  }

  Future<ApiResponse<Map<String, dynamic>>> getCardGameUserHistory(int userId) async {
    return await _api.get<Map<String, dynamic>>(ApiConfig.cardGameGetUserHistory(userId));
  }

  // ==========================================
  // 2. GREEDY ROULETTE
  // ==========================================
  Future<ApiResponse<Map<String, dynamic>>> getGreedyConfig() async {
    return await _api.get<Map<String, dynamic>>(ApiConfig.greedyGetConfig);
  }

  Future<ApiResponse<Map<String, dynamic>>> getGreedyAll() async {
    return await _api.get<Map<String, dynamic>>(ApiConfig.greedyGetAll);
  }

  Future<ApiResponse<Map<String, dynamic>>> getGreedyLastTen() async {
    return await _api.get<Map<String, dynamic>>(ApiConfig.greedyGetAll);
  }

  Future<ApiResponse<Map<String, dynamic>>> getGreedyUserHistory(int userId) async {
    return await _api.get<Map<String, dynamic>>(ApiConfig.greedyGetUserHistory(userId));
  }

  // ==========================================
  // 3. LUCKY SPIN WHEEL
  // ==========================================
  Future<List<SpinItem>> getSpinItems(int tier) async {
    final response = await _api.get<Map<String, dynamic>>(ApiConfig.spinGetItems(tier));
    if (response.isSuccess && response.data != null) {
      final items = response.data!['items'] as List<dynamic>? ?? [];
      return items.map((e) => SpinItem.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    }
    return [];
  }

  Future<SpinPlayResult> playSpin({
    required int userId,
    required int tier,
    required List<SpinItem> currentItems,
  }) async {
    final response = await _api.post<Map<String, dynamic>>(
      ApiConfig.spinPlay,
      data: {'userId': userId, 'tier': tier},
    );

    if (response.isSuccess && response.data != null) {
      return SpinPlayResult.fromJson(response.data!, currentItems);
    }

    return SpinPlayResult(
      err: true,
      msg: response.error?.message ?? 'Failed to play spin wheel.',
    );
  }

  Future<List<SpinHistoryItem>> getSpinHistory(int userId) async {
    final response = await _api.get<Map<String, dynamic>>(ApiConfig.spinGetUserHistory(userId));
    if (response.isSuccess && response.data != null) {
      final history = response.data!['history'] as List<dynamic>? ?? [];
      return history.map((e) => SpinHistoryItem.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    }
    return [];
  }

  // ==========================================
  // 4. LUCKY DICE ROLL
  // ==========================================
  Future<DiceRollResult> playDiceGame({
    required int userId,
    required int betAmount,
    required String guessType, // 'under' | 'lucky' | 'over' | 'exact'
    int? targetNumber,
  }) async {
    final response = await _api.post<Map<String, dynamic>>(
      ApiConfig.dicePlayGame,
      data: {
        'userId': userId,
        'betAmount': betAmount,
        'guessType': guessType,
        if (targetNumber != null) 'targetNumber': targetNumber,
      },
    );

    if (response.isSuccess && response.data != null) {
      return DiceRollResult.fromJson(response.data!);
    }

    return DiceRollResult(
      isWin: false,
      msg: response.error?.message ?? 'Failed to roll dice.',
      dice1: 1,
      dice2: 1,
      sum: 2,
      betAmount: betAmount,
      winAmount: 0,
      multiplier: 0.0,
      remainingGolds: 0,
    );
  }

  Future<List<DiceHistoryItem>> getDiceHistory(int userId) async {
    final response = await _api.get<Map<String, dynamic>>(ApiConfig.diceGetUserHistory(userId));
    if (response.isSuccess && response.data != null) {
      final history = response.data!['history'] as List<dynamic>? ?? [];
      return history.map((e) => DiceHistoryItem.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    }
    return [];
  }
}

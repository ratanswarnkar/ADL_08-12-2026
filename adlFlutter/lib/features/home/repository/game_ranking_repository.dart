import 'dart:convert';
import 'package:http/http.dart' as http;
// Import paths ko apne project ke hisaab se check kar lein
import 'package:grandMastii/core/api/api_config.dart';

import '../models/game_ranking_model.dart';

class LeaderboardRepository {
  Future<List<LeaderboardUser>> fetchLeaderboard({
    required String filter, // 'day' or 'week'
    required String type, // 'ludo' or 'chess'
  }) async {
    // ApiConfig se base URL aur endpoint ko join kar rahe hain
    final String fullUrl =
        '${ApiConfig.baseUrlByEnvironment}${ApiConfig.gameLeaderboard}';

    // Query parameters add kar rahe hain
    final uri = Uri.parse(
      fullUrl,
    ).replace(queryParameters: {'filter': filter, 'type': type});

    try {
      final response = await http.get(
        uri,
        headers: ApiConfig.defaultHeaders, // Common headers use kar rahe hain
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
        final List<dynamic> data = jsonResponse['data'] ?? [];

        return data.map((user) => LeaderboardUser.fromJson(user)).toList();
      } else {
        throw Exception(
          ApiConfig.serverError,
        ); // ApiConfig ka error message use kar rahe hain
      }
    } catch (e) {
      throw Exception(ApiConfig.networkError);
    }
  }
}

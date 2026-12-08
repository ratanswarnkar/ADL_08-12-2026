import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/core/api/api_config.dart';

import '../models/crate_live_user_model.dart';

class LiveRepository {
  final Dio _dio = Dio();

  Future<LiveStartResponse?> startLive(int userId) async {
    try {
      final response = await _dio.post(
        "${ApiConfig.baseUrlByEnvironment}live/start-live",
        // 'https://staging-api.example.com/api/live/start-live',
        data: {'userId': userId},
      );

      if (response.statusCode == 200) {
        return LiveStartResponse.fromJson(response.data);
      }
      return null;
    } catch (e) {
      print('Error starting live: $e');
      return null;
    }
  }
}

final liveRepositoryProvider = Provider((ref) => LiveRepository());

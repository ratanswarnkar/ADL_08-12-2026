import 'package:flutter/foundation.dart';

import '../helper/network/base_api_services.dart';
import '../helper/network/network_api_services.dart';
import '../res/api_urls.dart';

class CreateJoinRepo {
  final BaseApiServices _apiServices = NetworkApiServices();

  Future<ApiResponse<dynamic>> createRoomApi(dynamic data) async {
    try {
      dynamic res = await _apiServices.getPostApiResponse(
        ApiUrls.createRoomUrl,
        data,
      );
      if (res is ApiResponse) return res;
      return ApiResponse.fromMap(res, 200);
    } catch (e) {
      if (kDebugMode) {
        print('Error occurred during createRoomApi: $e');
      }
      rethrow;
    }
  }

  Future<ApiResponse<dynamic>> joinRoomApi(dynamic data) async {
    try {
      dynamic res = await _apiServices.getPostApiResponse(
        ApiUrls.joinRoomUrl,
        data,
      );
      if (res is ApiResponse) return res;
      return ApiResponse.fromMap(res, 200);
    } catch (e) {
      if (kDebugMode) {
        print('Error occurred during JoinRoomApi: $e');
      }
      rethrow;
    }
  }

  Future<ApiResponse<dynamic>> cancelRoomApi(dynamic data) async {
    try {
      dynamic res = await _apiServices.getPostApiResponse(
        ApiUrls.cancelRoomUrl,
        data,
      );
      return ApiResponse(statusCode: res.statusCode, message: res.message);
    } catch (e) {
      if (kDebugMode) {
        print('Error occurred during cancelRoomApi: $e');
      }
      rethrow;
    }
  }
}

import 'package:flutter/foundation.dart';

import '../helper/network/base_api_services.dart';
import '../helper/network/network_api_services.dart';
import '../res/api_urls.dart';
import 'model/buy_coins_list_model.dart';
import 'model/get_coin_value_model.dart';
import 'model/profile_model.dart';
import 'model/transaction_history_model.dart';

class AuthRepository {
  final BaseApiServices _apiServices = NetworkApiServices();

  Future<ApiResponse<dynamic>> loginApi(dynamic data) async {
    try {
      final response = await _apiServices.getPostApiResponse(
        ApiUrls.loginUrl,
        data,
      );

      return ApiResponse.fromMap(response.data, response.statusCode);
    } catch (e) {
      if (kDebugMode) {
        print('Error during loginApi: $e');
      }
      rethrow;
    }
  }

  // verifyOtpApi
  Future<ApiResponse<dynamic>> verifyOtpApi(String number, String otp) async {
    final data = {"mobile": number, "otp": otp};

    try {
      final response = await _apiServices.getPostApiResponse(
        ApiUrls.verifyUrl,
        data,
      );

      return ApiResponse.fromMap(response.data, response.statusCode);
    } catch (e) {
      if (kDebugMode) {
        print('Error during verifyOtpApi: $e');
      }
      rethrow;
    }
  }

  Future<ApiResponse<ProfileModel>> profileApi() async {
    final response = await _apiServices.getGetApiResponse(ApiUrls.profileUrl);

    return ApiResponse.fromMap(
      response.data,
      response.statusCode,
      parser: (json) => ProfileModel.fromJson(json),
    );
  }

  Future<ApiResponse<TransactionHistoryModel>> getTransactionHistoryApi({
    required String page,
    required String limit,
  }) async {
    final url = "${ApiUrls.getTransactionUrl}page=$page&limit=$limit";

    final response = await _apiServices.getGetApiResponse(url);
    print("dwhjdhjwkndml/s${response.data}");

    return ApiResponse<TransactionHistoryModel>.fromMap(
      response.data,
      response.statusCode ?? 200,
      parser: (json) {
        return TransactionHistoryModel.fromJson(json as Map<String, dynamic>);
      },
    );
  }

  Future<ApiResponse<List<BetValueModel>>> buyCoinsListApi() async {
    final response = await _apiServices.getGetApiResponse(ApiUrls.betValueUrl);

    return ApiResponse.fromMap(
      response.data,
      response.statusCode,
      parser: (json) =>
          (json as List? ?? []).map((e) => BetValueModel.fromJson(e)).toList(),
    );
  }

  Future<ApiResponse<List<GetCoinValueModel>>> getCoinsValueApi() async {
    final response = await _apiServices.getGetApiResponse(
      ApiUrls.getCoinsValueUrl,
    );

    return ApiResponse.fromMap(
      response.data,
      response.statusCode,
      parser: (json) => (json as List? ?? [])
          .map((e) => GetCoinValueModel.fromJson(e))
          .toList(),
    );
  }

  Future<ApiResponse<dynamic>> updateProfileAPi(dynamic data) async {
    try {
      final response = await _apiServices.getPostApiResponse(
        ApiUrls.updateProfileUrl,
        data,
      );

      return ApiResponse.fromMap(response.data, response.statusCode);
    } catch (e) {
      if (kDebugMode) {
        print('Error during updateProfileAPi: $e');
      }
      rethrow;
    }
  }
}

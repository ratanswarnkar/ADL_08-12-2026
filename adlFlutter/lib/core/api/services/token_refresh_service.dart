import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import '../api_config.dart';
import 'token_service.dart';

/// Service to handle token refresh with the backend
class TokenRefreshService {
  final Dio _dio;
  final TokenService _tokenService;
  final Logger _logger;

  TokenRefreshService({
    required Dio dio,
    required TokenService tokenService,
    Logger? logger,
  }) : _dio = dio,
       _tokenService = tokenService,
       _logger = logger ?? Logger();

  /// Refresh the access token using the refresh token
  Future<bool> refreshAccessToken() async {
    try {
      _logger.i('Attempting to refresh access token...');

      final refreshToken = await _tokenService.getRefreshToken();

      if (refreshToken == null || refreshToken.isEmpty) {
        _logger.e('No refresh token available');
        return false;
      }

      // Make refresh token request
      final response = await _dio.post<Map<String, dynamic>>(
        ApiConfig.refreshToken,
        data: {'refreshToken': refreshToken},
        options: Options(headers: {'Content-Type': 'application/json'}),
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data!;

        // Extract new tokens
        final newAccessToken = data['accessToken'] as String?;
        final newRefreshToken = data['refreshToken'] as String?;
        final tokenType = data['tokenType'] as String? ?? 'Bearer';
        final expiresIn = data['expiresIn'] as String? ?? '15m';

        if (newAccessToken != null && newRefreshToken != null) {
          // Pehle purani userId nikal lo taaki wo refresh ke baad delete na ho jaye
          final currentUserId = await _tokenService.getUserId();

          // Store new tokens with the SAME userId
          await _tokenService.storeTokens(
            accessToken: newAccessToken,
            refreshToken: newRefreshToken,
            userId: currentUserId ?? '', // Purani ID pass karo
            tokenType: tokenType,
            expiresIn: expiresIn,
          );

          _logger.i('Access token refreshed successfully');
          return true;
        } else {
          _logger.e('Invalid token refresh response - missing tokens');
          return false;
        }
      } else {
        _logger.e('Token refresh failed with status: ${response.statusCode}');
        return false;
      }
    } on DioException catch (e) {
      _logger.e('DioException during token refresh: ${e.message}');

      // If refresh token is invalid (401/403), clear all tokens
      if (e.response?.statusCode == 401 || e.response?.statusCode == 403) {
        _logger.w('Refresh token invalid - clearing all tokens');
        await _tokenService.clearTokens();
      }

      return false;
    } catch (e) {
      _logger.e('Unexpected error during token refresh: $e');
      return false;
    }
  }

  /// Check if token refresh is needed and refresh if necessary
  Future<bool> ensureValidToken() async {
    try {
      // Check if access token exists
      final hasAccess = await _tokenService.hasValidTokens();
      if (!hasAccess) {
        _logger.w('No valid tokens available');
        return false;
      }

      // Check if token needs refresh
      // final needsRefresh = await _tokenService.needsRefresh();

      // if (needsRefresh) {
      //   // If no refresh token is available, proceed with existing access token
      //   final refreshToken = await _tokenService.getRefreshToken();
      //   if (refreshToken == null || refreshToken.isEmpty) {
      //     _logger.w('No refresh token available; proceeding with existing access token');
      //     return true;
      //   }
      //   _logger.i('Token needs refresh, attempting refresh...');
      //   return await refreshAccessToken();
      // }
      //
      // // Token is still valid
      return true;
    } catch (e) {
      _logger.e('Error ensuring valid token: $e');
      return false;
    }
  }
}

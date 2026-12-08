//
//
//
// import 'dart:async';
// import 'package:logger/logger.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// /// Service for managing JWT tokens with automatic refresh
// /// Handles access tokens (15 min) and refresh tokens (7 days)
// /// Implements single session - new device login invalidates old tokens
// class TokenService {
//   static final TokenService _instance = TokenService._internal();
//   factory TokenService() => _instance;
//   TokenService._internal();
//
//   final Logger _logger = Logger();
//
//   // Storage keys
//   static const String _accessTokenKey = 'access_token';
//   static const String _refreshTokenKey = 'refresh_token';
//   static const String _tokenTypeKey = 'token_type';
//   static const String _expiresInKey = 'expires_in';
//   static const String _tokenExpiryKey = 'token_expiry';
//
//   Timer? _refreshTimer;
//
//   /// Store JWT tokens from login/verify OTP response
//   Future<void> storeTokens({
//     required String accessToken,
//     required String refreshToken,
//     String tokenType = 'Bearer',
//     String expiresIn = '15m',
//   }) async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//
//       // Store tokens
//       await prefs.setString(_accessTokenKey, accessToken);
//       await prefs.setString(_refreshTokenKey, refreshToken);
//       await prefs.setString(_tokenTypeKey, tokenType);
//       await prefs.setString(_expiresInKey, expiresIn);
//
//
//     } catch (e) {
//       _logger.e('Error storing tokens: $e');
//       rethrow;
//     }
//   }
//
//   /// Get the current access token
//   Future<String?> getAccessToken() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       return prefs.getString(_accessTokenKey);
//     } catch (e) {
//       _logger.e('Error getting access token: $e');
//       return null;
//     }
//   }
//
//   /// Get the current refresh token
//   Future<String?> getRefreshToken() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       return prefs.getString(_refreshTokenKey);
//     } catch (e) {
//       _logger.e('Error getting refresh token: $e');
//       return null;
//     }
//   }
//
//   /// Get the token type (usually "Bearer")
//   Future<String> getTokenType() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       return prefs.getString(_tokenTypeKey) ?? 'Bearer';
//     } catch (e) {
//       _logger.e('Error getting token type: $e');
//       return 'Bearer';
//     }
//   }
//
//   // /// Check if access token is expired or about to expire (within 2 minutes)
//   // Future<bool> isAccessTokenExpired() async {
//   //   try {
//   //     final accessToken = await getAccessToken();
//   //     if (accessToken == null) return true;
//   //
//   //     // Check if token is expired using jwt_decoder
//   //     // return JwtDecoder.isExpired(accessToken);
//   //   } catch (e) {
//   //     _logger.e('Error checking token expiry: $e');
//   //     return true;
//   //   }
//   // }
//
//   /// Check if access token needs refresh (within 2 minutes of expiry)
//   // Future<bool> needsRefresh() async {
//   //   try {
//   //     final accessToken = await getAccessToken();
//   //     if (accessToken == null) return true;
//   //
//   //     final expiryDate = JwtDecoder.getExpirationDate(accessToken);
//   //     final now = DateTime.now();
//   //     final difference = expiryDate.difference(now);
//   //
//   //     // Refresh if token expires in less than 2 minutes
//   //     return difference.inMinutes < 2;
//   //   } catch (e) {
//   //     _logger.e('Error checking if token needs refresh: $e');
//   //     return true;
//   //   }
//   // }
//   //
//   // /// Get remaining time until token expiry
//   // Future<Duration?> getTimeUntilExpiry() async {
//   //   try {
//   //     final accessToken = await getAccessToken();
//   //     if (accessToken == null) return null;
//   //
//   //     final expiryDate = JwtDecoder.getExpirationDate(accessToken);
//   //     final now = DateTime.now();
//   //
//   //     return expiryDate.difference(now);
//   //   } catch (e) {
//   //     _logger.e('Error getting time until expiry: $e');
//   //     return null;
//   //   }
//   // }
//
//   /// Clear all tokens (logout)
//   Future<void> clearTokens() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//
//       await prefs.remove(_accessTokenKey);
//       await prefs.remove(_refreshTokenKey);
//       await prefs.remove(_tokenTypeKey);
//       await prefs.remove(_expiresInKey);
//       await prefs.remove(_tokenExpiryKey);
//
//       // Cancel any scheduled refresh
//       _refreshTimer?.cancel();
//       _refreshTimer = null;
//
//       _logger.i('All tokens cleared');
//     } catch (e) {
//       _logger.e('Error clearing tokens: $e');
//     }
//   }
//
//   /// Check if user has access token
//   Future<bool> hasAccessToken() async {
//     try {
//       final accessToken = await getAccessToken();
//       return accessToken != null && accessToken.isNotEmpty;
//     } catch (e) {
//       _logger.e('Error checking access token: $e');
//       return false;
//     }
//   }
//
//   /// Check if user has valid tokens
//   Future<bool> hasValidTokens() async {
//     try {
//       final accessToken = await getAccessToken();
//       // Consider session valid if we have an access token.
//       // Some flows may not issue refresh tokens; interceptor should still send access token.
//       return accessToken != null && accessToken.isNotEmpty;
//     } catch (e) {
//       _logger.e('Error checking token validity: $e');
//       return false;
//     }
//   }
//
//   // /// Decode and get token payload
//   // Map<String, dynamic>? decodeToken(String token) {
//   //   try {
//   //     return JwtDecoder.decode(token);
//   //   } catch (e) {
//   //     _logger.e('Error decoding token: $e');
//   //     return null;
//   //   }
//   // }
//
//   /// Get user ID from access token
//   // Future<int?> getUserIdFromToken() async {
//   //   try {
//   //     final accessToken = await getAccessToken();
//   //     if (accessToken == null) return null;
//   //
//   //     final decoded = decodeToken(accessToken);
//   //     return decoded?['userId'] as int?;
//   //   } catch (e) {
//   //     _logger.e('Error getting user ID from token: $e');
//   //     return null;
//   //   }
//   // }
//
//   /// Calculate token expiry from JWT
//   // DateTime _calculateTokenExpiry(String token) {
//   //   try {
//   //     return JwtDecoder.getExpirationDate(token);
//   //   } catch (e) {
//   //     _logger.e('Error calculating token expiry: $e');
//   //     // Fallback: assume 15 minutes from now
//   //     return DateTime.now().add(const Duration(minutes: 15));
//   //   }
//   // }
//
//   /// Schedule automatic token refresh
//   /// Refreshes 2 minutes before expiry
//   // void _scheduleTokenRefresh() {
//   //   _refreshTimer?.cancel();
//   //
//   //   getTimeUntilExpiry().then((duration) {
//   //     if (duration == null || duration.isNegative) {
//   //       _logger.w('Token already expired or invalid');
//   //       return;
//   //     }
//   //
//   //     // Schedule refresh 2 minutes before expiry
//   //     final refreshIn = duration - const Duration(minutes: 2);
//   //
//   //     if (refreshIn.isNegative) {
//   //       _logger.w('Token expires very soon, refresh immediately');
//   //       // Token expires in less than 2 minutes, trigger refresh callback
//   //       _onTokenNeedsRefresh?.call();
//   //       return;
//   //     }
//   //
//   //     _logger.i('Token refresh scheduled in ${refreshIn.inMinutes} minutes');
//   //
//   //     _refreshTimer = Timer(refreshIn, () {
//   //       _logger.i('Auto-refresh timer triggered');
//   //       _onTokenNeedsRefresh?.call();
//   //     });
//   //   });
//   // }
//
//   /// Callback when token needs refresh
//   void Function()? _onTokenNeedsRefresh;
//
//   /// Set callback for token refresh
//   void setTokenRefreshCallback(void Function() callback) {
//     _onTokenNeedsRefresh = callback;
//   }
//
//   /// Cancel any scheduled refresh timers
//   void cancelRefreshTimer() {
//     _refreshTimer?.cancel();
//     _refreshTimer = null;
//   }
//
//   /// Get formatted authorization header value
//   Future<String?> getAuthorizationHeader() async {
//     final token = await getAccessToken();
//     if (token == null) return null;
//
//     final tokenType = await getTokenType();
//     return '$tokenType $token';
//   }
// }
import 'dart:async';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Service for managing JWT tokens with automatic refresh
class TokenService {
  static final TokenService _instance = TokenService._internal();
  factory TokenService() => _instance;
  TokenService._internal();

  final Logger _logger = Logger();

  // Storage keys
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _tokenTypeKey = 'token_type';
  static const String _expiresInKey = 'expires_in';
  static const String _tokenExpiryKey = 'token_expiry';
  static const String _userIdKey = 'user_id'; // <--- Nayi key add ki

  Timer? _refreshTimer;

  /// Store JWT tokens AND User ID
  Future<void> storeTokens({
    required String accessToken,
    required String refreshToken,
    required String userId, // <--- UserId yahan mangna zaroori hai
    String tokenType = 'Bearer',
    String expiresIn = '15m',
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setString(_accessTokenKey, accessToken);
      await prefs.setString(_refreshTokenKey, refreshToken);
      await prefs.setString(_userIdKey, userId); // <--- UserId save kiya
      await prefs.setString(_tokenTypeKey, tokenType);
      await prefs.setString(_expiresInKey, expiresIn);

      _logger.i('Tokens and UserId stored successfully');
    } catch (e) {
      _logger.e('Error storing tokens: $e');
      rethrow;
    }
  }

  /// ✅ Naya method: User ID nikalne ke liye
  Future<String?> getUserId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_userIdKey);
    } catch (e) {
      _logger.e('Error getting user ID: $e');
      return null;
    }
  }

  /// Get the current access token
  Future<String?> getAccessToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_accessTokenKey);
    } catch (e) {
      _logger.e('Error getting access token: $e');
      return null;
    }
  }

  /// Get the current refresh token
  Future<String?> getRefreshToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_refreshTokenKey);
    } catch (e) {
      _logger.e('Error getting refresh token: $e');
      return null;
    }
  }

  /// Get the token type (usually "Bearer")
  Future<String> getTokenType() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_tokenTypeKey) ?? 'Bearer';
    } catch (e) {
      _logger.e('Error getting token type: $e');
      return 'Bearer';
    }
  }

  /// Clear all tokens (logout)
  Future<void> clearTokens() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      await prefs.remove(_accessTokenKey);
      await prefs.remove(_refreshTokenKey);
      await prefs.remove(_userIdKey); // <--- UserId bhi clear karo
      await prefs.remove(_tokenTypeKey);
      await prefs.remove(_expiresInKey);
      await prefs.remove(_tokenExpiryKey);

      _refreshTimer?.cancel();
      _refreshTimer = null;

      _logger.i('All tokens and UserId cleared');
    } catch (e) {
      _logger.e('Error clearing tokens: $e');
    }
  }

  Future<bool> hasAccessToken() async {
    final accessToken = await getAccessToken();
    return accessToken != null && accessToken.isNotEmpty;
  }

  Future<bool> hasValidTokens() async {
    final accessToken = await getAccessToken();
    return accessToken != null && accessToken.isNotEmpty;
  }

  void Function()? _onTokenNeedsRefresh;

  void setTokenRefreshCallback(void Function() callback) {
    _onTokenNeedsRefresh = callback;
  }

  void cancelRefreshTimer() {
    _refreshTimer?.cancel();
    _refreshTimer = null;
  }

  Future<String?> getAuthorizationHeader() async {
    final token = await getAccessToken();
    if (token == null) return null;
    final tokenType = await getTokenType();
    return '$tokenType $token';
  }
}

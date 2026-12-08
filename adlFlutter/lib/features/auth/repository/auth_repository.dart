import '../../../core/api/models/api_response.dart';
import '../../../core/api/services/push_notification_service.dart';
import '../../../core/api/services/token_service.dart';
import '../../../core/database/database_manager.dart';
import '../../../core/utils/location_service.dart';
import '../../settings/data_source/config_local_data_source.dart';
import '../../profile/repository/profile_repository.dart';
import '../../user_level/repository/user_level_repository.dart';
import '../data_source/auth_local_data_source.dart';
import '../data_source/auth_remote_data_source.dart';
import '../models/google_signin_response.dart';
import '../models/register_request.dart';
import '../models/register_response.dart';
import '../models/user_data.dart';

class AuthRepository {
  final AuthRemoteDataSource _remoteDataSource = AuthRemoteDataSource();
  final AuthLocalDataSource _localDataSource = AuthLocalDataSource();
  final TokenService _tokenService = TokenService();
  final ProfileRepository _profileRepository = ProfileRepository();
  final PushNotificationService _pushService = PushNotificationService.instance;

  /// Check Google sign-in (only check, don't register)
  Future<ApiResponse<GoogleSignInResponse>> verifiedGoogleSignIn({
    required String idToken,
  }) {
    return _remoteDataSource.verifiedGoogleSignIn(idToken);
  }

  /// Raw verified-auth call (Facebook / WhatsApp OTP). Returns the JSON body.
  Future<Map<String, dynamic>> postVerifiedAuth(
    String path,
    Map<String, dynamic> body,
  ) {
    return _remoteDataSource.postVerifiedAuth(path, body);
  }

  Future<ApiResponse<GoogleSignInResponse>> checkGoogleSignIn({
    required String email,
  }) async {
    return await _remoteDataSource.checkGoogleSignIn(email);
  }

  /// Get FCM token safely
  Future<String?> _getFCMToken() async {
    try {
      // Ensure FCM is initialized
      if (!_pushService.isInitialized) {
        await _pushService.initialize();
      }
      return _pushService.fcmToken ?? await _pushService.refreshFCMToken();
    } catch (e) {
      print('[AuthRepository] Error getting FCM token: $e');
      return null;
    }
  }

  /// Get local user data
  Future<UserData?> getLocalUser() async {
    return await _localDataSource.getCurrentUser();
  }

  /// Send OTP to mobile number
  Future<ApiResponse<Map<String, dynamic>>> sendOtp(String mobile) async {
    return await _remoteDataSource.sendOtp(mobile);
  }

  /// Verify OTP and handle registration if needed
  Future<ApiResponse<RegisterResponse>> handlePhoneSignIn({
    required String mobile,
    required String otp,
    String? name,
    String? photoUrl,
  }) async {
    // Step 1: Get FCM token
    final fcmToken = await _getFCMToken();

    // Step 2: Verify OTP
    final verifyResponse = await _remoteDataSource.verifyOtp(
      mobile,
      otp,
      fcmToken: fcmToken,
    );

    if (!verifyResponse.isSuccess || verifyResponse.data == null) {
      return ApiResponse.error(
        verifyResponse.error ?? ApiError.networkError('Failed to verify OTP'),
      );
    }

    final otpResponse = verifyResponse.requiredData;

    // Step 2: If user exists, return success with token
    if (otpResponse.userExists && otpResponse.accessToken != null) {
      // Store token
      await _tokenService.storeTokens(
        accessToken: otpResponse.accessToken!,
        refreshToken: '',
        tokenType: otpResponse.tokenType ?? 'Bearer',
        userId: otpResponse.data!.id.toString(), // ✅ Pass userId here
      );

      // Fetch and save complete profile data from API
      if (otpResponse.data != null) {
        final userId = otpResponse.data!.id;
        await _localDataSource.clearUserData();
        await _localDataSource.saveUser(otpResponse.data!);
        await _profileRepository.fetchAndSaveProfile(userId, userId);
      }

      // Get the updated profile data from local DB
      final updatedUser = await _localDataSource.getCurrentUser();

      // Convert to RegisterResponse format for consistency
      final registerResponse = RegisterResponse(
        status: true,
        message: otpResponse.message,
        accessToken: otpResponse.accessToken,
        tokenType: otpResponse.tokenType,
        data: updatedUser ?? otpResponse.data,
      );

      return ApiResponse.success(registerResponse);
    }

    // Step 3: User not found - return success but without user data
    // This signals to the UI that user needs to complete registration

    // Return success response but without user data
    // The UI will check if data is null and navigate to register screen
    final registerResponse = RegisterResponse(
      status: true,
      message: otpResponse.message,
      accessToken: null, // No token yet, will be set after registration
      tokenType: null,
      data: null, // No user data - signals need to register
    );

    return ApiResponse.success(registerResponse);
  }

  /// Register a new user (called from register screen)
  Future<ApiResponse<RegisterResponse>> loginWithPassword({
    required String mobile,
    required String password,
  }) async {
    final fcmToken = await _getFCMToken();

    final response = await _remoteDataSource.loginWithPassword(
      mobile: mobile,
      password: password,
      fcmToken: fcmToken,
    );

    /// ❗ IMPORTANT FIX
    if (!response.isSuccess) {
      final errorMessage = response.error?.message ?? "";

      /// 👉 CHECK USER NOT FOUND
      if (errorMessage.toLowerCase().contains("user not found")) {
        return ApiResponse.error(
          ApiError(
            message: errorMessage,
            code: 'USER_NOT_FOUND',
            statusCode: 404,
            details: {
              "shouldRegister": true, // ✅ yahi use hoga
            },
          ),
          404,
        );
      }

      return ApiResponse.error(
        response.error ?? ApiError.networkError("Login failed"),
      );
    }

    final data = response.requiredData;

    /// ✅ token store
    if (data.accessToken != null) {
      await _tokenService.storeTokens(
        accessToken: data.accessToken!,
        refreshToken: '',
        userId: data.data!.id.toString(),
        tokenType: data.tokenType ?? 'Bearer',
      );
    }

    /// ✅ profile save
    if (data.data != null) {
      final userId = data.data!.id;
      await _localDataSource.clearUserData();
      await _localDataSource.saveUser(data.data!);
      await _profileRepository.fetchAndSaveProfile(userId, userId);
    }

    final updatedUser = await _localDataSource.getCurrentUser();

    return ApiResponse.success(
      RegisterResponse(
        status: true,
        message: data.message,
        accessToken: data.accessToken,
        tokenType: data.tokenType,
        data: updatedUser ?? data.data,
      ),
    );
  }

  Future<ApiResponse<RegisterResponse>> registerUser(
    RegisterRequest request,
  ) async {
    // Get FCM token if not already provided
    final fcmToken = request.fcmToken ?? await _getFCMToken();
    final updatedRequest = request.copyWith(fcmToken: fcmToken);

    // Register user
    final registerResponse = await _remoteDataSource.register(updatedRequest);

    if (registerResponse.isSuccess && registerResponse.data != null) {
      final response = registerResponse.requiredData;

      // Store token
      if (response.accessToken != null) {
        await _tokenService.storeTokens(
          accessToken: response.accessToken!,
          refreshToken: '',
          userId: response.data!.id.toString(), // ✅ Pass userId here
          tokenType: response.tokenType ?? 'Bearer',
        );
      }

      // Fetch and save complete profile data from API
      if (response.data != null) {
        final userId = response.data!.id;
        await _localDataSource.clearUserData();
        await _localDataSource.saveUser(response.data!);
        await _profileRepository.fetchAndSaveProfile(userId, userId);
      }

      // Get the updated profile data from local DB
      final updatedUser = await _localDataSource.getCurrentUser();

      // Update response with complete profile data
      if (updatedUser != null) {
        final updatedResponse = RegisterResponse(
          status: response.status,
          message: response.message,
          accessToken: response.accessToken,
          tokenType: response.tokenType,
          data: updatedUser,
        );
        return ApiResponse.success(
          updatedResponse,
          registerResponse.statusCode,
        );
      }

      return registerResponse;
    } else {
      return registerResponse;
    }
  }

  /// Store access token and refresh token
  Future<void> storeToken(
    String accessToken,
    String? tokenType,
    String userId,
  ) async {
    await _tokenService.storeTokens(
      accessToken: accessToken,
      refreshToken: '', // API doesn't provide refresh token
      userId: userId, // ✅ Pass userId here
      tokenType: tokenType ?? 'Bearer',
    );
  }

  /// Fetch and save user profile from API
  Future<void> fetchAndSaveProfile(int userId, int requesterId) async {
    await _profileRepository.fetchAndSaveProfile(userId, requesterId);
  }

  Future<void> clearLocalUser() async {
    await _localDataSource.clearUserData();
  }

  /// Clear all auth data and user-specific local data
  /// This is called during logout to prevent data leakage between users
  Future<void> clearAuthData() async {
    print('[AuthRepository] Clearing all auth and user data...');

    // Clear tokens first (critical for auth)
    await _tokenService.clearTokens();

    // Clear all user-specific data from local database
    // This includes: users, conversations, messages, posts, test results, etc.
    final dbManager = DatabaseManager();
    await dbManager.clearAllData();

    UserLevelRepository.clearCache();
    ProfileRepository.clearSessionCaches();

    print('[AuthRepository] ✅ All auth and user data cleared');
  }

  // Future<ApiResponse<RegisterResponse>> loginWithPassword({
  //   required String mobile,
  //   required String password,
  // }) async {
  //   final fcmToken = await _getFCMToken();
  //
  //   final response = await _remoteDataSource.loginWithPassword(
  //     mobile: mobile,
  //     password: password,
  //     fcmToken: fcmToken,
  //   );
  //
  //   if (!response.isSuccess || response.data == null) {
  //     return ApiResponse.error(
  //       response.error ?? ApiError.networkError("Login failed"),
  //     );
  //   }
  //
  //   final data = response.requiredData;
  //
  //   // ✅ Store token
  //   if (data.accessToken != null) {
  //     await _tokenService.storeTokens(
  //       accessToken: data.accessToken!,
  //       refreshToken: '',
  //       tokenType: data.tokenType ?? 'Bearer',
  //     );
  //   }
  //
  //   // ✅ Save profile
  //   if (data.data != null) {
  //     final userId = data.data!.id;
  //     await _profileRepository.fetchAndSaveProfile(userId, userId);
  //   }
  //
  //   final updatedUser = await _localDataSource.getCurrentUser();
  //
  //   final finalResponse = RegisterResponse(
  //     status: true,
  //     message: data.message,
  //     accessToken: data.accessToken,
  //     tokenType: data.tokenType,
  //     data: updatedUser ?? data.data,
  //   );
  //
  //   return ApiResponse.success(finalResponse);
  // }
}

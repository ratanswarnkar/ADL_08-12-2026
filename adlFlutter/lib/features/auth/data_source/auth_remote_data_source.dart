import '../../../core/api/api_client.dart';
import '../../../core/api/api_config.dart';
import '../../../core/api/models/api_response.dart';
import '../models/google_signin_request.dart';
import '../models/google_signin_response.dart';
import '../models/register_request.dart';
import '../models/register_response.dart';
import '../models/send_otp_request.dart';
import '../models/verify_otp_request.dart';
import '../models/verify_otp_response.dart';
import '../models/pending_verified_registration.dart';

class AuthRemoteDataSource {
  final ApiClient _apiClient = ApiClient.instance;

  /// POST a verified-login request and return the raw JSON body for any HTTP
  /// status (error bodies carry `code` + user-friendly `message`).
  Future<Map<String, dynamic>> postVerifiedAuth(
    String path,
    Map<String, dynamic> body,
  ) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      path,
      data: body,
      validateStatus: (status) => status != null && status < 600,
    );
    final data = response.data;
    if (data != null) return data;
    return {
      'status': false,
      'code': 'NETWORK_ERROR',
      'message':
          response.error?.message ?? 'Network error. Please try again.',
    };
  }

  /// Google sign-in with a server-verified Google ID token.
  Future<ApiResponse<GoogleSignInResponse>> verifiedGoogleSignIn(
    String idToken,
  ) async {
    final json = await postVerifiedAuth(ApiConfig.authGoogle, {
      'id_token': idToken,
    });
    if (json['status'] == true) {
      // New user: keep the server-signed registration token (memory only) so
      // the registration request is bound to the verified Google email.
      final regToken = json['registration_token'];
      if (json['register'] == false && regToken is String && regToken.isNotEmpty) {
        final profile = json['profile'];
        PendingVerifiedRegistration.set(
          token: regToken,
          email: profile is Map ? profile['email']?.toString() : null,
        );
      } else {
        PendingVerifiedRegistration.clear();
      }
      return ApiResponse.success(GoogleSignInResponse.fromJson(json), 200);
    }
    return ApiResponse.error(
      ApiError.clientError(
        json['message']?.toString() ?? 'Google sign-in failed.',
      ),
    );
  }

  /// Check if user exists with Google email
  Future<ApiResponse<GoogleSignInResponse>> checkGoogleSignIn(
    String email,
  ) async {
    final request = GoogleSignInRequest(email: email);

    final response = await _apiClient.post<Map<String, dynamic>>(
      ApiConfig.googleSigning,
      data: request.toJson(),
      validateStatus: (status) {
        // Accept 200, 201, and 404 (404 means user not found, but has valid response body)
        return status != null &&
            (status == 200 || status == 201 || status == 404);
      },
    );

    if (response.isSuccess && response.data != null) {
      try {
        final signInResponse = GoogleSignInResponse.fromJson(response.data!);
        // Return success even for 404 if we have valid response data
        // The repository will check register: false to proceed with registration
        return ApiResponse.success(signInResponse, response.statusCode);
      } catch (e) {
        return ApiResponse.error(
          ApiError.clientError('Failed to parse response: $e'),
        );
      }
    } else {
      return ApiResponse.error(
        response.error ?? ApiError.clientError('No response data received'),
      );
    }
  }

  /// Register a new user
  Future<ApiResponse<RegisterResponse>> register(
    RegisterRequest request,
  ) async {
    final pendingToken = PendingVerifiedRegistration.token;
    final response = await _apiClient.post<Map<String, dynamic>>(
      ApiConfig.userRegister,
      data: {
        ...request.toJson(),
        // WhatsApp-verified sign-up: backend binds the account to the verified number.
        if (pendingToken != null) 'registration_token': pendingToken,
      },
    );

    if (response.isSuccess && response.data != null) {
      try {
        final registerResponse = RegisterResponse.fromJson(response.data!);
        if (registerResponse.status) PendingVerifiedRegistration.clear();
        return ApiResponse.success(registerResponse, response.statusCode);
      } catch (e) {
        return ApiResponse.error(
          ApiError.clientError('Failed to parse response: $e'),
        );
      }
    } else {
      return ApiResponse.error(
        response.error ?? ApiError.networkError('Unknown error'),
      );
    }
  }

  /// Send OTP to mobile number
  Future<ApiResponse<Map<String, dynamic>>> sendOtp(String mobile) async {
    final request = SendOtpRequest(mobile: mobile);
    final response = await _apiClient.post<Map<String, dynamic>>(
      ApiConfig.sendOTP,
      data: request.toJson(),
    );

    if (response.isSuccess && response.data != null) {
      return ApiResponse.success(response.data!, response.statusCode);
    } else {
      return ApiResponse.error(
        response.error ?? ApiError.networkError('Failed to send OTP'),
      );
    }
  }

  /// Verify OTP
  Future<ApiResponse<VerifyOtpResponse>> verifyOtp(
    String mobile,
    String otp, {
    String? fcmToken,
  }) async {
    final request = VerifyOtpRequest(
      mobile: mobile,
      otp: otp,
      fcmToken: fcmToken,
    );

    final response = await _apiClient.post<Map<String, dynamic>>(
      ApiConfig.verifyOTP,
      data: request.toJson(),
      validateStatus: (status) {
        // Accept 200, 201, and 400/422 for error responses (wrong OTP)
        return status != null &&
            (status == 200 || status == 201 || status == 400 || status == 422);
      },
    );

    if (response.isSuccess && response.data != null) {
      try {
        final responseData = response.data!;

        // Check if this is an error response (status: false or error message)
        if (response.statusCode != null &&
            (response.statusCode == 400 || response.statusCode == 422)) {
          // This is an error response (wrong OTP)
          final errorMessage =
              responseData['message'] as String? ??
              responseData['error'] as String? ??
              'Invalid OTP. Please try again.';
          return ApiResponse.error(ApiError.clientError(errorMessage));
        }

        // Success response
        final verifyResponse = VerifyOtpResponse.fromJson(responseData);
        return ApiResponse.success(verifyResponse, response.statusCode);
      } catch (e) {
        return ApiResponse.error(
          ApiError.clientError('Failed to parse response: $e'),
        );
      }
    } else {
      // Handle error response
      if (response.error != null) {
        return ApiResponse.error(response.error!);
      }
      return ApiResponse.error(
        ApiError.clientError('No response data received'),
      );
    }
  }

  Future<ApiResponse<VerifyOtpResponse>> loginWithPassword({
    required String mobile,
    required String password,
    String? fcmToken,
  }) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      ApiConfig.login, // ✅ dynamic endpoint
      data: {
        "mobile": mobile,
        "password": password,
        if (fcmToken != null) "fcm_token": fcmToken,
      },
      validateStatus: (status) {
        // Accept success + validation errors
        return status != null &&
            (status == 200 ||
                status == 201 ||
                status == 400 ||
                status == 401 ||
                status == 422);
      },
    );

    if (response.isSuccess && response.data != null) {
      try {
        final responseData = response.data!;

        // 🔴 Handle API error (wrong password etc.)
        if (response.statusCode != null &&
            (response.statusCode == 400 ||
                response.statusCode == 401 ||
                response.statusCode == 422)) {
          final errorMessage =
              responseData['message'] as String? ??
              responseData['error'] as String? ??
              'Invalid credentials';

          return ApiResponse.error(ApiError.clientError(errorMessage));
        }

        // ✅ Success
        final loginResponse = VerifyOtpResponse.fromJson(responseData);
        return ApiResponse.success(loginResponse, response.statusCode);
      } catch (e) {
        return ApiResponse.error(
          ApiError.clientError('Failed to parse response: $e'),
        );
      }
    } else {
      return ApiResponse.error(
        response.error ?? ApiError.networkError('Login failed'),
      );
    }
  }
}

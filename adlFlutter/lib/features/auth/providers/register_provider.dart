import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:state_notifier/state_notifier.dart';

import '../repository/auth_repository.dart';
import '../models/register_request.dart';
import '../models/register_response.dart';
import '../../../core/api/models/api_response.dart';
import '../../../core/utils/location_service.dart';
import '../../settings/providers/config_provider.dart';
import 'register_state.dart';

class RegisterController extends StateNotifier<RegisterState> {
  RegisterController(this.ref) : super(const RegisterState());

  final Ref ref;
  final AuthRepository _authRepository = AuthRepository();
  final LocationService _locationService = LocationService();
  String? _phoneNumber; // Store phone number from OTP verification
  int? _countryId; // Store selected country ID
  String? _googleEmail; // Store Google email
  String? _googleName; // Store Google name
  String? _googlePhotoUrl; // Store Google photo URL
  ApiResponse<RegisterResponse>? _lastRegistrationResponse;
  String? _password;
  String? get phoneNumber => _phoneNumber;
  bool get isPhoneRegistration =>
      _phoneNumber != null && _phoneNumber!.isNotEmpty;

  void setPassword(String password) {
    _password = password;
  }

  void setPhoneNumber(String phoneNumber) {
    _phoneNumber = phoneNumber;
  }

  void setCountryId(int? countryId) {
    _countryId = countryId;
  }

  void setGoogleData({required String email, String? name, String? photoUrl}) {
    _googleEmail = email;
    _googleName = name;
    _googlePhotoUrl = photoUrl;

    // Pre-fill nickname with Google name if available
    if (_googleName != null && _googleName!.isNotEmpty && !state.hasNickname) {
      setNickname(_googleName!);
    }
  }

  ApiResponse<RegisterResponse>? getLastRegistrationResponse() {
    return _lastRegistrationResponse;
  }

  void requestGenderSelection(GenderSelection gender) {
    state = state.copyWith(pendingGender: gender);
  }

  void confirmPendingGender() {
    final pending = state.pendingGender;
    if (pending == null) return;
    state = state.copyWith(
      selectedGender: pending,
      pendingGender: null,
      step: RegisterStep.dob,
    );
  }

  void cancelPendingGender() {
    if (state.pendingGender == null) return;
    state = state.copyWith(pendingGender: null);
  }

  void goBack() {
    switch (state.step) {
      case RegisterStep.gender:
        return;
      case RegisterStep.dob:
        state = state.copyWith(step: RegisterStep.gender);
        break;
      case RegisterStep.avatar:
        state = state.copyWith(step: RegisterStep.dob);
        break;
      case RegisterStep.nickname:
        state = state.copyWith(step: RegisterStep.avatar);
        break;
      case RegisterStep.contentLanguage:
        state = state.copyWith(step: RegisterStep.nickname);
        break;
    }
  }

  void setDob(DateTime dob) {
    state = state.copyWith(selectedDob: dob, step: RegisterStep.avatar);
  }

  void selectAvatar(String avatar) {
    state = state.copyWith(selectedAvatar: avatar);
  }

  void toggleInterest(int interestId) {
    final current = state.selectedInterests;
    final updated = List<int>.from(current);
    if (updated.contains(interestId)) {
      // Remove interest if already selected
      updated.remove(interestId);
    } else {
      // Only add if less than 10 interests are selected
      if (updated.length < 10) {
        updated.add(interestId);
      } else {
        debugPrint('[RegisterController] Maximum 10 interests allowed');
        return; // Don't update state if limit reached
      }
    }
    state = state.copyWith(selectedInterests: List.unmodifiable(updated));
  }

  void completeAvatarStep(String avatar) {
    state = state.copyWith(
      selectedAvatar: state.selectedAvatar ?? avatar,
      step: RegisterStep.nickname,
    );
  }

  void setNickname(String nickname) {
    state = state.copyWith(nickname: nickname);
  }

  void completeNicknameStep() {
    if (!state.hasNickname) {
      return;
    }
    state = state.copyWith(step: RegisterStep.contentLanguage);
  }

  void setLanguage(String language) {
    state = state.copyWith(selectedLanguage: language);
  }

  Future<void> submitRegistration() async {
    debugPrint('[RegisterController] submitRegistration() called');

    // Validate required fields

    if (isPhoneRegistration && (_password == null || _password!.length < 6)) {
      throw Exception("Password must be at least 6 characters");
    }

    if (!state.hasCompletedGender || !state.hasDob || !state.hasNickname) {
      debugPrint('[RegisterController] Missing required fields');
      return;
    }

    // Validate that either phone or Google email is provided
    if ((_phoneNumber == null || _phoneNumber!.isEmpty) &&
        (_googleEmail == null || _googleEmail!.isEmpty)) {
      debugPrint(
        '[RegisterController] Either phone number or Google email is required',
      );
      return;
    }

    // Set loading state
    state = state.copyWith(isSubmitting: true);

    // Format DOB as "YYYY-MM-DD"
    final dobString = state.selectedDob!.toIso8601String().split('T')[0];

    // Generate username from nickname or phone
    final username =
        state.nickname?.toLowerCase().replaceAll(' ', '_') ??
        'user_${_phoneNumber!.substring(_phoneNumber!.length > 4 ? _phoneNumber!.length - 4 : 0)}';

    // Fetch location data in background (non-blocking)
    Map<String, dynamic>? locationData;
    try {
      debugPrint('[RegisterController] Starting location data fetch...');
      final location = await _locationService.getLocationData().timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          debugPrint(
            '[RegisterController] Location fetch timed out after 5 seconds',
          );
          return null;
        },
      );

      if (location != null) {
        debugPrint(
          '[RegisterController] Location data received: IP=${location.ip}, City=${location.city}, Country=${location.countryCode}',
        );

        // Get countries from config to match country_id
        final countries = ref.read(countriesProvider);
        debugPrint(
          '[RegisterController] Available countries count: ${countries.length}',
        );

        final matchedCountryId = _locationService.matchCountryId(
          location,
          countries,
        );

        // Use matched country_id if available, otherwise use selected country_id
        final finalCountryId = matchedCountryId ?? _countryId;

        // Build location_data with matched country_id
        locationData = location.toLocationDataJson(countryId: finalCountryId);

        debugPrint(
          '[RegisterController] Location data built successfully: ${locationData.keys}',
        );
        debugPrint(
          '[RegisterController] Location city: ${locationData['city']}, region: ${locationData['region']}',
        );
        debugPrint(
          '[RegisterController] Matched country_id: $matchedCountryId, Using: $finalCountryId',
        );
      } else {
        debugPrint(
          '[RegisterController] Location data is null - location service returned null',
        );
      }
    } catch (e, stackTrace) {
      debugPrint('[RegisterController] Error fetching location data: $e');
      debugPrint('[RegisterController] Stack trace: $stackTrace');
      // Continue without location data - don't block registration
    }

    debugPrint('[RegisterController] Final locationData value: $locationData');

    // Create register request
    // final registerRequest = RegisterRequest(
    //   username: username,
    //   email:
    //       _googleEmail ??
    //       '', // Use Google email if available, otherwise empty for phone registration
    //   name:
    //       _googleName ??
    //       state.nickname ??
    //       'User', // Use Google name if available, otherwise nickname
    //   phone: _phoneNumber,
    //   gender: state.selectedGender == GenderSelection.male ? 'male' : 'female',
    //   dob: dobString,
    //   avatarUrl:
    //       _googlePhotoUrl ??
    //       state.selectedAvatar ??
    //       '', // Use Google photo if available, otherwise selected avatar
    //   interestedIn: state.selectedInterests,
    //   contentLanguage: state.selectedLanguage ?? 'en',
    //   fcmToken: null, // FCM token will be added by the repository
    //   countryId: _countryId, // Use selected country_id (from phone selection)
    //   locationData: locationData, // Include city/state data from IP
    // );

    final registerRequest = RegisterRequest(
      username: username,
      email: _googleEmail ?? '',
      name: _googleName ?? state.nickname ?? 'User',
      phone: _phoneNumber,
      password: isPhoneRegistration ? _password : null,
      gender: state.selectedGender == GenderSelection.male ? 'male' : 'female',
      dob: dobString,
      avatarUrl: _googlePhotoUrl ?? state.selectedAvatar ?? '',
      interestedIn: state.selectedInterests,
      contentLanguage: state.selectedLanguage ?? 'en',
      fcmToken: null,
      countryId: _countryId,
      locationData: locationData,
    );

    debugPrint('[RegisterController] Calling register API...');

    try {
      // Call register API via remote data source
      final response = await _authRepository.registerUser(registerRequest);
      _lastRegistrationResponse = response;

      // Clear loading state
      state = state.copyWith(isSubmitting: false);

      if (response.isSuccess && response.data != null) {
        debugPrint('[RegisterController] Registration successful');
        // Registration is handled in the repository (token and user data stored)
        // The UI will listen to auth state changes and navigate
      } else {
        debugPrint(
          '[RegisterController] Registration failed: ${response.error?.message}',
        );
        // Error will be handled by the UI
        throw Exception(response.error?.message ?? 'Registration failed');
      }
    } catch (e) {
      // Clear loading state on error
      state = state.copyWith(isSubmitting: false);
      rethrow;
    }
  }

  void skipLanguageSelection() {
    submitRegistration();
  }

  void reset() {
    state = const RegisterState();
  }
}

final registerControllerProvider =
    StateNotifierProvider<RegisterController, RegisterState>(
      (ref) => RegisterController(ref),
    );

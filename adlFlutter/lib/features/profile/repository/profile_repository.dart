import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:grandMastii/core/api/models/api_response.dart';
import '../../agency/my_agency/models/agency.dart';
import '../../agency/my_agency/repository/agency_repository.dart';
import '../../auth/data_source/auth_local_data_source.dart';
import '../../auth/models/applied_effect.dart';
import '../../auth/models/user_data.dart';
import '../../settings/repository/wallet_repository.dart';
import '../../store/data_source/gift_transaction_local_data_source.dart';
import '../../store/data_source/store_local_data_source.dart';
import '../data_source/profile_remote_data_source.dart';
import '../models/user_profile_response.dart';
import '../models/profile_update_request.dart';
import '../models/followers_following_response.dart';

class ProfileEditException implements Exception {
  const ProfileEditException(this.message);
  final String message;

  @override
  String toString() => message;
}

class ProfileRepository {
  final ProfileRemoteDataSource _remoteDataSource = ProfileRemoteDataSource();
  final AuthLocalDataSource _localDataSource = AuthLocalDataSource();
  final WalletRepository _walletRepository = WalletRepository();
  final AgencyRepository _agencyRepository = AgencyRepository();

  // Prevent multiple simultaneous profile fetches
  static final Map<int, bool> _fetchInProgress = {};
  static final Map<int, DateTime> _lastFetchTime = {};
  static int _sessionEpoch = 0;

  // Cache for followers/following data to ensure reliability across different users
  static final Map<int, FollowersFollowingResponse> _followersFollowingCache =
      {};
  static final Map<int, DateTime> _followersFollowingLastFetchTime = {};
  static final Map<int, bool> _followersFollowingFetchInProgress = {};

  /// Drop in-memory profile caches so a new login cannot keep the previous account.
  static void clearSessionCaches() {
    _sessionEpoch++;
    _fetchInProgress.clear();
    _lastFetchTime.clear();
    _followersFollowingCache.clear();
    _followersFollowingLastFetchTime.clear();
    _followersFollowingFetchInProgress.clear();
    print(
      '[ProfileRepository] Cleared session caches (epoch=$_sessionEpoch)',
    );
  }

  /// Fetch user profile from API and save to local database
  /// This should be called after login/register to get complete profile data
  /// Only saves data if API call is successful and returns valid profile data
  /// Merges new data with existing data to preserve fields that are null in API response
  /// Fetch user profile from API and save to local database.
  /// [forceRefresh] when true, bypasses the 30-second cache (e.g. after seller registration)
  /// [useServerGold] when true, use profile.golds from API for wallet sync (e.g. after purchase)
  ///   when false, preserve local gold to avoid undoing gift deductions
  /// [waitForInProgress] when true (e.g. wallet refresh), wait up to 3s for other fetch to finish
  Future<ApiResponse<UserProfileResponse>> fetchAndSaveProfile(
    int id,
    int currentUserId, {
    bool forceRefresh = false,
    bool useServerGold = false,
    bool waitForInProgress = false,
  }) async {
    print(
      '[ProfileRepository] fetchAndSaveProfile() called for user ID: $id, forceRefresh: $forceRefresh, useServerGold: $useServerGold',
    );
    final sessionEpoch = _sessionEpoch;

    // If fetch in progress and waitForInProgress, wait up to 3s
    if (_fetchInProgress[id] == true) {
      if (waitForInProgress) {
        var waited = 0;
        while (_fetchInProgress[id] == true && waited < 3000) {
          await Future<void>.delayed(const Duration(milliseconds: 300));
          waited += 300;
        }
      }
      if (_fetchInProgress[id] == true) {
        print(
          '[ProfileRepository] Profile fetch still in progress for user $id after wait, skipping',
        );
        return ApiResponse.error(
          ApiError.networkError('Profile fetch already in progress'),
        );
      }
    }

    // Check if we fetched recently (within last 30 seconds) - skip unless forceRefresh
    if (!forceRefresh) {
      final lastFetch = _lastFetchTime[id];
      if (lastFetch != null &&
          DateTime.now().difference(lastFetch).inSeconds < 30) {
        print(
          '[ProfileRepository] Profile recently fetched for user $id (${DateTime.now().difference(lastFetch).inSeconds}s ago), skipping',
        );
        return ApiResponse.error(
          ApiError.networkError('Profile recently fetched'),
        );
      }
    }

    // Mark fetch as in progress
    _fetchInProgress[id] = true;

    try {
      final profileResponse = await _remoteDataSource.getProfile(
        id,
        currentUserId,
      );

      if (sessionEpoch != _sessionEpoch) {
        print(
          '[ProfileRepository] Discarding stale profile fetch for user $id (session changed)',
        );
        return ApiResponse.error(
          ApiError.networkError('Session changed during profile fetch'),
        );
      }

      // Only save if API call was successful AND we have valid profile data
      if (profileResponse.isSuccess && profileResponse.data != null) {
        final profile = profileResponse.requiredData;

        // Only proceed if we have profileData
        if (profile.profileData != null) {
          print('[ProfileRepository] Profile data received from API');
          print(
            '[ProfileRepository] API profileData - id: ${profile.profileData!.id}, name: ${profile.profileData!.name}, username: ${profile.profileData!.username}',
          );

          if (profile.profileData!.id != id) {
            print(
              '[ProfileRepository] Warning: requested profile id=$id but API returned id=${profile.profileData!.id}',
            );
            if (id == currentUserId) {
              return ApiResponse.error(
                ApiError.networkError(
                  'Profile user id mismatch (expected $id, got ${profile.profileData!.id})',
                ),
              );
            }
          }

          final loggedInId = await _localDataSource.getLoggedInUserId();
          final persistLocally = id == currentUserId && loggedInId == id;
          UserData? mergedUser;
          if (persistLocally) {
            if (sessionEpoch != _sessionEpoch) {
              print(
                '[ProfileRepository] Skipping persist for user $id (session changed)',
              );
              return profileResponse;
            }
            // Get existing user data to preserve fields that might be null in API response
            final existingUser = await _localDataSource.getCurrentUser();
            print(
              '[ProfileRepository] Existing user - id: ${existingUser?.id}, name: ${existingUser?.name}, username: ${existingUser?.username}',
            );

            // Merge new data with existing data (preserve existing non-null fields if new data has null)
            mergedUser = _mergeUserData(
              existing: existingUser,
              newData: profile.profileData!,
              agencyFromApi: profile.hasAgencyInfo,
            );

            // Profile now returns agency_id on user; fetch full agency details when present.
            mergedUser = await _attachAgencyDetails(mergedUser);

            print(
              '[ProfileRepository] Merged user data - id: ${mergedUser.id}, name: ${mergedUser.name}, username: ${mergedUser.username}',
            );
            print(
              '[ProfileRepository] allAppliedEffect from API: ${profile.profileData!.allAppliedEffect?.length ?? 0} items',
            );
            print(
              '[ProfileRepository] Merged user myRoom - id: ${mergedUser.myRoom?.id}, roomCode: ${mergedUser.myRoom?.roomCode}',
            );
            print(
              '[ProfileRepository] Merged user myAgency - id: ${mergedUser.myAgency?.id}, status: ${mergedUser.myAgency?.status}',
            );

            // Save merged profile data to local database
            print(
              '[ProfileRepository] Saving merged profile data to local database',
            );
            await _localDataSource.saveUser(mergedUser);
            print('[ProfileRepository] Profile data saved successfully');

            // Sync wallet data with profile response
            // Gold: preserve local (deduct/add) - profile overwrite undoes gift deduct
            // useServerGold: after purchase, use API gold for real-time balance
            try {
              print(
                '[ProfileRepository] Syncing wallet data with profile response (useServerGold: $useServerGold)',
              );
              final existingWallet = await _walletRepository.getWallet(
                mergedUser.id,
              );
              final goldToUse = useServerGold
                  ? profile.golds
                  : (existingWallet != null
                        ? existingWallet.gold
                        : profile.golds);
              await _walletRepository.updateWalletBalance(
                userId: mergedUser.id,
                diamonds: profile.diamonds,
                gold: goldToUse,
              );
              print('[ProfileRepository] Wallet data synced successfully');
            } catch (e) {
              print('[ProfileRepository] Failed to sync wallet data: $e');
              // Don't fail the entire operation if wallet sync fails
            }

            // Sync purchased gifts + gift transactions from profile
            try {
              print(
                '[ProfileRepository] Syncing purchased gifts from profile '
                '(purchased=${profile.purchasedGifts.length}, '
                'transactions=${profile.giftTransactions.length})',
              );
              if (profile.purchasedGifts.isNotEmpty) {
                await StoreLocalDataSource().upsertGifts(profile.purchasedGifts);
              }
              await GiftTransactionLocalDataSource().syncFromPurchasedGifts(
                userId: mergedUser.id,
                purchasedGifts: profile.purchasedGifts,
                apiTransactions: profile.giftTransactions,
              );
              print('[ProfileRepository] Purchased gifts synced successfully');
            } catch (e) {
              print('[ProfileRepository] Failed to sync purchased gifts: $e');
            }

            // Verify the save
            final savedUser = await _localDataSource.getCurrentUser();
            print(
              '[ProfileRepository] Verified saved user - id: ${savedUser?.id}, name: ${savedUser?.name}, username: ${savedUser?.username}',
            );
          }
        } else {
          print(
            '[ProfileRepository] Warning: Profile response has no profileData - not saving to preserve existing data',
          );
        }

        return profileResponse;
      } else {
        print(
          '[ProfileRepository] Failed to fetch profile: ${profileResponse.error?.message} - not saving to preserve existing data',
        );
        return profileResponse;
      }
    } catch (e) {
      print(
        '[ProfileRepository] Error in fetchAndSaveProfile: $e - not saving to preserve existing data',
      );
      return ApiResponse.error(
        ApiError.networkError('Failed to fetch profile: ${e.toString()}'),
      );
    } finally {
      // Always clean up the fetch flag and update last fetch time
      _fetchInProgress[id] = false;
      _lastFetchTime[id] = DateTime.now();
    }
  }

  /// Merge new user data with existing data
  /// Preserves existing non-null fields if new data has null values
  UserData _mergeUserData({
    UserData? existing,
    required UserData newData,
    bool agencyFromApi = false,
  }) {
    // If no existing data, just return new data
    if (existing == null) {
      return newData;
    }

    // Never merge across different accounts (stale SQLite row).
    if (existing.id != newData.id) {
      return newData;
    }

    // API explicitly sent agency_id/my_agency as null => user left, was removed,
    // or their agency was rejected. Only fall back to local when keys are absent.
    final keepLocalAgency = !agencyFromApi;

    // Merge: use new data if not null, otherwise keep existing
    return UserData(
      id: newData.id,
      userid: newData.userid ?? existing.userid,
      username: newData.username ?? existing.username,
      email: newData.email ?? existing.email,
      name: newData.name ?? existing.name,
      phone: newData.phone ?? existing.phone,
      gender: newData.gender ?? existing.gender,
      dob: newData.dob ?? existing.dob,
      age: newData.age ?? existing.age,
      avatarUrl: newData.avatarUrl ?? existing.avatarUrl,
      interestedIn: newData.interestedIn ?? existing.interestedIn,
      contentLanguage: newData.contentLanguage ?? existing.contentLanguage,
      education: newData.education ?? existing.education,
      spokenLanguage: newData.spokenLanguage ?? existing.spokenLanguage,
      fcmToken: newData.fcmToken ?? existing.fcmToken,
      status: newData.status ?? existing.status,
      emailVerifiedAt: newData.emailVerifiedAt ?? existing.emailVerifiedAt,
      createdAt: newData.createdAt ?? existing.createdAt,
      updatedAt: newData.updatedAt ?? existing.updatedAt,
      followers: newData.followers ?? existing.followers,
      following: newData.following ?? existing.following,
      userSetting: newData.userSetting ?? existing.userSetting,
      questionAnswers: newData.questionAnswers ?? existing.questionAnswers,
      userSpecis: newData.userSpecis ?? existing.userSpecis,
      userLocation: newData.userLocation ?? existing.userLocation,
      posts: newData.posts ?? existing.posts,
      verifyAudioUrl: newData.verifyAudioUrl ?? existing.verifyAudioUrl,
      onlineStatus: newData.onlineStatus ?? existing.onlineStatus,
      isVerified: newData.isVerified ?? existing.isVerified,
      rashi: newData.rashi ?? existing.rashi,
      lastCallMatch: newData.lastCallMatch ?? existing.lastCallMatch,
      visitors: newData.visitors ?? existing.visitors,
      // myRoom: use new data even if null (to reflect room deletion from API)
      // If newData.myRoom is explicitly null, it means the room was deleted
      myRoom: newData.myRoom,
      sellerProfile: newData.sellerProfile,
      // Merge: API may not include frame (only chat_bubble) - preserve frame from existing
      allAppliedEffect: _mergeAllAppliedEffect(
        fromApi: newData.allAppliedEffect,
        existing: existing.allAppliedEffect,
      ),
      vipLevelId: newData.vipLevelId ?? existing.vipLevelId,
      level: newData.level ?? existing.level,
      isAllowCoinSeller:
          newData.isAllowCoinSeller ?? existing.isAllowCoinSeller,
      familyId: newData.familyId ?? existing.familyId,
      isRoomJoin: newData.isRoomJoin ?? existing.isRoomJoin,
      superbeans: newData.superbeans ?? existing.superbeans,
      agencyId:
          newData.agencyId ?? (keepLocalAgency ? existing.agencyId : null),
      myAgency:
          newData.myAgency ?? (keepLocalAgency ? existing.myAgency : null),
    );
  }

  /// When profile user has `agency_id`, load full agency via GET /agency/:id.
  Future<UserData> _attachAgencyDetails(UserData user) async {
    final agencyId = user.agencyId ?? user.myAgency?.id;
    if (agencyId == null || agencyId <= 0) {
      return user.copyWith(clearMyAgency: true, clearAgencyId: true);
    }

    try {
      final response = await _agencyRepository.fetchAgencyDetails(agencyId);
      if (response.isSuccess && response.data != null) {
        if (response.data!.isRejected) {
          return user.copyWith(clearMyAgency: true, clearAgencyId: true);
        }
        print(
          '[ProfileRepository] Attached agency details id=$agencyId status=${response.data!.status}',
        );
        return user.copyWith(
          agencyId: agencyId,
          myAgency: response.data,
        );
      }
      print(
        '[ProfileRepository] Failed to fetch agency details for $agencyId: ${response.error?.message}',
      );
    } catch (e) {
      print('[ProfileRepository] Error fetching agency details: $e');
    }

    // Keep agency id on user; persist a stub so SQLite reload still has an agency.
    return user.copyWith(
      agencyId: agencyId,
      myAgency: user.myAgency ?? Agency.minimalStub(agencyId),
    );
  }

  /// Merges allAppliedEffect: API may return only chat_bubble. Preserve frame from
  /// existing when API has no frame-type effect - so purchased/worn frame persists
  /// across app restarts and profile fetches.
  static List<AppliedEffect>? _mergeAllAppliedEffect({
    List<AppliedEffect>? fromApi,
    List<AppliedEffect>? existing,
  }) {
    if (fromApi == null) return existing;
    if (existing == null || existing.isEmpty) return fromApi;
    // API returned empty - preserve all existing (worn frame etc)
    if (fromApi.isEmpty) return existing;
    final hasFrameInApi = fromApi.any((e) => _isFrameType(e.effectType));
    if (hasFrameInApi) return fromApi;
    // API has no frame - preserve existing frame (user wore from shop)
    final frameFromExisting = existing.where((e) => _isFrameType(e.effectType)).toList();
    final nonFrameFromApi = fromApi.where((e) => !_isFrameType(e.effectType)).toList();
    if (frameFromExisting.isEmpty) return fromApi;
    // Merge: API's non-frame effects + existing frame(s)
    return [...nonFrameFromApi, ...frameFromExisting];
  }

  static bool _isFrameType(String effectType) {
    final t = effectType.toLowerCase().trim();
    return t == 'frame' || t == 'profile_frame' || t.contains('frame');
  }

  Future<UserData> _currentUserOrThrow() async {
    final user = await _localDataSource.getCurrentUser();
    if (user == null) {
      throw const ProfileEditException('No profile found locally.');
    }
    return user;
  }

  Future<UserData> updateName(String name) async {
    final current = await _currentUserOrThrow();
    final trimmed = name.trim();
    final request = ProfileUpdateRequest(
      userId: current.id,
      username: trimmed,
      name: trimmed.isEmpty ? current.name : trimmed,
    );
    return updateProfile(request);
  }

  Future<UserData> updateAvatar(String avatarUrl) async {
    final current = await _currentUserOrThrow();
    final request = ProfileUpdateRequest(
      userId: current.id,
      avatarUrl: avatarUrl,
    );
    return updateProfile(request);
  }

  Future<UserData> updateEducation({
    required int educationId,
    required String educationName,
  }) async {
    final current = await _currentUserOrThrow();
    final request = ProfileUpdateRequest(
      userId: current.id,
      education: educationId,
      educationName: educationName,
    );
    return updateProfile(request);
  }

  Future<UserData> updateSpokenLanguage({
    required List<int> languageIds,
    required List<String> languageNames,
  }) async {
    final current = await _currentUserOrThrow();
    final request = ProfileUpdateRequest(
      userId: current.id,
      spokenLanguage: languageIds,
      spokenLanguageNames: languageNames,
    );
    return updateProfile(request);
  }

  Future<UserData> updateInterests(List<int> interestIds) async {
    final current = await _currentUserOrThrow();
    final request = ProfileUpdateRequest(
      userId: current.id,
      interestedIn: interestIds,
    );
    return updateProfile(request);
  }

  Future<UserData> updateQuestionAnswers({
    required int questionId,
    required List<String> answers,
  }) async {
    final current = await _currentUserOrThrow();
    final request = ProfileUpdateRequest(
      userId: current.id,
      question: questionId,
      answers: answers,
    );
    return updateProfile(request);
  }

  Future<UserData> updateBio(String bio) async {
    final current = await _currentUserOrThrow();
    final request = ProfileUpdateRequest(userId: current.id, aboutMe: bio);
    return updateProfile(request);
  }

  Future<UserData> updateDob(DateTime dob) async {
    final current = await _currentUserOrThrow();
    final request = ProfileUpdateRequest(userId: current.id, dob: dob);
    return updateProfile(request);
  }

  Future<UserData> updateOccupation({
    required int occupationId,
    required String occupationName,
  }) async {
    final current = await _currentUserOrThrow();
    final request = ProfileUpdateRequest(
      userId: current.id,
      occupation: occupationId,
      occupationName: occupationName,
    );
    return updateProfile(request);
  }

  Future<UserData> updateSchool({
    required int schoolId,
    required String schoolName,
  }) async {
    final current = await _currentUserOrThrow();
    final request = ProfileUpdateRequest(
      userId: current.id,
      school: schoolId,
      schoolName: schoolName,
    );
    return updateProfile(request);
  }

  Future<UserData> updateProfile(ProfileUpdateRequest request) async {
    final response = await _remoteDataSource.updateProfile(request);
    if (!response.isSuccess) {
      throw ProfileEditException(
        response.error?.message ?? 'Failed to update profile',
      );
    }

    final current = await _currentUserOrThrow();
    final merged = _mergeProfileUpdate(current, request);
    await _localDataSource.saveUser(merged);
    return merged;
  }

  UserData _mergeProfileUpdate(UserData current, ProfileUpdateRequest request) {
    final userSetting = _decodeUserSetting(current.userSetting);
    if (request.aboutMe != null) {
      userSetting['bio'] = request.aboutMe;
    }
    if (request.schoolName != null) {
      userSetting['school'] = request.schoolName;
    }
    if (request.occupationName != null) {
      userSetting['occupation'] = request.occupationName;
    }

    String? interestedInJson;
    if (request.interestedIn != null) {
      interestedInJson = jsonEncode(request.interestedIn);
    }

    String? spokenLanguageDisplay = current.spokenLanguage;
    if (request.spokenLanguageNames != null &&
        request.spokenLanguageNames!.isNotEmpty) {
      spokenLanguageDisplay = request.spokenLanguageNames!.join(', ');
    } else if (request.spokenLanguage != null) {
      spokenLanguageDisplay = request.spokenLanguage!
          .map((e) => e.toString())
          .join(', ');
    }

    String? questionAnswersJson = current.questionAnswers;
    if (request.question != null && request.answers != null) {
      final existing = current.questionAnswers != null
          ? (jsonDecode(current.questionAnswers!) as List<dynamic>)
                .map((e) => Map<String, dynamic>.from(e as Map))
                .toList()
          : <Map<String, dynamic>>[];
      final entry = {
        'question_id': request.question,
        'selected_options': request.answers,
      };
      final index = existing.indexWhere(
        (e) => e['question_id'] == request.question,
      );
      if (index >= 0) {
        existing[index] = entry;
      } else {
        existing.add(entry);
      }
      questionAnswersJson = jsonEncode(existing);
    }

    return current.copyWith(
      username: request.username ?? current.username,
      email: request.email ?? current.email,
      name: request.name ?? current.name,
      phone: request.phone ?? current.phone,
      gender: request.gender ?? current.gender,
      dob: request.dob?.toIso8601String() ?? current.dob,
      avatarUrl: request.avatarUrl ?? current.avatarUrl,
      interestedIn: interestedInJson ?? current.interestedIn,
      education: request.educationName ?? current.education,
      spokenLanguage: spokenLanguageDisplay ?? current.spokenLanguage,
      userSetting: jsonEncode(userSetting),
      questionAnswers: questionAnswersJson,
      userLocation: current.userLocation,
      posts: current.posts,
    );
  }

  /// Fetch followers and following lists for a user with caching and reliability
  /// This method ensures data is fetched reliably across different and nested users
  Future<ApiResponse<FollowersFollowingResponse>> fetchFollowersFollowing(
    int userId,
  ) async {
    print(
      '[ProfileRepository] fetchFollowersFollowing() called for user ID: $userId',
    );

    // Check if fetch is already in progress for this user
    if (_followersFollowingFetchInProgress[userId] == true) {
      print(
        '[ProfileRepository] Followers/following fetch already in progress for user $userId, skipping',
      );
      return ApiResponse.error(
        ApiError.networkError('Followers/following fetch already in progress'),
      );
    }

    // Check cache first - if data is less than 5 minutes old, return cached data
    final cachedData = _followersFollowingCache[userId];
    final lastFetch = _followersFollowingLastFetchTime[userId];
    if (cachedData != null && lastFetch != null) {
      final cacheAge = DateTime.now().difference(lastFetch);
      if (cacheAge.inMinutes < 5) {
        print(
          '[ProfileRepository] Returning cached followers/following data for user $userId (age: ${cacheAge.inMinutes} minutes)',
        );
        return ApiResponse.success(cachedData, 200);
      }
    }

    // Check if we fetched recently (within last 30 seconds) - throttle requests
    if (lastFetch != null &&
        DateTime.now().difference(lastFetch).inSeconds < 30) {
      print(
        '[ProfileRepository] Followers/following recently fetched for user $userId (${DateTime.now().difference(lastFetch).inSeconds}s ago), skipping',
      );
      return ApiResponse.error(
        ApiError.networkError('Followers/following recently fetched'),
      );
    }

    // Mark fetch as in progress
    _followersFollowingFetchInProgress[userId] = true;

    try {
      final response = await _remoteDataSource.getFollowersFollowing(userId);

      // Only cache successful responses
      if (response.isSuccess && response.data != null) {
        print(
          '[ProfileRepository] Successfully fetched followers/following data for user $userId',
        );
        print(
          '[ProfileRepository] Followers: ${response.data!.followers.length}, Following: ${response.data!.followings.length}',
        );

        // Cache the successful response
        _followersFollowingCache[userId] = response.data!;
        _followersFollowingLastFetchTime[userId] = DateTime.now();

        return response;
      } else {
        print(
          '[ProfileRepository] Failed to fetch followers/following for user $userId: ${response.error?.message}',
        );
        return response;
      }
    } catch (e) {
      print(
        '[ProfileRepository] Error fetching followers/following for user $userId: $e',
      );
      return ApiResponse.error(
        ApiError.networkError(
          'Failed to fetch followers/following: ${e.toString()}',
        ),
      );
    } finally {
      // Always clean up the fetch flag
      _followersFollowingFetchInProgress[userId] = false;
    }
  }

  /// Clear cached followers/following data for a specific user
  /// Useful when user data changes (follow/unfollow operations)
  void clearFollowersFollowingCache(int userId) {
    _followersFollowingCache.remove(userId);
    _followersFollowingLastFetchTime.remove(userId);
    print(
      '[ProfileRepository] Cleared followers/following cache for user $userId',
    );
  }

  /// Clear all cached followers/following data
  /// Useful for logout or when user data becomes stale
  void clearAllFollowersFollowingCache() {
    _followersFollowingCache.clear();
    _followersFollowingLastFetchTime.clear();
    _followersFollowingFetchInProgress.clear();
    print('[ProfileRepository] Cleared all followers/following cache');
  }

  /// Track visitor when user visits another profile
  /// This is a fire-and-forget operation that doesn't affect user experience if it fails
  Future<void> trackVisitor({
    required int profileUserId,
    required int visitorUserId,
  }) async {
    try {
      await _remoteDataSource.trackVisitor(
        profileUserId: profileUserId,
        visitorUserId: visitorUserId,
      );
      debugPrint(
        '[ProfileRepository] Visitor tracked: visitor $visitorUserId visited profile $profileUserId',
      );
    } catch (e) {
      // Silently fail - visitor tracking shouldn't interrupt user experience
      debugPrint('[ProfileRepository] Failed to track visitor: $e');
    }
  }

  Map<String, dynamic> _decodeUserSetting(String? raw) {
    if (raw == null || raw.isEmpty) return <String, dynamic>{};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return Map<String, dynamic>.from(decoded);
      }
    } catch (e) {
      debugPrint('[ProfileRepository] Error parsing userSetting: $e');
    }
    return <String, dynamic>{};
  }
}

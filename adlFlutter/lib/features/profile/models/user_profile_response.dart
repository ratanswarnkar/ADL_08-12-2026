import 'package:flutter/foundation.dart';

import '../../agency/my_agency/models/agency.dart';
import '../../auth/models/user_data.dart';
import '../../auth/models/my_room.dart';
import '../../family/models/family_details.dart';
import '../../my_agency/models/seller_profile.dart';
import '../../settings/models/gift.dart';
import '../../store/models/gift_transaction.dart';

int _parseInt(dynamic value, int defaultValue) {
  if (value == null) return defaultValue;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) return int.tryParse(value) ?? defaultValue;
  return defaultValue;
}

/// Gift-wise totals from root-level `GiftTransactions` (newer API structure).
///
/// Example item:
/// {
///   "gift_id": 7,
///   "gift_name": "Bouquet",
///   "gift_image": "https://...",
///   "total_gifts": 33,
///   "total_diamonds": "263967",
///   ...
/// }
class GiftTransactionSummary {
  final int giftId;
  final String giftName;
  final String giftImage;
  final int totalGifts;
  final int totalDiamonds;
  final int? totalHostEarning;
  final int? totalPublisherEarning;
  final int totalAgencyAmount;
  final int totalReceiverAmount;
  final int totalAdminAmount;
  final int totalLuckyAmount;

  const GiftTransactionSummary({
    required this.giftId,
    required this.giftName,
    required this.giftImage,
    required this.totalGifts,
    required this.totalDiamonds,
    this.totalHostEarning,
    this.totalPublisherEarning,
    required this.totalAgencyAmount,
    required this.totalReceiverAmount,
    required this.totalAdminAmount,
    required this.totalLuckyAmount,
  });

  static int? _parseNullableInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  factory GiftTransactionSummary.fromJson(Map<String, dynamic> json) {
    final giftId = _parseInt(json['gift_id'], 0);
    return GiftTransactionSummary(
      giftId: giftId,
      giftName: json['gift_name'] as String? ?? '',
      giftImage: json['gift_image'] as String? ?? '',
      totalGifts: _parseInt(json['total_gifts'], 0),
      totalDiamonds: _parseInt(json['total_diamonds'], 0),
      totalHostEarning: _parseNullableInt(json['total_host_earning']),
      totalPublisherEarning: _parseNullableInt(json['total_publisher_earning']),
      totalAgencyAmount: _parseInt(json['total_agency_amount'], 0),
      totalReceiverAmount: _parseInt(json['total_receiver_amount'], 0),
      totalAdminAmount: _parseInt(json['total_admin_amount'], 0),
      totalLuckyAmount: _parseInt(json['total_lucky_amount'], 0),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'gift_id': giftId,
      'gift_name': giftName,
      'gift_image': giftImage,
      'total_gifts': totalGifts,
      'total_diamonds': totalDiamonds,
      'total_host_earning': totalHostEarning,
      'total_publisher_earning': totalPublisherEarning,
      'total_agency_amount': totalAgencyAmount,
      'total_receiver_amount': totalReceiverAmount,
      'total_admin_amount': totalAdminAmount,
      'total_lucky_amount': totalLuckyAmount,
    };
  }
}

/// Profile privilege from profileData.privillages
class ProfilePrivilege {
  final int id;
  final String name;
  final String? icon;

  ProfilePrivilege({required this.id, required this.name, this.icon});

  factory ProfilePrivilege.fromJson(Map<String, dynamic> json) {
    return ProfilePrivilege(
      id: _parseInt(json['id'], 0),
      name: json['name'] as String? ?? '',
      icon: json['icon'] as String?,
    );
  }
}

/// Profile background from profileData.profileBackgrounds
class ProfileBackgroundItem {
  final int id;
  final int userId;
  final String image;
  final int isActive;
  final String? createdAt;
  final String? updatedAt;

  ProfileBackgroundItem({
    required this.id,
    required this.userId,
    required this.image,
    this.isActive = 1,
    this.createdAt,
    this.updatedAt,
  });

  factory ProfileBackgroundItem.fromJson(Map<String, dynamic> json) {
    return ProfileBackgroundItem(
      id: _parseInt(json['id'], 0),
      userId: _parseInt(json['user_id'], 0),
      image: json['image'] as String? ?? '',
      isActive: _parseInt(json['is_active'], 1),
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'image': image,
    'is_active': isActive,
    'created_at': createdAt,
    'updated_at': updatedAt,
  };

  /// Full URL for display - if image is already a URL use as-is, else construct from base
  String getDisplayUrl(String baseUrl) {
    if (image.isEmpty) return '';
    if (image.startsWith('http://') || image.startsWith('https://')) {
      return image;
    }
    final base = baseUrl.endsWith('/') ? baseUrl : '$baseUrl/';
    return '$base$image';
  }
}

/// Avatar frame from profileData.avatar_frames
class ProfileAvatarFrame {
  final int id;
  final String avatarFrameName;

  ProfileAvatarFrame({required this.id, required this.avatarFrameName});

  factory ProfileAvatarFrame.fromJson(Map<String, dynamic> json) {
    return ProfileAvatarFrame(
      id: _parseInt(json['id'], 0),
      avatarFrameName:
          json['avatar_frame_name'] as String? ?? json['name'] as String? ?? '',
    );
  }
}

/// VIP level identification from profileData.vip_level_identification
class ProfileVipIdentification {
  final int id;
  final int? levelId;
  final String identificationName;
  final String? identificationImage;

  ProfileVipIdentification({
    required this.id,
    this.levelId,
    required this.identificationName,
    this.identificationImage,
  });

  factory ProfileVipIdentification.fromJson(Map<String, dynamic> json) {
    return ProfileVipIdentification(
      id: _parseInt(json['id'], 0),
      levelId: json['level_id'] as int?,
      identificationName: json['identification_name'] as String? ?? '',
      identificationImage: json['identification_image'] as String?,
    );
  }
}

/// Medal from root-level Medals
class ProfileMedal {
  final int id;
  final String name;
  final String? icon;
  final String? description;
  final int level;
  final int status;
  final String? createdAt;
  final String? deletedAt;
  final int isDeleted;

  ProfileMedal({
    required this.id,
    required this.name,
    this.icon,
    this.description,
    this.level = 0,
    this.status = 1,
    this.createdAt,
    this.deletedAt,
    this.isDeleted = 0,
  });

  factory ProfileMedal.fromJson(Map<String, dynamic> json) {
    final iconRaw = json['icon'];
    final icon = iconRaw is String && iconRaw.isNotEmpty ? iconRaw : null;
    return ProfileMedal(
      id: _parseInt(json['id'], 0),
      name: (json['name'] as String?) ?? '',
      icon: icon,
      description: json['description'] as String?,
      level: _parseInt(json['level'], 0),
      status: _parseInt(json['status'], 1),
      createdAt: json['created_at'] as String?,
      deletedAt: json['deleted_at'] as String?,
      isDeleted: _parseInt(json['is_deleted'], 0),
    );
  }
}

/// Tag from root-level Tags
class ProfileTag {
  final int id;
  final String name;
  final String? description;
  final String? icon;
  final int status;
  final String? createdAt;
  final int isDeleted;

  ProfileTag({
    required this.id,
    required this.name,
    this.description,
    this.icon,
    this.status = 1,
    this.createdAt,
    this.isDeleted = 0,
  });

  factory ProfileTag.fromJson(Map<String, dynamic> json) {
    return ProfileTag(
      id: _parseInt(json['id'], 0),
      name: json['name'] as String? ?? '',
      description: json['description'] as String?,
      icon: json['icon'] as String?,
      status: _parseInt(json['status'], 1),
      createdAt: json['created_at'] as String?,
      isDeleted: _parseInt(json['is_deleted'], 0),
    );
  }
}

/// VIP level from profileData.vip_level
class ProfileVipLevel {
  final int id;
  final String? levelName;
  final String? levelImage;
  final String? levelBg;

  ProfileVipLevel({
    required this.id,
    this.levelName,
    this.levelImage,
    this.levelBg,
  });

  factory ProfileVipLevel.fromJson(Map<String, dynamic> json) {
    return ProfileVipLevel(
      id: _parseInt(json['id'], 0),
      levelName: json['level_name'] as String?,
      levelImage: json['level_image'] as String?,
      levelBg: json['level_bg'] as String?,
    );
  }
}

class UserProfileResponse {
  final bool status;
  final String message;
  final UserData? profileData;
  final Map<String, dynamic>? userSetting;
  final Map<String, dynamic>? userLocation;
  final Map<String, dynamic>? userSpecis;
  final List<Map<String, dynamic>> posts;
  final int followers;
  final int following;
  final bool isFollowing;
  final int diamonds;
  final int golds;
  final int charismaScore;
  final List<GiftTransaction> giftTransactions;

  /// Gift-wise totals from root-level `GiftTransactions` (newer API structure)
  final List<GiftTransactionSummary> giftTransactionSummaries;
  // From profileData (new API structure)
  final ProfileVipLevel? vipLevel;
  final List<ProfilePrivilege> privillages;
  final List<ProfileVipIdentification> vipLevelIdentification;
  final List<Gift> purchasedGifts;

  /// Avatar frames from profileData.avatar_frames
  final List<ProfileAvatarFrame> avatarFrames;

  /// Root-level MyFamilyDetails (full family object for current user).
  /// Keep as-is from API to reuse directly for Edit/Update flow.
  final Map<String, dynamic>? myFamilyDetails;

  /// From API FamilyDetails (root) - display only, not persisted to local DB
  final FamilyDetails? familyDetails;

  /// Root-level Medals from API
  final List<ProfileMedal> medals;

  /// Root-level Tags from API
  final List<ProfileTag> tags;

  /// Profile backgrounds from profileData.profileBackgrounds (user's cover images)
  final List<ProfileBackgroundItem> profileBackgrounds;

  /// True when the payload carried `agency_id` / `my_agency` keys (even if null),
  /// so a null value means the user is no longer in any agency.
  final bool hasAgencyInfo;

  UserProfileResponse({
    required this.status,
    required this.message,
    this.profileData,
    this.userSetting,
    this.userLocation,
    this.userSpecis,
    this.posts = const [],
    required this.followers,
    required this.following,
    this.isFollowing = false,
    required this.diamonds,
    required this.golds,
    required this.charismaScore,
    this.giftTransactions = const [],
    this.giftTransactionSummaries = const [],
    this.vipLevel,
    this.privillages = const [],
    this.vipLevelIdentification = const [],
    this.purchasedGifts = const [],
    this.avatarFrames = const [],
    this.myFamilyDetails,
    this.familyDetails,
    this.medals = const [],
    this.tags = const [],
    this.profileBackgrounds = const [],
    this.hasAgencyInfo = false,
  });

  factory UserProfileResponse.fromJson(Map<String, dynamic> json) {
    // Debug: Print the entire JSON to see structure
    print(
      '[UserProfileResponse] Parsing response. Keys: ${json.keys.toList()}',
    );
    print('[UserProfileResponse] my_room at root: ${json['my_room']}');

    final userSettingMap = json['userSetting'] != null
        ? Map<String, dynamic>.from(json['userSetting'] as Map<String, dynamic>)
        : null;
    final userLocationMap = json['userLocation'] != null
        ? Map<String, dynamic>.from(
            json['userLocation'] as Map<String, dynamic>,
          )
        : null;
    final userSpecisMap = json['userSpecis'] != null
        ? Map<String, dynamic>.from(json['userSpecis'] as Map<String, dynamic>)
        : null;
    // Support both 'post' and 'my_post' - merge so user's own posts are included
    final postList = (json['post'] as List<dynamic>? ?? [])
        .map((p) => Map<String, dynamic>.from(p as Map))
        .toList();
    final myPostList = (json['my_post'] as List<dynamic>? ?? [])
        .map((p) => Map<String, dynamic>.from(p as Map))
        .toList();
    final postsList = [...postList];
    final seenIds = postsList.map((p) => p['id']).toSet();
    for (final p in myPostList) {
      if (!seenIds.contains(p['id'])) {
        postsList.add(p);
        seenIds.add(p['id']);
      }
    }
    final sellerProfile = json['sellerProfile'] != null
        ? Map<String, dynamic>.from(
            json['sellerProfile'] as Map<String, dynamic>,
          )
        : null;
    // Parse profileData - support both flat structure and new nested structure (profileData.user)
    UserData? profileData;
    var hasAgencyInfo =
        json.containsKey('agency_id') || json.containsKey('my_agency');
    if (json['profileData'] != null) {
      final profileDataMap = Map<String, dynamic>.from(
        json['profileData'] as Map<String, dynamic>,
      );

      // New API: profileData contains { user, vip_level, privillages, vip_level_identification, purchased_gifts }
      // Extract user map - either directly from profileData (old) or from profileData.user (new)
      Map<String, dynamic> userMap;
      if (profileDataMap['user'] != null && profileDataMap['user'] is Map) {
        userMap = Map<String, dynamic>.from(
          profileDataMap['user'] as Map<String, dynamic>,
        );
        // Merge vip_level_id from profileData.vip_level if present
        final vipLevel = profileDataMap['vip_level'];
        if (vipLevel != null && vipLevel is Map && vipLevel['id'] != null) {
          userMap['vip_level_id'] = _parseInt(vipLevel['id'], 0);
        }
      } else {
        userMap = Map<String, dynamic>.from(profileDataMap);
      }

      // Add fields from root level
      userMap['followers'] = _parseInt(json['followers'], 0);
      userMap['following'] = _parseInt(json['following'], 0);
      if (json['family_id'] != null) userMap['family_id'] = json['family_id'];
      userMap['user_setting'] = userSettingMap;
      userMap['question_answers'] =
          json['getQuestionAnswers'] ?? json['question_answers'];
      userMap['user_specis'] = userSpecisMap;
      if (userLocationMap != null) {
        userMap['user_location'] = userLocationMap;
      } else if (json['user_location'] != null) {
        userMap['user_location'] = json['user_location'];
      }
      if (postsList.isNotEmpty) {
        userMap['posts'] = postsList;
      } else if (json['posts'] != null) {
        userMap['posts'] = json['posts'];
      }
      if (json['sellerProfile'] != null) {
        userMap['seller_profile'] = sellerProfile;
      }
      // allAppliedEffect / applied_effects - check root, profileData, profileData.user (room members use applied_effects)
      final allAppliedEffectRaw =
          json['allAppliedEffect'] ??
          json['all_applied_effect'] ??
          json['applied_effects'] ??
          json['appliedEffects'] ??
          profileDataMap['allAppliedEffect'] ??
          profileDataMap['all_applied_effect'] ??
          profileDataMap['applied_effects'] ??
          profileDataMap['appliedEffects'] ??
          userMap['allAppliedEffect'] ??
          userMap['all_applied_effect'] ??
          userMap['applied_effects'] ??
          userMap['appliedEffects'];
      if (allAppliedEffectRaw != null) {
        userMap['all_applied_effect'] = allAppliedEffectRaw;
      }

      hasAgencyInfo =
          hasAgencyInfo ||
          userMap.containsKey('agency_id') ||
          profileDataMap.containsKey('agency_id') ||
          profileDataMap.containsKey('my_agency');

      // Agency id may live on user, profileData, or root after create/join.
      final agencyIdRaw =
          userMap['agency_id'] ??
          profileDataMap['agency_id'] ??
          json['agency_id'];
      if (agencyIdRaw != null) {
        userMap['agency_id'] = agencyIdRaw;
      }

      profileData = UserData.fromProfileJson(userMap);

      // Parse my_room - check both root level and inside profileData
      Map<String, dynamic>? myRoomJson;

      // First check root level
      if (json['my_room'] != null) {
        print('[UserProfileResponse] Found my_room at root level');
        if (json['my_room'] is Map) {
          myRoomJson = Map<String, dynamic>.from(
            json['my_room'] as Map<String, dynamic>,
          );
        } else {
          print(
            '[UserProfileResponse] my_room at root is not a Map, type: ${json['my_room'].runtimeType}',
          );
        }
      }

      // Also check inside profileData (in case it's nested there)
      if (myRoomJson == null && profileDataMap['my_room'] != null) {
        print('[UserProfileResponse] Found my_room inside profileData');
        if (profileDataMap['my_room'] is Map) {
          myRoomJson = Map<String, dynamic>.from(
            profileDataMap['my_room'] as Map<String, dynamic>,
          );
        } else {
          print(
            '[UserProfileResponse] my_room in profileData is not a Map, type: ${profileDataMap['my_room'].runtimeType}',
          );
        }
      }

      if (myRoomJson != null) {
        try {
          print('[UserProfileResponse] Parsing my_room: $myRoomJson');
          final myRoom = MyRoom.fromJson(myRoomJson);
          print(
            '[UserProfileResponse] Successfully parsed my_room: id=${myRoom.id}, roomCode=${myRoom.roomCode}',
          );
          // Add myRoom to profileData using copyWith
          profileData = profileData.copyWith(myRoom: myRoom);
          print(
            '[UserProfileResponse] Added myRoom to profileData: ${profileData.myRoom?.id}',
          );
        } catch (e, stackTrace) {
          print('[UserProfileResponse] Error parsing my_room: $e');
          print('[UserProfileResponse] Stack trace: $stackTrace');
          // If parsing fails, set myRoom to null (room data is invalid)
          if (profileData != null) {
            profileData = profileData.copyWith(myRoom: null);
          }
        }
      } else {
        print(
          '[UserProfileResponse] my_room not found in response - setting to null',
        );
        // Explicitly set myRoom to null if not found in response (room was deleted)
        profileData = profileData.copyWith(myRoom: null);
      }
      // myAgency
      Map<String, dynamic>? myAgencyJson;

      // First check root level
      if (json['my_agency'] != null) {
        print('[UserProfileResponse] Found my_agency at root level');
        if (json['my_agency'] is Map) {
          myAgencyJson = Map<String, dynamic>.from(
            json['my_agency'] as Map<String, dynamic>,
          );
        } else {
          print(
            '[UserProfileResponse] my_agency at root is not a Map, type: ${json['my_agency'].runtimeType}',
          );
        }
      }

      // Also check inside profileData (in case it's nested there)
      if (myAgencyJson == null && profileDataMap['my_agency'] != null) {
        print('[UserProfileResponse] Found my_agency inside profileData');
        if (profileDataMap['my_agency'] is Map) {
          myAgencyJson = Map<String, dynamic>.from(
            profileDataMap['my_agency'] as Map<String, dynamic>,
          );
        } else {
          print(
            '[UserProfileResponse] my_agency in profileData is not a Map, type: ${profileDataMap['my_agency'].runtimeType}',
          );
        }
      }

      if (myAgencyJson != null) {
        try {
          print('[UserProfileResponse] Parsing my_agency: $myAgencyJson');
          final myAgency = Agency.fromJson(myAgencyJson);
          print(
            '[UserProfileResponse] Successfully parsed my_agency: id=${myAgency.id}, agencyName=${myAgency.agencyName}',
          );
          if (profileData != null) {
            profileData = profileData.copyWith(
              myAgency: myAgency,
              agencyId: myAgency.id > 0 ? myAgency.id : profileData.agencyId,
            );
            print(
              '[UserProfileResponse] Added myAgency to profileData: ${profileData.myAgency?.id}',
            );
          }
        } catch (e, stackTrace) {
          print('[UserProfileResponse] Error parsing my_agency: $e');
          print('[UserProfileResponse] Stack trace: $stackTrace');
          // Keep agency_id if present; only drop broken my_agency object.
          if (profileData != null) {
            final keepId = profileData.agencyId;
            profileData = profileData.copyWith(
              clearMyAgency: true,
              agencyId: keepId,
              clearAgencyId: keepId == null || keepId <= 0,
            );
          }
        }
      } else {
        print(
          '[UserProfileResponse] my_agency not found/null in response',
        );
        // Do NOT wipe agency_id when profile only has agency_id (common right after create).
        if (profileData != null) {
          final keepId = profileData.agencyId;
          if (keepId != null && keepId > 0) {
            profileData = profileData.copyWith(
              agencyId: keepId,
              myAgency: profileData.myAgency ?? Agency.minimalStub(keepId),
            );
          } else {
            profileData = profileData.copyWith(
              clearMyAgency: true,
              clearAgencyId: true,
            );
          }
        }
      }

      SellerProfile? parsedSellerProfile;
      final sellerProfileRaw = json['seller_profile']; // root level

      if (sellerProfileRaw != null &&
          sellerProfileRaw is List &&
          sellerProfileRaw.isNotEmpty) {
        final first = sellerProfileRaw.first;
        if (first is Map<String, dynamic>) {
          try {
            parsedSellerProfile = SellerProfile.fromJson(first);
            print(
              '[UserProfileResponse] seller_profile parsed: id=${parsedSellerProfile.id}',
            );
          } catch (e) {
            print('[UserProfileResponse] Error parsing seller_profile: $e');
          }
        }
      }

      // Add to profileData
      if (profileData != null) {
        profileData = profileData.copyWith(sellerProfile: parsedSellerProfile);
      }

      // Add parsedSellerProfile to profileData if profileData exists
      if (profileData != null) {
        profileData = profileData.copyWith(sellerProfile: parsedSellerProfile);
      } else {
        print(
          '[UserProfileResponse] profileData is null, cannot assign sellerProfile',
        );
      }

      // Add parsedSellerProfile to profileData
      if (profileData != null && parsedSellerProfile != null) {
        profileData = profileData.copyWith(sellerProfile: parsedSellerProfile);
      }
      // SellerProfile? parsedSellerProfile;
      //
      // if (sellerProfileRaw != null) {
      //   Map<String, dynamic>? sellerMap;
      //   if (sellerProfileRaw is List && sellerProfileRaw.isNotEmpty) {
      //     final first = sellerProfileRaw.first;
      //     if (first is Map<String, dynamic>) sellerMap = first;
      //   } else if (sellerProfileRaw is Map<String, dynamic>) {
      //     sellerMap = sellerProfileRaw;
      //   }
      //   if (sellerMap != null) {
      //     try {
      //       parsedSellerProfile = SellerProfile.fromJson(sellerMap);
      //     } catch (_) {}
      //   }
      // }

      // Only overwrite if parsedSellerProfile is not null
      if (profileData != null && parsedSellerProfile != null) {
        profileData = profileData.copyWith(sellerProfile: parsedSellerProfile);
      }
      // Agar null hai, DB me purana sellerProfile safe rahega
    }

    // Parse vip_level, privillages, vip_level_identification, purchased_gifts from profileData (new API)
    ProfileVipLevel? vipLevel;
    final privillagesList = <ProfilePrivilege>[];
    final vipLevelIdentificationList = <ProfileVipIdentification>[];
    final purchasedGiftsList = <Gift>[];
    final avatarFramesList = <ProfileAvatarFrame>[];

    // Helper to read list from multiple possible containers
    List<dynamic> _extractList(dynamic container, String key) {
      if (container is Map) {
        final raw = container[key];
        if (raw is List) return raw;
      }
      return const [];
    }

    // Prefer profileData.* (self profile API), but also support root/data/model.* (visited profile API)
    final profileDataMap = json['profileData'] is Map<String, dynamic>
        ? json['profileData'] as Map<String, dynamic>
        : null;

    // vip_level
    final vipLevelSource =
        profileDataMap ??
        (json['data'] is Map<String, dynamic>
            ? json['data'] as Map<String, dynamic>
            : null) ??
        (json['model'] is Map<String, dynamic>
            ? json['model'] as Map<String, dynamic>
            : null) ??
        json;
    if (vipLevelSource['vip_level'] != null &&
        vipLevelSource['vip_level'] is Map) {
      try {
        vipLevel = ProfileVipLevel.fromJson(
          Map<String, dynamic>.from(vipLevelSource['vip_level'] as Map),
        );
      } catch (_) {}
    }

    // privillages
    List<dynamic> privRaw = _extractList(profileDataMap, 'privillages');
    if (privRaw.isEmpty) {
      privRaw = _extractList(json, 'privillages');
      if (privRaw.isEmpty) {
        privRaw = _extractList(json['data'], 'privillages');
      }
      if (privRaw.isEmpty) {
        privRaw = _extractList(json['model'], 'privillages');
      }
    }
    for (final e in privRaw) {
      if (e is Map<String, dynamic>) {
        try {
          privillagesList.add(ProfilePrivilege.fromJson(e));
        } catch (_) {}
      }
    }

    // vip_level_identification
    List<dynamic> vipIdRaw = _extractList(
      profileDataMap,
      'vip_level_identification',
    );
    if (vipIdRaw.isEmpty) {
      vipIdRaw = _extractList(json, 'vip_level_identification');
      if (vipIdRaw.isEmpty) {
        vipIdRaw = _extractList(json['data'], 'vip_level_identification');
      }
      if (vipIdRaw.isEmpty) {
        vipIdRaw = _extractList(json['model'], 'vip_level_identification');
      }
    }
    for (final e in vipIdRaw) {
      if (e is Map<String, dynamic>) {
        try {
          vipLevelIdentificationList.add(ProfileVipIdentification.fromJson(e));
        } catch (_) {}
      }
    }

    // purchased_gifts
    List<dynamic> pgRaw = _extractList(profileDataMap, 'purchased_gifts');
    if (pgRaw.isEmpty) {
      pgRaw = _extractList(json, 'purchased_gifts');
      if (pgRaw.isEmpty) {
        pgRaw = _extractList(json['data'], 'purchased_gifts');
      }
      if (pgRaw.isEmpty) {
        pgRaw = _extractList(json['model'], 'purchased_gifts');
      }
    }
    for (final e in pgRaw) {
      if (e is Map) {
        try {
          purchasedGiftsList.add(
            Gift.fromJson(Map<String, dynamic>.from(e)),
          );
        } catch (_) {}
      }
    }

    // avatar_frames
    List<dynamic> afRaw = _extractList(profileDataMap, 'avatar_frames');
    if (afRaw.isEmpty) {
      afRaw = _extractList(json, 'avatar_frames');
      if (afRaw.isEmpty) {
        afRaw = _extractList(json['data'], 'avatar_frames');
      }
      if (afRaw.isEmpty) {
        afRaw = _extractList(json['model'], 'avatar_frames');
      }
    }
    for (final e in afRaw) {
      if (e != null && e is Map) {
        try {
          avatarFramesList.add(
            ProfileAvatarFrame.fromJson(Map<String, dynamic>.from(e)),
          );
        } catch (_) {}
      }
    }

    // Parse FamilyDetails (root level)
    FamilyDetails? familyDetails;
    if (json['FamilyDetails'] != null && json['FamilyDetails'] is Map) {
      try {
        familyDetails = FamilyDetails.fromJson(
          Map<String, dynamic>.from(json['FamilyDetails'] as Map),
        );
      } catch (_) {}
    }

    // Parse MyFamilyDetails (root level) - exact map from API
    Map<String, dynamic>? myFamilyDetails;
    if (json['MyFamilyDetails'] != null && json['MyFamilyDetails'] is Map) {
      try {
        myFamilyDetails = Map<String, dynamic>.from(
          json['MyFamilyDetails'] as Map,
        );
      } catch (_) {}
    }

    // Parse Medals - check root, data, model, profileData (API may nest differently)
    List<dynamic> medalsRaw =
        (json['Medals'] ?? json['medals']) as List<dynamic>? ?? [];
    if (medalsRaw.isEmpty) {
      for (final src in [json['data'], json['model'], json['profileData']]) {
        if (src is Map) {
          final m = (src['Medals'] ?? src['medals']) as List<dynamic>?;
          if (m != null && m.isNotEmpty) {
            medalsRaw = m;
            break;
          }
        }
      }
    }
    if (medalsRaw.isEmpty && json['profileData'] is Map) {
      final pd = json['profileData'] as Map;
      medalsRaw = (pd['Medals'] ?? pd['medals']) as List<dynamic>? ?? [];
    }
    final medalsList = <ProfileMedal>[];
    for (final e in medalsRaw) {
      if (e != null && e is Map) {
        try {
          medalsList.add(ProfileMedal.fromJson(Map<String, dynamic>.from(e)));
        } catch (parseErr) {
          if (kDebugMode) {
            debugPrint('[UserProfileResponse] Medal parse error: $parseErr');
          }
        }
      }
    }
    if (kDebugMode && medalsRaw.isNotEmpty) {
      debugPrint(
        '[UserProfileResponse] Medals: raw=${medalsRaw.length}, parsed=${medalsList.length}',
      );
    }

    // Parse Tags - check root, data, model, profileData (API may nest differently)
    List<dynamic> tagsRaw =
        (json['Tags'] ?? json['tags']) as List<dynamic>? ?? [];
    if (tagsRaw.isEmpty) {
      for (final src in [json['data'], json['model'], json['profileData']]) {
        if (src is Map) {
          final t = (src['Tags'] ?? src['tags']) as List<dynamic>?;
          if (t != null && t.isNotEmpty) {
            tagsRaw = t;
            break;
          }
        }
      }
    }
    if (tagsRaw.isEmpty && json['profileData'] is Map) {
      final pd = json['profileData'] as Map;
      tagsRaw = (pd['Tags'] ?? pd['tags']) as List<dynamic>? ?? [];
    }
    final tagsList = <ProfileTag>[];
    for (final e in tagsRaw) {
      if (e != null && e is Map) {
        try {
          tagsList.add(ProfileTag.fromJson(Map<String, dynamic>.from(e)));
        } catch (_) {}
      }
    }
    if (kDebugMode && tagsRaw.isNotEmpty) {
      debugPrint(
        '[UserProfileResponse] Tags: raw=${tagsRaw.length}, parsed=${tagsList.length}',
      );
    }

    // Parse profileBackgrounds from profileData.profileBackgrounds (API: profileData.profileBackgrounds)
    List<dynamic> pbRaw = _extractList(profileDataMap, 'profileBackgrounds');
    if (pbRaw.isEmpty) {
      pbRaw = _extractList(json, 'profileBackgrounds');
    }
    if (pbRaw.isEmpty && json['profileData'] is Map) {
      pbRaw = _extractList(json['profileData'] as Map, 'profileBackgrounds');
    }
    if (pbRaw.isEmpty) {
      pbRaw = _extractList(json, 'profile_backgrounds');
    }
    final profileBackgroundsList = <ProfileBackgroundItem>[];
    for (final e in pbRaw) {
      if (e != null && e is Map) {
        try {
          profileBackgroundsList.add(
            ProfileBackgroundItem.fromJson(Map<String, dynamic>.from(e)),
          );
        } catch (_) {}
      }
    }

    // Parse GiftTransactions - skip items that fail to parse (e.g. null ids)
    final giftTransactionsRaw =
        json['GiftTransactions'] as List<dynamic>? ?? [];
    final giftTransactionsList = <GiftTransaction>[];
    final giftTransactionSummaryList = <GiftTransactionSummary>[];
    for (final e in giftTransactionsRaw) {
      if (e is! Map<String, dynamic>) continue;
      try {
        // Old API transaction rows have `id`, `user_id`, ...
        final hasOldTxnFields = e.containsKey('id') || e.containsKey('user_id');
        // New API summary rows have `gift_name`, `total_diamonds`, ...
        final hasSummaryFields =
            e.containsKey('gift_name') || e.containsKey('total_diamonds');

        if (hasOldTxnFields && !hasSummaryFields) {
          giftTransactionsList.add(GiftTransaction.fromJson(e));
        } else if (hasSummaryFields) {
          giftTransactionSummaryList.add(GiftTransactionSummary.fromJson(e));
        } else {
          // Try old format as fallback (keeps previous behavior)
          giftTransactionsList.add(GiftTransaction.fromJson(e));
        }
      } catch (_) {
        // Skip invalid gift transaction items
      }
    }

    return UserProfileResponse(
      status: json['status'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      profileData: profileData,
      userSetting: userSettingMap,
      userLocation: userLocationMap,
      userSpecis: userSpecisMap,
      posts: postsList,
      followers: _parseInt(json['followers'], 0),
      following: _parseInt(json['following'], 0),
      isFollowing: json['is_following'] as bool? ?? false,
      diamonds: _parseInt(json['diamonds'], 0),
      golds: _parseInt(json['golds'], 0),
      charismaScore: _parseInt(
        json['chrisma_score'] ?? json['charisma_score'] ?? json['charm'] ?? json['charisma'],
        0,
      ),
      giftTransactions: giftTransactionsList,
      giftTransactionSummaries: giftTransactionSummaryList,
      vipLevel: vipLevel,
      privillages: privillagesList,
      vipLevelIdentification: vipLevelIdentificationList,
      purchasedGifts: purchasedGiftsList,
      avatarFrames: avatarFramesList,
      myFamilyDetails: myFamilyDetails,
      familyDetails: familyDetails,
      medals: medalsList,
      tags: tagsList,
      profileBackgrounds: profileBackgroundsList,
      hasAgencyInfo: hasAgencyInfo,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
      if (profileData != null) 'profileData': profileData!.toJson(),
      if (userSetting != null) 'userSetting': userSetting,
      if (userLocation != null) 'userLocation': userLocation,
      if (userSpecis != null) 'userSpecis': userSpecis,
      'post': posts,
      'followers': followers,
      'following': following,
      'is_following': isFollowing,
      'diamonds': diamonds,
      'golds': golds,
      'chrisma_score': charismaScore,
      // Preserve whichever format we have.
      'GiftTransactions': giftTransactionSummaries.isNotEmpty
          ? giftTransactionSummaries.map((e) => e.toJson()).toList()
          : giftTransactions.map((e) => e.toJson()).toList(),
    };
  }
}

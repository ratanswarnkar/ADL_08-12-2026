import 'dart:convert';

import '../../agency/my_agency/models/agency.dart';
import 'applied_effect.dart';
import 'my_room.dart';
import '../../my_agency/models/seller_profile.dart';

class UserData {
  final int id;
  final String? userid;
  final String? username;
  final String? email;
  final String? name;
  final String? phone;
  final String? gender;
  final String? dob;
  final String? age;
  final String? avatarUrl;
  final String? interestedIn; // JSON string
  final String? contentLanguage;
  final String? education;
  final String? spokenLanguage;
  final String? fcmToken;
  final int? status;
  final String? emailVerifiedAt;
  final String? createdAt;
  final String? updatedAt;
  final int? followers;
  final int? following;
  final int? visitors;
  final String? userSetting; // JSON string
  final String? questionAnswers; // JSON string for getQuestionAnswers
  final String? userSpecis; // JSON string
  final String? userLocation; // JSON string
  final String? posts; // JSON string
  final String? verifyAudioUrl;
  final int? onlineStatus;
  final int? isVerified;
  final String? rashi;
  final String? lastCallMatch;
  final MyRoom? myRoom;
  final SellerProfile? sellerProfile;
  final List<AppliedEffect>? allAppliedEffect;
  final int? vipLevelId;
  final int? level;
  final int? isAllowCoinSeller;
  final int? familyId;
  final int? isRoomJoin;
  final int? agencyId;
  final Agency? myAgency;
  final int? superbeans;

  UserData({
    required this.id,
    this.userid,
    this.username,
    this.email,
    this.name,
    this.phone,
    this.gender,
    this.dob,
    this.age,
    this.avatarUrl,
    this.interestedIn,
    this.contentLanguage,
    this.education,
    this.spokenLanguage,
    this.fcmToken,
    this.status,
    this.emailVerifiedAt,
    this.createdAt,
    this.updatedAt,
    this.followers,
    this.following,
    this.visitors,
    this.userSetting,
    this.questionAnswers,
    this.userSpecis,
    this.userLocation,
    this.posts,
    this.verifyAudioUrl,
    this.onlineStatus,
    this.isVerified,
    this.rashi,
    this.lastCallMatch,
    this.myRoom,
    this.sellerProfile,
    this.allAppliedEffect,
    this.vipLevelId,
    this.level,
    this.isAllowCoinSeller,
    this.familyId,
    this.isRoomJoin,
    this.agencyId,
    this.myAgency,
    this.superbeans,
  });

  factory UserData.fromJson(Map<String, dynamic> json) {
    // Handle interested_in - can be string (JSON) or array
    String? interestedInString;
    if (json['interested_in'] != null) {
      if (json['interested_in'] is List) {
        // Convert array to JSON string
        interestedInString = jsonEncode(json['interested_in']);
      } else {
        interestedInString = json['interested_in'] as String?;
      }
    }

    print("seller profile: ${json['seller_profile']}");

    Agency? parsedMyAgency;
    final myAgencyRaw = json['my_agency'];
    if (myAgencyRaw != null) {
      parsedMyAgency = myAgencyRaw is String
          ? Agency.fromJson(
              jsonDecode(myAgencyRaw as String) as Map<String, dynamic>,
            )
          : Agency.fromJson(myAgencyRaw as Map<String, dynamic>);
    }

    final parsedAgencyId =
        _parseAgencyId(json['agency_id']) ??
        (parsedMyAgency != null && parsedMyAgency.id > 0
            ? parsedMyAgency.id
            : null);

    return UserData(
      id: json['id'] as int,
      userid: json['userid']?.toString(),
      username: json['username'] as String?,
      email: json['email'] as String?,
      name: json['name'] as String?,
      phone: json['phone'] as String?,
      gender: json['gender'] as String?,
      dob: json['dob'] as String?,
      age: json['age'] != null ? json['age'].toString() : null,
      avatarUrl: json['avatar_url'] as String?,
      interestedIn: interestedInString,
      contentLanguage: json['content_language'] as String?,
      education: json['education'] as String?,
      spokenLanguage: json['spoken_language'] as String?,
      fcmToken: json['fcm_token'] as String?,
      status: json['status'] as int?,
      emailVerifiedAt: json['email_verified_at'] as String?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
      followers: json['followers'] as int?,
      following: json['following'] as int?,
      visitors: json['VisitorCount'] as int?,
      userSetting: _jsonStringOrNull(json['user_setting']),
      questionAnswers: _jsonStringOrNull(json['question_answers']),
      userSpecis: _jsonStringOrNull(json['user_specis']),
      userLocation: json['user_location'] != null
          ? json['user_location'] as String?
          : null,
      posts: json['posts'] != null ? json['posts'] as String? : null,
      verifyAudioUrl: json['verify_audio_url'] as String?,
      onlineStatus: json['online_status'] as int?,
      isVerified: json['is_verified'] as int?,
      rashi: json['rashi'] as String?,
      lastCallMatch: json['last_call_match'] as String?,
      myRoom: json['my_room'] != null
          ? (json['my_room'] is String
                ? MyRoom.fromJsonString(json['my_room'] as String)
                : MyRoom.fromJson(json['my_room'] as Map<String, dynamic>))
          : null,
      sellerProfile: _parseSellerProfile(
        json['seller_profile'] ?? json['sellerProfile'],
      ),
      allAppliedEffect: _parseAllAppliedEffect(
        json['all_applied_effect'] ??
            json['allAppliedEffect'] ??
            json['applied_effects'] ??
            json['appliedEffects'],
      ),
      vipLevelId: _parseOptionalInt(json['vip_level_id']),
      level: _parseOptionalInt(json['level']),
      isAllowCoinSeller: json['is_allow_coin_seller'] as int?,
      familyId: json['family_id'] as int?,
      isRoomJoin: json['is_room_join'] as int?,
      agencyId: parsedAgencyId,
      myAgency: parsedMyAgency,
      superbeans: _parseOptionalInt(json['superbeans']),
    );
  }

  /// Factory constructor for profile API response
  /// Handles the profileData structure from user-profile endpoint
  factory UserData.fromProfileJson(Map<String, dynamic> json) {
    // Handle interested_in - can be array from profile API
    print("seller_profile ${json['seller_profile']}");
    String? interestedInString;
    if (json['interested_in'] != null) {
      if (json['interested_in'] is List) {
        // Convert array to JSON string for storage
        interestedInString = jsonEncode(json['interested_in']);
      } else {
        interestedInString = json['interested_in'] as String?;
      }
    }

    String? userLocationJson;
    final locationValue = json['user_location'] ?? json['userLocation'];
    if (locationValue != null) {
      userLocationJson = locationValue is String
          ? locationValue
          : jsonEncode(locationValue);
    }

    String? postsJson;
    final postsValue = json['posts'] ?? json['post'];
    if (postsValue != null) {
      postsJson = postsValue is String ? postsValue : jsonEncode(postsValue);
    }

    // Handle name field - combine first_name and last_name if available
    String? name = json['name'] as String?;
    if (name == null || name.isEmpty) {
      final firstName = json['first_name'] as String?;
      final lastName = json['last_name'] as String?;
      if (firstName != null || lastName != null) {
        name = [
          firstName,
          lastName,
        ].where((s) => s != null && s.isNotEmpty).join(' ');
      }
    }

    return UserData(
      id: json['id'] as int,
      userid: json['userid']?.toString(),
      username: json['username'] as String?,
      email: json['email'] as String?,
      name: name,
      phone: json['phone'] as String?,
      gender: json['gender'] as String?,
      dob: json['dob'] as String?,
      age: json['age'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      interestedIn: interestedInString,
      contentLanguage: json['content_language'] as String?,
      education: json['education'] as String?,
      spokenLanguage: json['spoken_language'] as String?,
      fcmToken: json['fcm_token'] as String?,
      status: json['status'] as int?,
      emailVerifiedAt: json['email_verified_at'] as String?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
      followers: json['followers'] as int? ?? 0,
      following: json['following'] as int? ?? 0,
      visitors: json['VisitorCount'] as int? ?? 0,
      userSetting: json['user_setting'] != null
          ? jsonEncode(json['user_setting'])
          : null,
      questionAnswers: json['question_answers'] != null
          ? jsonEncode(json['question_answers'])
          : null,
      userSpecis: json['user_specis'] != null
          ? jsonEncode(json['user_specis'])
          : null,
      userLocation: userLocationJson,
      posts: postsJson,
      verifyAudioUrl: json['verify_audio_url'] as String?,
      onlineStatus: json['online_status'] as int?,
      isVerified: json['is_verified'] as int?,
      rashi: json['rashi'] as String?,
      lastCallMatch: json['last_call_match'] as String?,
      myRoom: null, // myRoom is parsed separately from profile response
      sellerProfile: _parseSellerProfile(
        json['seller_profile'] ?? json['sellerProfile'],
      ),
      allAppliedEffect: _parseAllAppliedEffect(
        json['all_applied_effect'] ??
            json['allAppliedEffect'] ??
            json['applied_effects'] ??
            json['appliedEffects'],
      ),
      vipLevelId: _parseOptionalInt(json['vip_level_id']),
      level: _parseOptionalInt(json['level']),
      isAllowCoinSeller: json['is_allow_coin_seller'] as int?,
      familyId: json['family_id'] as int?,
      isRoomJoin: json['is_room_join'] as int?,
      agencyId: _parseAgencyId(json['agency_id']),
      myAgency: null, // fetched via /agency/:id when agency_id is set
      superbeans: _parseOptionalInt(json['superbeans']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      if (userid != null) 'userid': userid,
      if (username != null) 'username': username,
      if (email != null) 'email': email,
      if (name != null) 'name': name,
      if (phone != null) 'phone': phone,
      if (gender != null) 'gender': gender,
      if (dob != null) 'dob': dob,
      if (age != null) 'age': age,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
      if (interestedIn != null) 'interested_in': interestedIn,
      if (contentLanguage != null) 'content_language': contentLanguage,
      if (education != null) 'education': education,
      if (spokenLanguage != null) 'spoken_language': spokenLanguage,
      if (fcmToken != null) 'fcm_token': fcmToken,
      if (status != null) 'status': status,
      if (emailVerifiedAt != null) 'email_verified_at': emailVerifiedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (followers != null) 'followers': followers,
      if (following != null) 'following': following,
      if (userSetting != null) 'user_setting': userSetting,
      if (questionAnswers != null) 'question_answers': questionAnswers,
      if (userSpecis != null) 'user_specis': userSpecis,
      if (userLocation != null) 'user_location': userLocation,
      if (posts != null) 'posts': posts,
      if (verifyAudioUrl != null) 'verify_audio_url': verifyAudioUrl,
      if (onlineStatus != null) 'online_status': onlineStatus,
      if (isVerified != null) 'is_verified': isVerified,
      if (rashi != null) 'rashi': rashi,
      if (lastCallMatch != null) 'last_call_match': lastCallMatch,
      if (myRoom != null) 'my_room': myRoom!.toJsonString(),
      if (sellerProfile != null)
        'seller_profile': jsonEncode([sellerProfile!.toJson()]),
      if (allAppliedEffect != null && allAppliedEffect!.isNotEmpty)
        'all_applied_effect': jsonEncode(
          allAppliedEffect!.map((e) => e.toJson()).toList(),
        ),
      if (vipLevelId != null) 'vip_level_id': vipLevelId,
      if (level != null) 'level': level,
      if (isAllowCoinSeller != null) 'is_allow_coin_seller': isAllowCoinSeller,
      if (familyId != null) 'family_id': familyId,
      if (isRoomJoin != null) 'is_room_join': isRoomJoin,
      if (superbeans != null) 'superbeans': superbeans,
      // Persist agency linkage for routing after profile returns agency_id only.
      'my_agency': myAgency != null
          ? jsonEncode(myAgency!.toJson())
          : (agencyId != null && agencyId! > 0
                ? jsonEncode(Agency.minimalStub(agencyId!).toJson())
                : null),
    };
  }

  UserData copyWith({
    int? id,
    String? userid,
    String? username,
    String? email,
    String? name,
    String? phone,
    String? gender,
    String? dob,
    String? age,
    String? avatarUrl,
    String? interestedIn,
    String? contentLanguage,
    String? education,
    String? spokenLanguage,
    String? fcmToken,
    int? status,
    String? emailVerifiedAt,
    String? createdAt,
    String? updatedAt,
    int? followers,
    int? following,
    int? visitors,
    String? userSetting,
    String? questionAnswers,
    String? userSpecis,
    String? userLocation,
    String? posts,
    String? verifyAudioUrl,
    int? onlineStatus,
    int? isVerified,
    String? rashi,
    String? lastCallMatch,
    MyRoom? myRoom,
    SellerProfile? sellerProfile,
    List<AppliedEffect>? allAppliedEffect,
    int? vipLevelId,
    int? level,
    int? isAllowCoinSeller,
    int? familyId,
    int? isRoomJoin,
    int? agencyId,
    Agency? myAgency,
    int? superbeans,
    bool clearAgencyId = false,
    bool clearMyAgency = false,
  }) {
    return UserData(
      id: id ?? this.id,
      userid: userid ?? this.userid,
      username: username ?? this.username,
      email: email ?? this.email,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      gender: gender ?? this.gender,
      dob: dob ?? this.dob,
      age: age ?? this.age,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      interestedIn: interestedIn ?? this.interestedIn,
      contentLanguage: contentLanguage ?? this.contentLanguage,
      education: education ?? this.education,
      spokenLanguage: spokenLanguage ?? this.spokenLanguage,
      fcmToken: fcmToken ?? this.fcmToken,
      status: status ?? this.status,
      emailVerifiedAt: emailVerifiedAt ?? this.emailVerifiedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      followers: followers ?? this.followers,
      following: following ?? this.following,
      visitors: visitors ?? this.visitors,
      userSetting: userSetting ?? this.userSetting,
      questionAnswers: questionAnswers ?? this.questionAnswers,
      userSpecis: userSpecis ?? this.userSpecis,
      userLocation: userLocation ?? this.userLocation,
      posts: posts ?? this.posts,
      verifyAudioUrl: verifyAudioUrl ?? this.verifyAudioUrl,
      onlineStatus: onlineStatus ?? this.onlineStatus,
      isVerified: isVerified ?? this.isVerified,
      rashi: rashi ?? this.rashi,
      lastCallMatch: lastCallMatch ?? this.lastCallMatch,
      myRoom: myRoom ?? this.myRoom,
      sellerProfile: sellerProfile ?? this.sellerProfile,
      allAppliedEffect: allAppliedEffect ?? this.allAppliedEffect,
      vipLevelId: vipLevelId ?? this.vipLevelId,
      level: level ?? this.level,
      isAllowCoinSeller: isAllowCoinSeller ?? this.isAllowCoinSeller,
      familyId: familyId ?? this.familyId,
      isRoomJoin: isRoomJoin ?? this.isRoomJoin,
      agencyId: clearAgencyId ? null : (agencyId ?? this.agencyId),
      myAgency: clearMyAgency ? null : (myAgency ?? this.myAgency),
      superbeans: superbeans ?? this.superbeans,
    );
  }
}

int? _parseOptionalInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

int? _parseAgencyId(dynamic value) {
  return _parseOptionalInt(value);
}

SellerProfile? _parseSellerProfile(dynamic value) {
  if (value == null) return null;

  // Direct map from API or DB
  if (value is Map<String, dynamic>) {
    try {
      return SellerProfile.fromJson(value);
    } catch (_) {
      return null;
    }
  }

  // Array from API or decoded JSON
  List<dynamic>? list;
  if (value is List && value.isNotEmpty) {
    list = value;
  } else if (value is String) {
    try {
      final decoded = jsonDecode(value);
      if (decoded is List && decoded.isNotEmpty) list = decoded;
      if (decoded is Map<String, dynamic>) {
        return SellerProfile.fromJson(decoded);
      }
    } catch (_) {}
  }

  if (list != null && list.isNotEmpty) {
    final first = list.first;
    if (first is Map<String, dynamic>) {
      try {
        return SellerProfile.fromJson(first);
      } catch (_) {
        return null;
      }
    }
  }
  return null;
}

List<AppliedEffect>? _parseAllAppliedEffect(dynamic value) {
  if (value == null) return null;
  List<dynamic>? list;
  if (value is List) {
    list = value;
  } else if (value is String) {
    try {
      final decoded = jsonDecode(value);
      if (decoded is List) list = decoded;
    } catch (_) {
      return null;
    }
  }
  if (list == null || list.isEmpty) return null;
  final result = <AppliedEffect>[];
  for (final e in list) {
    if (e is Map<String, dynamic>) {
      try {
        result.add(AppliedEffect.fromJson(e));
      } catch (_) {}
    }
  }
  return result.isEmpty ? null : result;
}

String? _jsonStringOrNull(dynamic value) {
  if (value == null) return null;
  if (value is String) return value;
  try {
    return jsonEncode(value);
  } catch (_) {
    return null;
  }
}

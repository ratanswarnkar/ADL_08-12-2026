class VoiceMatchUser {
  final int id;
  final dynamic username;
  final dynamic email;
  final dynamic firstName;
  final dynamic lastName;
  final dynamic phone;
  final dynamic avatarUrl;
  final dynamic status;
  final dynamic emailVerifiedAt;
  final dynamic rememberToken;
  final dynamic fcmToken;
  final DateTime createdAt;
  final DateTime updatedAt;
  final dynamic deletedAt;
  final dynamic name;
  final dynamic gender;
  final DateTime dob;
  final dynamic age;
  final List<String>? interestedIn;
  final dynamic contentLanguage;
  final int onlineStatus;
  final int isVerified;
  final dynamic verifyAudioUrl;
  final String? rashi;
  final String? lastCallMatch;
  final int? genderPriority;
  final int? rashiPriority;
  final int? ageDiff;

  const VoiceMatchUser({
    required this.id,
    required this.username,
    this.email,
    this.firstName,
    this.lastName,
    this.phone,
    required this.avatarUrl,
    required this.status,
    this.emailVerifiedAt,
    this.rememberToken,
    this.fcmToken,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.name,
    required this.gender,
    required this.dob,
    required this.age,
    this.interestedIn,
    required this.contentLanguage,
    required this.onlineStatus,
    required this.isVerified,
    this.verifyAudioUrl,
    this.rashi,
    this.lastCallMatch,
    this.genderPriority,
    this.rashiPriority,
    this.ageDiff,
  });

  factory VoiceMatchUser.fromJson(Map<String, dynamic> json) {
    return VoiceMatchUser(
      id: json['id'] as int,
      username: json['username'] as String,
      email: json['email'] as String?,
      firstName: json['first_name'] as String?,
      lastName: json['last_name'] as String?,
      phone: json['phone'] as String?,
      avatarUrl: json['avatar_url'] as String,
      status: json['status'] as int,
      emailVerifiedAt: json['email_verified_at'] as String?,
      rememberToken: json['remember_token'] as String?,
      fcmToken: json['fcm_token'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      deletedAt: json['deleted_at'] == null ? null : true,
      name: json['name'] as String,
      gender: json['gender'] as String,
      dob: DateTime.parse(json['dob'] as String),
      age: json['age'] as String,
      interestedIn: json['interested_in'] != null
          ? _parseInterestedIn(json['interested_in'])
          : null,
      contentLanguage: json['content_language'] as String,
      onlineStatus: json['online_status'] as int,
      isVerified: json['is_verified'] as int,
      verifyAudioUrl: json['verify_audio_url'] as String?,
      rashi: json['rashi'] as String?,
      lastCallMatch: json['last_call_match'] as String?,
      genderPriority: json['gender_priority'] as int?,
      rashiPriority: json['rashi_priority'] as int?,
      ageDiff: json['age_diff'] as int?,
    );
  }

  static List<String>? _parseInterestedIn(dynamic interestedIn) {
    if (interestedIn is String) {
      // Handle string format like "[1,2,3]" or "[]" or "[\"sports\",\"music\"]"
      final cleaned = interestedIn.replaceAll('[', '').replaceAll(']', '').replaceAll('"', '');
      if (cleaned.isEmpty) return [];
      return cleaned.split(',').map((e) => e.trim()).toList();
    } else if (interestedIn is List) {
      return interestedIn.map((e) => e.toString()).toList();
    }
    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'first_name': firstName,
      'last_name': lastName,
      'phone': phone,
      'avatar_url': avatarUrl,
      'status': status,
      'email_verified_at': emailVerifiedAt,
      'remember_token': rememberToken,
      'fcm_token': fcmToken,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'deleted_at': deletedAt,
      'name': name,
      'gender': gender,
      'dob': dob.toIso8601String(),
      'age': age,
      'interested_in': interestedIn,
      'content_language': contentLanguage,
      'online_status': onlineStatus,
      'is_verified': isVerified,
      'verify_audio_url': verifyAudioUrl,
      'rashi': rashi,
      'last_call_match': lastCallMatch,
      'gender_priority': genderPriority,
      'rashi_priority': rashiPriority,
      'age_diff': ageDiff,
    };
  }


  // Helper methods for UI
  bool get isOnline => onlineStatus == 1;
  bool get isVerifiedUser => isVerified == 1;

  // Get display name (prefer name over username)
  String get displayName => name.isNotEmpty ? name : username;

  // Get age as int for calculations
  int get ageAsInt {
    try {
      return int.parse(age);
    } catch (e) {
      return 0;
    }
  }
}

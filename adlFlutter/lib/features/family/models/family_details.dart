/// Single member inside FamilyDetails (from profile API).
class FamilyDetailsMember {
  final int userId;
  final String name;
  final String? avatar;
  final String? role;
  final int contribution;

  FamilyDetailsMember({
    required this.userId,
    required this.name,
    this.avatar,
    this.role,
    this.contribution = 0,
  });

  factory FamilyDetailsMember.fromJson(Map<String, dynamic> json) {
    final id = FamilyDetails._parseMemberId(json['user_id'] ?? json['id'], 0);
    return FamilyDetailsMember(
      userId: id,
      name: json['name'] as String? ?? json['username'] as String? ?? '',
      avatar: json['avatar'] as String? ?? json['avatar_url'] as String?,
      role: json['role'] as String?,
      contribution: FamilyDetails._parseInt(json['contribution'], 0),
    );
  }
}

/// Family details from profile API (root level FamilyDetails).
/// API response only - NOT persisted to local DB (same as vipLevel, privillages, purchasedGifts).
/// Used for display on visited user profile.
class FamilyDetails {
  final int familyId;
  final String familyName;
  final int level;
  final int expPoints;
  /// Current level id of the family (from API: level_id)
  final int? levelId;
  /// Required exp for next level (from API: required_exp)
  final int? requiredExp;
  /// Max members allowed for current level (from API: level_max_members)
  final int? levelMaxMembers;
  final int? membersCount;
  final int? maxMembers;
  final int? headId;
  final int? ownerId;
  final String? ownerName;
  final String? ownerAvatar;
  /// Family announcement text (from API: family_announcement)
  final String? familyAnnouncement;
  /// Family tag (API: family_tag or description)
  final String? familyTag;
  final List<FamilyDetailsMember> members;

  FamilyDetails({
    required this.familyId,
    required this.familyName,
    required this.level,
    required this.expPoints,
    this.levelId,
    this.requiredExp,
    this.levelMaxMembers,
    this.membersCount,
    this.maxMembers,
    this.headId,
    this.ownerId,
    this.ownerName,
    this.ownerAvatar,
    this.familyAnnouncement,
    this.familyTag,
    List<FamilyDetailsMember>? members,
  }) : members = members ?? const [];

  factory FamilyDetails.fromJson(Map<String, dynamic> json) {
    final membersRaw = json['members'] ?? json['Members'] ?? json['members_list'];
    final membersList = <FamilyDetailsMember>[];
    if (membersRaw is List) {
      for (final e in membersRaw) {
        if (e is Map<String, dynamic>) {
          try {
            membersList.add(FamilyDetailsMember.fromJson(e));
          } catch (_) {}
        } else if (e is Map) {
          try {
            membersList.add(FamilyDetailsMember.fromJson(Map<String, dynamic>.from(e)));
          } catch (_) {}
        }
      }
    }
    return FamilyDetails(
      familyId: _parseInt(json['family_id'], 0),
      familyName: json['family_name'] as String? ?? '',
      level: _parseInt(json['level'], 0),
      expPoints: _parseInt(json['exp_points'], 0),
      levelId: _parseIntOrNull(json['level_id']),
      requiredExp: _parseIntOrNull(json['required_exp']),
      levelMaxMembers: _parseIntOrNull(json['level_max_members']),
      membersCount: _parseIntOrNull(json['members_count']),
      maxMembers: _parseIntOrNull(json['max_members']),
      headId: json['head_id'] as int?,
      ownerId: json['owner_id'] as int?,
      ownerName: json['owner_name'] as String?,
      ownerAvatar: json['owner_avatar'] as String?,
      familyAnnouncement: json['family_announcement'] as String?,
      familyTag: json['family_tag'] as String? ?? json['description'] as String?,
      members: membersList,
    );
  }

  static int _parseMemberId(dynamic value, int defaultValue) {
    if (value == null) return defaultValue;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? defaultValue;
    return defaultValue;
  }

  static int _parseInt(dynamic value, int defaultValue) {
    if (value == null) return defaultValue;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? defaultValue;
    return defaultValue;
  }

  static int? _parseIntOrNull(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) {
      final parsed = int.tryParse(value);
      return parsed;
    }
    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      'family_id': familyId,
      'family_name': familyName,
      'level': level,
      'exp_points': expPoints,
      'level_id': levelId,
      'required_exp': requiredExp,
      'level_max_members': levelMaxMembers,
      'members_count': membersCount,
      'max_members': maxMembers,
      'head_id': headId,
      'owner_id': ownerId,
      'owner_name': ownerName,
      'owner_avatar': ownerAvatar,
      'family_announcement': familyAnnouncement,
      'family_tag': familyTag,
    };
  }

  /// Converts to Family model for FamilyDetailScreen navigation
  Map<String, dynamic> toFamilyJson() {
    return {
      'id': familyId,
      'name': familyName,
      'logo': ownerAvatar,
      'level': level,
      'exp_points': expPoints,
      'members_count': membersCount ?? 0,
      'max_members': maxMembers ?? 50,
      'owner_name': ownerName ?? '',
      'family_tag': familyTag,
    };
  }
}

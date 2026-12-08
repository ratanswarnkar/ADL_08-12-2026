/// Response model for GET /api/family-members/{familyId}
/// API: { "status": true, "data": { "accepted_members": [], "pending_members": [], "managers": [] } }
class FamilyMembersResponse {
  final bool status;
  final FamilyMembersData data;

  FamilyMembersResponse({
    required this.status,
    required this.data,
  });

  factory FamilyMembersResponse.fromJson(Map<String, dynamic> json) {
    final dataRaw = json['data'];
    return FamilyMembersResponse(
      status: json['status'] as bool? ?? false,
      data: dataRaw is Map<String, dynamic>
          ? FamilyMembersData.fromJson(dataRaw)
          : FamilyMembersData(
              acceptedMembers: const [],
              pendingMembers: const [],
              managers: const [],
            ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'data': data.toJson(),
    };
  }
}

class FamilyMembersData {
  final List<FamilyMemberInfo> acceptedMembers;
  final List<FamilyMemberInfo> pendingMembers;
  final List<FamilyManagerInfo> managers;

  FamilyMembersData({
    required this.acceptedMembers,
    required this.pendingMembers,
    required this.managers,
  });

  factory FamilyMembersData.fromJson(Map<String, dynamic> json) {
    return FamilyMembersData(
      acceptedMembers: _parseMemberList(json['accepted_members']),
      pendingMembers: _parseMemberList(json['pending_members']),
      managers: _parseManagerList(json['managers']),
    );
  }

  static List<FamilyMemberInfo> _parseMemberList(dynamic raw) {
    if (raw is! List) return const [];
    final result = <FamilyMemberInfo>[];
    for (final e in raw) {
      if (e is Map) {
        try {
          result.add(
            FamilyMemberInfo.fromJson(Map<String, dynamic>.from(e)),
          );
        } catch (_) {}
      }
    }
    return result;
  }

  static List<FamilyManagerInfo> _parseManagerList(dynamic raw) {
    if (raw is! List) return const [];
    final result = <FamilyManagerInfo>[];
    for (final e in raw) {
      if (e is Map) {
        try {
          result.add(
            FamilyManagerInfo.fromJson(Map<String, dynamic>.from(e)),
          );
        } catch (_) {}
      }
    }
    return result;
  }

  Map<String, dynamic> toJson() {
    return {
      'accepted_members': acceptedMembers.map((e) => e.toJson()).toList(),
      'pending_members': pendingMembers.map((e) => e.toJson()).toList(),
      'managers': managers.map((e) => e.toJson()).toList(),
    };
  }
}

/// Member in accepted_members or pending_members
/// role: "owner" | "manager" | "member" | "admin"
/// status: "approved" | "pending"
class FamilyMemberInfo {
  final int userId;
  final String role;
  final String status;
  final String name;
  final String? avatarUrl;

  FamilyMemberInfo({
    required this.userId,
    required this.role,
    required this.status,
    required this.name,
    this.avatarUrl,
  });

  factory FamilyMemberInfo.fromJson(Map<String, dynamic> json) {
    return FamilyMemberInfo(
      userId: _parseInt(json['user_id'], 0),
      role: (json['role'] as String?) ?? '',
      status: (json['status'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      avatarUrl: json['avatar_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'role': role,
      'status': status,
      'name': name,
      'avatar_url': avatarUrl,
    };
  }
}

/// Manager in managers array
/// role: "owner" | "manager"
class FamilyManagerInfo {
  final int userId;
  final String role;
  final String name;
  final String? avatarUrl;

  FamilyManagerInfo({
    required this.userId,
    required this.role,
    required this.name,
    this.avatarUrl,
  });

  factory FamilyManagerInfo.fromJson(Map<String, dynamic> json) {
    return FamilyManagerInfo(
      userId: _parseInt(json['user_id'], 0),
      role: (json['role'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      avatarUrl: json['avatar_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'role': role,
      'name': name,
      'avatar_url': avatarUrl,
    };
  }
}

int _parseInt(dynamic value, int defaultValue) {
  if (value == null) return defaultValue;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) return int.tryParse(value) ?? defaultValue;
  return defaultValue;
}

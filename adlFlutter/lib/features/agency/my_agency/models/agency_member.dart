class AgencyMember {
  final int id;
  final int agencyId;
  final int userId;
  final String role;
  final String status;
  final String? joinedAt;
  final String? leftAt;
  final String? createdAt;
  final String? username;
  final String? firstName;
  final String? lastName;
  final String? avatarUrl;

  const AgencyMember({
    required this.id,
    required this.agencyId,
    required this.userId,
    required this.role,
    required this.status,
    this.joinedAt,
    this.leftAt,
    this.createdAt,
    this.username,
    this.firstName,
    this.lastName,
    this.avatarUrl,
  });

  String get displayName {
    final fullName = [
      firstName,
      lastName,
    ].where((e) => (e ?? '').trim().isNotEmpty).join(' ').trim();
    if (fullName.isNotEmpty) return fullName;
    if ((username ?? '').trim().isNotEmpty) return username!.trim();
    return 'User $userId';
  }

  String get roleNormalized => role.toLowerCase().trim();
  String get statusNormalized => status.toLowerCase().trim();

  bool get isOwner => roleNormalized == 'owner';
  bool get isHost =>
      roleNormalized == 'host' ||
      roleNormalized == 'agent' ||
      roleNormalized == 'member';
  bool get isAdmin => roleNormalized == 'admin';
  bool get isPending =>
      statusNormalized == 'pending' || statusNormalized == 'requested';
  bool get isApproved =>
      statusNormalized == 'approved' || statusNormalized == 'active';
  bool get isLeft =>
      statusNormalized == 'left' ||
      statusNormalized == 'removed' ||
      ((leftAt ?? '').trim().isNotEmpty && !isApproved && !isPending);

  factory AgencyMember.fromJson(Map<String, dynamic> json) {
    return AgencyMember(
      id: _asInt(json['id']),
      agencyId: _asInt(json['agency_id']),
      userId: _asInt(json['user_id']),
      role: (json['role'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      joinedAt: json['joined_at']?.toString(),
      leftAt: json['left_at']?.toString(),
      createdAt: json['created_at']?.toString(),
      username: json['username']?.toString(),
      firstName: json['first_name']?.toString(),
      lastName: json['last_name']?.toString(),
      avatarUrl: json['avatar_url']?.toString(),
    );
  }
}

int _asInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

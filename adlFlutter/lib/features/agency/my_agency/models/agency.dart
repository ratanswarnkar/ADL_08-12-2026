class Agency {
  final int id;
  final int ownerUserId;
  final String agencyName;
  final String agencyContactWhatsapp;
  final int inviterId;
  final String payMode;
  final dynamic status;
  final int isDeleted;
  final String createdAt;
  final String updatedAt;

  // Owner information
  final int? userId;
  final String? username;
  final String? email;
  final String? firstName;
  final String? lastName;
  final String? phone;
  final String? avatarUrl;
  final String? gender;
  final String? dob;
  final String? age;
  final int onlineStatus;
  final int isVerified;
  final String? roomCode;
  final String? userCreatedAt;
  final String? userUpdatedAt;
  final String? agencyCode;
  final int? approvedMembers;
  final int? pendingMembers;

  Agency({
    required this.id,
    required this.ownerUserId,
    required this.agencyName,
    required this.agencyContactWhatsapp,
    required this.inviterId,
    required this.payMode,
    required this.status,
    required this.isDeleted,
    required this.createdAt,
    required this.updatedAt,
    required this.userId,
    this.username,
    this.email,
    this.firstName,
    this.lastName,
    this.phone,
    this.avatarUrl,
    this.gender,
    this.dob,
    this.age,
    required this.onlineStatus,
    required this.isVerified,
    this.roomCode,
    this.userCreatedAt,
    this.userUpdatedAt,
    this.agencyCode,
    this.approvedMembers,
    this.pendingMembers,
  });

  String get statusNormalized => status?.toString().toLowerCase().trim() ?? '';

  bool get isPending => statusNormalized == 'pending';

  /// Backend uses both `approved` and `active` for a live agency.
  bool get isApproved =>
      statusNormalized == 'approved' || statusNormalized == 'active';

  bool get isActive => statusNormalized == 'active';

  bool get isRejected =>
      statusNormalized == 'rejected' || statusNormalized == 'declined';

  /// Persisted when profile has [agency_id] but GET /agency/:id has not succeeded yet.
  factory Agency.minimalStub(int id, {String status = 'pending'}) {
    return Agency(
      id: id,
      ownerUserId: 0,
      agencyName: '',
      agencyContactWhatsapp: '',
      inviterId: 0,
      payMode: 'bank',
      status: status,
      isDeleted: 0,
      createdAt: '',
      updatedAt: '',
      userId: null,
      onlineStatus: 0,
      isVerified: 0,
    );
  }

  factory Agency.fromJson(Map<String, dynamic> json) {
    return Agency(
      id: _asInt(json['agency_id'] ?? json['id']),
      // Prefer explicit owner fields only — never fall back to `user_id`
      // (membership/profile payloads often set user_id to the logged-in member).
      ownerUserId: _asInt(json['owner_user_id'] ?? json['owner_id']),
      agencyName: (json['agency_name'] ?? '').toString(),
      agencyContactWhatsapp:
          (json['agency_contact_whatsapp'] ?? json['phone'] ?? '').toString(),
      inviterId: _asInt(json['inviter_id']),
      payMode: (json['pay_mode'] ?? 'bank').toString(),
      status: json['agency_status'] ?? json['status'],
      isDeleted: _asInt(json['is_deleted']),
      createdAt: (json['agency_created_at'] ?? json['created_at'] ?? '')
          .toString(),
      updatedAt: (json['agency_updated_at'] ?? json['updated_at'] ?? '')
          .toString(),
      userId: _asIntOrNull(json['user_id'] ?? json['owner_id']),
      username: (json['username'] ?? json['owner_username'])?.toString(),
      email: json['email']?.toString(),
      firstName: (json['first_name'])?.toString(),
      lastName: (json['last_name'])?.toString(),
      phone: json['phone']?.toString(),
      avatarUrl: (json['avatar_url'] ?? json['owner_avatar'] ?? json['logo'])
          ?.toString(),
      gender: json['gender']?.toString(),
      dob: json['dob']?.toString(),
      age: json['age']?.toString(),
      onlineStatus: _asInt(json['online_status']),
      isVerified: _asInt(json['is_verified']),
      roomCode: json['room_code']?.toString(),
      userCreatedAt: json['user_created_at']?.toString(),
      userUpdatedAt: json['user_updated_at']?.toString(),
      agencyCode: json['agency_code']?.toString(),
      approvedMembers: _asIntOrNull(json['approved_members']),
      pendingMembers: _asIntOrNull(json['pending_members']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'agency_id': id,
      'owner_user_id': ownerUserId,
      'agency_name': agencyName,
      'agency_contact_whatsapp': agencyContactWhatsapp,
      'inviter_id': inviterId,
      'pay_mode': payMode,
      'agency_status': status,
      'is_deleted': isDeleted,
      'agency_created_at': createdAt,
      'agency_updated_at': updatedAt,
      'user_id': userId,
      'username': username,
      'email': email,
      'first_name': firstName,
      'last_name': lastName,
      'phone': phone,
      'avatar_url': avatarUrl,
      'gender': gender,
      'dob': dob,
      'age': age,
      'online_status': onlineStatus,
      'is_verified': isVerified,
      'room_code': roomCode,
      'user_created_at': userCreatedAt,
      'user_updated_at': userUpdatedAt,
      'agency_code': agencyCode,
      'approved_members': approvedMembers,
      'pending_members': pendingMembers,
    };
  }

  Agency copyWith({
    int? id,
    int? ownerUserId,
    String? agencyName,
    String? agencyContactWhatsapp,
    int? inviterId,
    String? payMode,
    String? status,
    int? isDeleted,
    String? createdAt,
    String? updatedAt,
    int? userId,
    String? username,
    String? email,
    String? firstName,
    String? lastName,
    String? phone,
    String? avatarUrl,
    String? gender,
    String? dob,
    String? age,
    int? onlineStatus,
    int? isVerified,
    String? roomCode,
    String? userCreatedAt,
    String? userUpdatedAt,
    String? agencyCode,
    int? approvedMembers,
    int? pendingMembers,
  }) {
    return Agency(
      id: id ?? this.id,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      agencyName: agencyName ?? this.agencyName,
      agencyContactWhatsapp:
          agencyContactWhatsapp ?? this.agencyContactWhatsapp,
      inviterId: inviterId ?? this.inviterId,
      payMode: payMode ?? this.payMode,
      status: status ?? this.status,
      isDeleted: isDeleted ?? this.isDeleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      userId: userId ?? this.userId,
      username: username ?? this.username,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      gender: gender ?? this.gender,
      dob: dob ?? this.dob,
      age: age ?? this.age,
      onlineStatus: onlineStatus ?? this.onlineStatus,
      isVerified: isVerified ?? this.isVerified,
      roomCode: roomCode ?? this.roomCode,
      userCreatedAt: userCreatedAt ?? this.userCreatedAt,
      userUpdatedAt: userUpdatedAt ?? this.userUpdatedAt,
      agencyCode: agencyCode ?? this.agencyCode,
      approvedMembers: approvedMembers ?? this.approvedMembers,
      pendingMembers: pendingMembers ?? this.pendingMembers,
    );
  }

  @override
  String toString() {
    return 'Agency(id: $id, agencyName: $agencyName, status: $status, owner: $username)';
  }
}

int _asInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

int? _asIntOrNull(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

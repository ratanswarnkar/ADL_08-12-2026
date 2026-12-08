/// Response model for GET /api/family-history/{familyId}
class FamilyHistoryResponse {
  final bool status;
  final List<FamilyHistoryItem> data;

  FamilyHistoryResponse({
    required this.status,
    required this.data,
  });

  factory FamilyHistoryResponse.fromJson(Map<String, dynamic> json) {
    final dataRaw = json['data'];
    return FamilyHistoryResponse(
      status: json['status'] as bool? ?? false,
      data: _parseList(dataRaw),
    );
  }

  static List<FamilyHistoryItem> _parseList(dynamic raw) {
    if (raw is! List) return const [];
    final result = <FamilyHistoryItem>[];
    for (final e in raw) {
      if (e is Map) {
        try {
          result.add(FamilyHistoryItem.fromJson(Map<String, dynamic>.from(e)));
        } catch (_) {}
      }
    }
    return result;
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'data': data.map((e) => e.toJson()).toList(),
    };
  }
}

class FamilyHistoryItem {
  final FamilyHistoryUser actor;
  final FamilyHistoryUser target;
  final String action;
  final Map<String, dynamic> meta;
  final String message;
  final String? createdAt;

  FamilyHistoryItem({
    required this.actor,
    required this.target,
    required this.action,
    required this.meta,
    required this.message,
    this.createdAt,
  });

  factory FamilyHistoryItem.fromJson(Map<String, dynamic> json) {
    return FamilyHistoryItem(
      actor: FamilyHistoryUser.fromJson(
        _toMap(json['actor']),
      ),
      target: FamilyHistoryUser.fromJson(
        _toMap(json['target']),
      ),
      action: (json['action'] as String?) ?? '',
      meta: json['meta'] is Map
          ? Map<String, dynamic>.from(json['meta'] as Map)
          : {},
      message: (json['message'] as String?) ?? '',
      createdAt: json['created_at'] as String?,
    );
  }

  static Map<String, dynamic> _toMap(dynamic v) {
    if (v is Map) return Map<String, dynamic>.from(v);
    return {};
  }

  DateTime? get createdAtDate {
    if (createdAt == null || createdAt!.isEmpty) return null;
    return DateTime.tryParse(createdAt!);
  }

  Map<String, dynamic> toJson() {
    return {
      'actor': actor.toJson(),
      'target': target.toJson(),
      'action': action,
      'meta': meta,
      'message': message,
      'created_at': createdAt,
    };
  }
}

class FamilyHistoryUser {
  final int id;
  final String name;
  final String? profileImage;

  FamilyHistoryUser({
    required this.id,
    required this.name,
    this.profileImage,
  });

  factory FamilyHistoryUser.fromJson(Map<String, dynamic> json) {
    return FamilyHistoryUser(
      id: _parseInt(json['id'], 0),
      name: (json['name'] as String?) ?? '',
      profileImage: json['profile_image'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'profile_image': profileImage,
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

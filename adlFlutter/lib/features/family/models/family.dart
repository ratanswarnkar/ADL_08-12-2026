/// Model for a single family in the family-list API
class Family {
  final int id;
  final String name;
  final String? logo;
  final int level;
  final int expPoints;
  final int membersCount;
  final int maxMembers;
  final String ownerName;

  Family({
    required this.id,
    required this.name,
    this.logo,
    required this.level,
    required this.expPoints,
    required this.membersCount,
    required this.maxMembers,
    required this.ownerName,
  });

  factory Family.fromJson(Map<String, dynamic> json) {
    return Family(
      id: _parseInt(json['id'] ?? json['family_id'], 0),
      name: json['name'] as String? ?? '',
      logo: json['logo'] as String?,
      level: _parseInt(json['level'], 0),
      expPoints: _parseInt(json['exp_points'], 0),
      membersCount: _parseInt(json['members_count'], 0),
      maxMembers: _parseInt(json['max_members'], 0),
      ownerName: json['owner_name'] as String? ?? '',
    );
  }

  static int _parseInt(dynamic value, int defaultValue) {
    if (value == null) return defaultValue;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? defaultValue;
    return defaultValue;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'logo': logo,
      'level': level,
      'exp_points': expPoints,
      'members_count': membersCount,
      'max_members': maxMembers,
      'owner_name': ownerName,
    };
  }
}

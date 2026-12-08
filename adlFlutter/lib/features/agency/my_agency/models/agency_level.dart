class AgencyLevelInfo {
  final AgencyCurrentLevel currentLevel;
  final List<AgencyLevelTarget> targetList;
  final List<AgencyMedal> medalList;
  final List<AgencyLevelRule> rules;

  const AgencyLevelInfo({
    required this.currentLevel,
    required this.targetList,
    required this.medalList,
    required this.rules,
  });

  factory AgencyLevelInfo.fromJson(Map<String, dynamic> json) {
    return AgencyLevelInfo(
      currentLevel: AgencyCurrentLevel.fromJson(
        (json['current_level'] as Map<String, dynamic>?) ?? const {},
      ),
      targetList: ((json['target_list'] as List?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(AgencyLevelTarget.fromJson)
          .toList(),
      medalList: ((json['medal_list'] as List?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(AgencyMedal.fromJson)
          .toList(),
      rules: ((json['rules'] as List?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(AgencyLevelRule.fromJson)
          .toList(),
    );
  }
}

class AgencyCurrentLevel {
  final int agencyId;
  final String agencyName;
  final AgencyLevelOwner owner;
  final num level;
  final String? targetName;
  final String? targetCode;
  final num currentPoints;
  final num remainingPoints;
  final String? badge;
  final AgencyMedal? medal;

  const AgencyCurrentLevel({
    required this.agencyId,
    required this.agencyName,
    required this.owner,
    required this.level,
    this.targetName,
    this.targetCode,
    required this.currentPoints,
    required this.remainingPoints,
    this.badge,
    this.medal,
  });

  factory AgencyCurrentLevel.fromJson(Map<String, dynamic> json) {
    return AgencyCurrentLevel(
      agencyId: _asInt(json['agency_id']),
      agencyName: (json['agency_name'] ?? '').toString(),
      owner: AgencyLevelOwner.fromJson(
        (json['owner'] as Map<String, dynamic>?) ?? const {},
      ),
      level: _asNum(json['level']),
      targetName: json['target_name']?.toString(),
      targetCode: json['target_code']?.toString(),
      currentPoints: _asNum(json['current_points']),
      remainingPoints: _asNum(json['remaining_points']),
      badge: json['badge']?.toString(),
      medal: json['medal'] is Map<String, dynamic>
          ? AgencyMedal.fromJson(json['medal'] as Map<String, dynamic>)
          : null,
    );
  }
}

class AgencyLevelOwner {
  final int id;
  final String name;
  final String image;

  const AgencyLevelOwner({
    required this.id,
    required this.name,
    required this.image,
  });

  factory AgencyLevelOwner.fromJson(Map<String, dynamic> json) {
    return AgencyLevelOwner(
      id: _asInt(json['id']),
      name: (json['name'] ?? '').toString().trim(),
      image: (json['image'] ?? json['avatar_url'] ?? '').toString(),
    );
  }
}

class AgencyLevelTarget {
  final int id;
  final String level;
  final String targetName;
  final String targetCode;
  final String revenueTarget;
  final int activeHostTarget;
  final int newHostTarget;
  final int streamHourTarget;
  final int giftTarget;
  final int roomTarget;
  final int pkTarget;
  final String commissionPercentage;
  final String bonus;
  final String? badge;
  final String? description;
  final num currentPoints;
  final num? remainingPoints;
  final num progress;
  final bool isCompleted;
  final bool isCurrent;
  final bool isLocked;

  const AgencyLevelTarget({
    required this.id,
    required this.level,
    required this.targetName,
    required this.targetCode,
    required this.revenueTarget,
    required this.activeHostTarget,
    required this.newHostTarget,
    required this.streamHourTarget,
    required this.giftTarget,
    required this.roomTarget,
    required this.pkTarget,
    required this.commissionPercentage,
    required this.bonus,
    this.badge,
    this.description,
    required this.currentPoints,
    this.remainingPoints,
    required this.progress,
    required this.isCompleted,
    required this.isCurrent,
    required this.isLocked,
  });

  factory AgencyLevelTarget.fromJson(Map<String, dynamic> json) {
    return AgencyLevelTarget(
      id: _asInt(json['id']),
      level: (json['level'] ?? '').toString(),
      targetName: (json['target_name'] ?? '').toString(),
      targetCode: (json['target_code'] ?? '').toString(),
      revenueTarget: _asMoney(json['revenue_target']),
      activeHostTarget: _asInt(json['active_host_target']),
      newHostTarget: _asInt(json['new_host_target']),
      streamHourTarget: _asInt(json['stream_hour_target']),
      giftTarget: _asInt(json['gift_target']),
      roomTarget: _asInt(json['room_target']),
      pkTarget: _asInt(json['pk_target']),
      commissionPercentage: _asMoney(json['commission_percentage']),
      bonus: _asMoney(json['bonus']),
      badge: json['badge']?.toString(),
      description: json['description']?.toString(),
      currentPoints: _asNum(json['current_points']),
      remainingPoints: json['remaining_points'] == null
          ? null
          : _asNum(json['remaining_points']),
      progress: _asNum(json['progress']),
      isCompleted: json['is_completed'] == true,
      isCurrent: json['is_current'] == true,
      isLocked: json['is_locked'] == true,
    );
  }

  String get displayLevelLabel {
    final name = targetName.isNotEmpty ? targetName : level;
    final clean = name.replaceAll(RegExp(r'\s*Target$', caseSensitive: false), '');
    return clean.isNotEmpty ? clean : level;
  }

  String get revenueDisplay {
    final parsed = double.tryParse(revenueTarget);
    if (parsed == null) return revenueTarget;
    final asInt = parsed.round();
    final raw = asInt.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < raw.length; i++) {
      if (i > 0 && (raw.length - i) % 3 == 0) buffer.write(',');
      buffer.write(raw[i]);
    }
    return buffer.toString();
  }
}

class AgencyMedal {
  final int id;
  final int level;
  final String name;
  final String icon;

  const AgencyMedal({
    required this.id,
    required this.level,
    required this.name,
    required this.icon,
  });

  factory AgencyMedal.fromJson(Map<String, dynamic> json) {
    return AgencyMedal(
      id: _asInt(json['id']),
      level: _asInt(json['level']),
      name: (json['name'] ?? '').toString(),
      icon: (json['icon'] ?? '').toString(),
    );
  }

  String get shortLabel {
    final match = RegExp(r'^(\w+)').firstMatch(name);
    return match?.group(1) ?? name;
  }
}

class AgencyLevelRule {
  final String title;
  final String description;

  const AgencyLevelRule({required this.title, required this.description});

  factory AgencyLevelRule.fromJson(Map<String, dynamic> json) {
    return AgencyLevelRule(
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
    );
  }
}

int _asInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) {
    return int.tryParse(value) ?? double.tryParse(value)?.toInt() ?? 0;
  }
  return 0;
}

num _asNum(dynamic value) {
  if (value == null) return 0;
  if (value is num) return value;
  if (value is String) return num.tryParse(value) ?? 0;
  return 0;
}

String _asMoney(dynamic value) {
  if (value == null) return '0.00';
  if (value is num) return value.toStringAsFixed(2);
  final raw = value.toString().trim();
  if (raw.isEmpty) return '0.00';
  final parsed = double.tryParse(raw);
  if (parsed == null) return raw;
  return parsed.toStringAsFixed(2);
}

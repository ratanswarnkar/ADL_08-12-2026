import 'dart:convert';

class UserLevelResponse {
  final bool status;
  final String message;
  final UserLevelData data;

  UserLevelResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory UserLevelResponse.fromJson(Map<String, dynamic> json) {
    final dataRaw = json['data'];
    return UserLevelResponse(
      status: json['status'] == true || json['success'] == true,
      message: json['message']?.toString() ?? '',
      data: UserLevelData.fromJson(
        dataRaw is Map<String, dynamic>
            ? dataRaw
            : (json['data'] as Map<String, dynamic>? ?? const {}),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
      'data': data.toJson(),
    };
  }
}

class UserLevelData {
  final UserInfo userInfo;
  final List<LevelItem> privilegedFunctions;
  final List<LevelItem> entranceShow;
  final List<LevelItem> privilegedGifts;
  final List<LevelItem> profileFrames;
  final List<LevelItem> cars;
  final List<LevelItem> monthlyRewards;
  final List<LevelListItem> levelList;

  UserLevelData({
    required this.userInfo,
    required this.privilegedFunctions,
    required this.entranceShow,
    required this.privilegedGifts,
    required this.profileFrames,
    required this.cars,
    required this.monthlyRewards,
    required this.levelList,
  });

  factory UserLevelData.fromJson(Map<String, dynamic> json) {
    return UserLevelData(
      userInfo: UserInfo.fromJson(json['user_info'] as Map<String, dynamic>),
      privilegedFunctions: (json['privileged_functions'] as List<dynamic>?)
          ?.map((item) => LevelItem.fromJson(item as Map<String, dynamic>))
          .toList() ?? [],
      entranceShow: (json['entrance_show'] as List<dynamic>?)
          ?.map((item) => LevelItem.fromJson(item as Map<String, dynamic>))
          .toList() ?? [],
      privilegedGifts: (json['privileged_gifts'] as List<dynamic>?)
          ?.map((item) => LevelItem.fromJson(item as Map<String, dynamic>))
          .toList() ?? [],
      profileFrames: (json['profile_frames'] as List<dynamic>?)
          ?.map((item) => LevelItem.fromJson(item as Map<String, dynamic>))
          .toList() ?? [],
      cars: (json['cars'] as List<dynamic>?)
          ?.map((item) => LevelItem.fromJson(item as Map<String, dynamic>))
          .toList() ?? [],
      monthlyRewards: (json['monthly_rewards'] as List<dynamic>?)
          ?.map((item) => LevelItem.fromJson(item as Map<String, dynamic>))
          .toList() ?? [],
      levelList: (json['level_list'] as List<dynamic>?)
          ?.map((item) => LevelListItem.fromJson(item as Map<String, dynamic>))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_info': userInfo.toJson(),
      'privileged_functions': privilegedFunctions.map((item) => item.toJson()).toList(),
      'entrance_show': entranceShow.map((item) => item.toJson()).toList(),
      'privileged_gifts': privilegedGifts.map((item) => item.toJson()).toList(),
      'profile_frames': profileFrames.map((item) => item.toJson()).toList(),
      'cars': cars.map((item) => item.toJson()).toList(),
      'monthly_rewards': monthlyRewards.map((item) => item.toJson()).toList(),
      'level_list': levelList.map((item) => item.toJson()).toList(),
    };
  }
}

class UserInfo {
  final int id;
  final int level;
  final int expPoints;
  final int nextLevelExp;
  final int remainingExp;

  UserInfo({
    required this.id,
    required this.level,
    required this.expPoints,
    required this.nextLevelExp,
    required this.remainingExp,
  });

  factory UserInfo.fromJson(Map<String, dynamic> json) {
    return UserInfo(
      id: _asInt(json['id']),
      level: _asInt(json['level'], fallback: 1),
      expPoints: _asInt(json['exp_points']),
      nextLevelExp: _asInt(json['next_level_exp'], fallback: 1000),
      remainingExp: _asInt(json['remaining_exp'], fallback: 1000),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'level': level,
      'exp_points': expPoints,
      'next_level_exp': nextLevelExp,
      'remaining_exp': remainingExp,
    };
  }
}

class LevelItem {
  final int id;
  final int level;
  final String type;
  final String title;
  final String? description;
  final int? valueBigint;
  final String? valueVarchar;
  final int? durationDays;
  final int? quantity;
  final Map<String, dynamic>? extraJson;
  final String icon;
  final String animation;
  final DateTime createdAt;

  LevelItem({
    required this.id,
    required this.level,
    required this.type,
    required this.title,
    this.description,
    this.valueBigint,
    this.valueVarchar,
    this.durationDays,
    this.quantity,
    this.extraJson,
    required this.icon,
    required this.animation,
    required this.createdAt,
  });

  factory LevelItem.fromJson(Map<String, dynamic> json) {
    return LevelItem(
      id: _asInt(json['id']),
      level: _asInt(json['level']),
      type: json['type']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString(),
      valueBigint: _asIntOrNull(json['value_bigint']),
      valueVarchar: json['value_varchar']?.toString(),
      durationDays: _asIntOrNull(json['duration_days']),
      quantity: _asIntOrNull(json['quantity']),
      extraJson: _parseExtraJson(json['extra_json']),
      icon: json['icon']?.toString() ?? '',
      animation: json['animation']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'level': level,
      'type': type,
      'title': title,
      if (description != null) 'description': description,
      if (valueBigint != null) 'value_bigint': valueBigint,
      if (valueVarchar != null) 'value_varchar': valueVarchar,
      if (durationDays != null) 'duration_days': durationDays,
      if (quantity != null) 'quantity': quantity,
      if (extraJson != null) 'extra_json': extraJson,
      'icon': icon,
      'animation': animation,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class LevelListItem {
  final int level;
  final String icon;
  final int expRequired;
  final bool isUnlocked;
  final bool isCurrent;

  LevelListItem({
    required this.level,
    required this.icon,
    required this.expRequired,
    required this.isUnlocked,
    required this.isCurrent,
  });

  factory LevelListItem.fromJson(Map<String, dynamic> json) {
    return LevelListItem(
      level: _asInt(json['level']),
      icon: json['icon']?.toString() ?? '',
      expRequired: _asInt(json['exp_required']),
      isUnlocked: json['is_unlocked'] == true,
      isCurrent: json['is_current'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'level': level,
      'icon': icon,
      'exp_required': expRequired,
      'is_unlocked': isUnlocked,
      'is_current': isCurrent,
    };
  }
}

int _asInt(dynamic value, {int fallback = 0}) {
  if (value == null) return fallback;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

int? _asIntOrNull(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

Map<String, dynamic>? _parseExtraJson(dynamic value) {
  if (value == null) return null;
  if (value is Map<String, dynamic>) return value;
  if (value is Map) {
    return Map<String, dynamic>.from(value);
  }
  if (value is String) {
    final trimmed = value.trim();
    if (trimmed.isEmpty || trimmed == 'null') return null;
    try {
      final decoded = jsonDecode(trimmed);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {
      return null;
    }
  }
  return null;
}
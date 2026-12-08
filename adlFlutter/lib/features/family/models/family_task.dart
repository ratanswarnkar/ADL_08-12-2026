int _parseInt(dynamic value, int defaultValue) {
  if (value == null) return defaultValue;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) return int.tryParse(value) ?? defaultValue;
  return defaultValue;
}

class FamilyTask {
  final int id;
  final String taskName;
  final String taskType;
  final int? progressRequired;
  final int? expReward;
  final int? coinReward;
  final String? coinToExpRule;
  final String? extraRule;
  final String? taskLimit;
  final String? createdAt;

  FamilyTask({
    required this.id,
    required this.taskName,
    required this.taskType,
    this.progressRequired,
    this.expReward,
    this.coinReward,
    this.coinToExpRule,
    this.extraRule,
    this.taskLimit,
    this.createdAt,
  });

  factory FamilyTask.fromJson(Map<String, dynamic> json) {
    return FamilyTask(
      id: _parseInt(json['id'], 0),
      taskName: json['task_name'] as String? ?? '',
      taskType: json['task_type'] as String? ?? '',
      progressRequired: json['progress_required'] != null
          ? _parseInt(json['progress_required'], 0)
          : null,
      expReward: json['exp_reward'] != null
          ? _parseInt(json['exp_reward'], 0)
          : null,
      coinReward: json['coin_reward'] != null
          ? _parseInt(json['coin_reward'], 0)
          : null,
      coinToExpRule: json['coin_to_exp_rule'] as String?,
      extraRule: json['extra_rule'] as String?,
      taskLimit: json['task_limit'] as String?,
      createdAt: json['created_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'task_name': taskName,
      'task_type': taskType,
      'progress_required': progressRequired,
      'exp_reward': expReward,
      'coin_reward': coinReward,
      'coin_to_exp_rule': coinToExpRule,
      'extra_rule': extraRule,
      'task_limit': taskLimit,
      'created_at': createdAt,
    };
  }
}


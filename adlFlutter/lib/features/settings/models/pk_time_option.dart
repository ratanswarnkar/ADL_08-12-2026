/// PK duration/time option from config (e.g. 5 mins, 10 mins, 30 mins)
class PkTimeOption {
  final int id;
  final int durationMinutes;
  final String label;
  final int isActive;
  final String createdAt;
  final String updatedAt;

  const PkTimeOption({
    required this.id,
    required this.durationMinutes,
    required this.label,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PkTimeOption.fromJson(Map<String, dynamic> json) {
    return PkTimeOption(
      id: json['id'] as int? ?? 0,
      durationMinutes: json['duration_minutes'] as int? ?? 5,
      label: json['label'] as String? ?? '',
      isActive: json['is_active'] as int? ?? 1,
      createdAt: json['created_at'] as String? ?? '',
      updatedAt: json['updated_at'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'duration_minutes': durationMinutes,
      'label': label,
      'is_active': isActive,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  bool get isActiveBool => isActive == 1;
}

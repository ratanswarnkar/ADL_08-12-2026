/// PK mode model from config (e.g. 1V1, 4V4)
class PkMode {
  final int id;
  final int status;
  final String code;
  final String label;
  final String description;
  final int isActive;
  final String createdAt;
  final String updatedAt;

  const PkMode({
    required this.id,
    required this.status,
    required this.code,
    required this.label,
    required this.description,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PkMode.fromJson(Map<String, dynamic> json) {
    return PkMode(
      id: json['id'] as int? ?? 0,
      status: json['status'] as int? ?? 1,
      code: json['code'] as String? ?? '',
      label: json['label'] as String? ?? '',
      description: json['description'] as String? ?? '',
      isActive: json['is_active'] as int? ?? 1,
      createdAt: json['created_at'] as String? ?? '',
      updatedAt: json['updated_at'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'status': status,
      'code': code,
      'label': label,
      'description': description,
      'is_active': isActive,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  bool get isActiveBool => isActive == 1;
}

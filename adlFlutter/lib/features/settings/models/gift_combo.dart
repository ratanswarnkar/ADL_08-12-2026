class GiftCombo {
  final int id;
  final String comboName;
  final int comboCount;
  final String? description;
  final bool isActive;
  final DateTime createdAt;

  GiftCombo({
    required this.id,
    required this.comboName,
    required this.comboCount,
    this.description,
    required this.isActive,
    required this.createdAt,
  });

  factory GiftCombo.fromJson(Map<String, dynamic> json) {
    // Handle is_active field that might be int (0/1) or bool
    bool isActive = true;
    final isActiveValue = json['is_active'];
    if (isActiveValue is bool) {
      isActive = isActiveValue;
    } else if (isActiveValue is int) {
      isActive = isActiveValue == 1;
    }

    return GiftCombo(
      id: json['id'] as int? ?? 0,
      comboName: json['combo_name'] as String? ?? '',
      comboCount: json['combo_count'] as int? ?? 1,
      description: json['description'] as String?,
      isActive: isActive,
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'combo_name': comboName,
      'combo_count': comboCount,
      'description': description,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'GiftCombo(id: $id, comboName: $comboName, comboCount: $comboCount, isActive: $isActive)';
  }
}
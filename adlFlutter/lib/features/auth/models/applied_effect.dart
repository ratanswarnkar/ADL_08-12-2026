/// Model for applied effect from profile API (allAppliedEffect array).
class AppliedEffect {
  final int id;
  final int userId;
  final int itemId;
  final String effectType;
  final String appliedAt;
  final int status;

  const AppliedEffect({
    required this.id,
    required this.userId,
    required this.itemId,
    required this.effectType,
    required this.appliedAt,
    required this.status,
  });

  factory AppliedEffect.fromJson(Map<String, dynamic> json) {
    return AppliedEffect(
      id: _parseInt(json['id']) ?? 0,
      userId: _parseInt(json['user_id'] ?? json['userId']) ?? 0,
      itemId: _parseInt(json['item_id'] ?? json['itemId']) ?? 0,
      effectType: (json['effect_type'] ?? json['effectType'])?.toString() ?? '',
      appliedAt: (json['applied_at'] ?? json['appliedAt'])?.toString() ?? '',
      // Missing status = active (same as worn Entry from profile)
      status: _parseInt(json['status']) ?? 1,
    );
  }

  static int? _parseInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString());
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'item_id': itemId,
      'effect_type': effectType,
      'applied_at': appliedAt,
      'status': status,
    };
  }
}

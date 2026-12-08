/// Payment type from config API (paymentType array).
class PaymentType {
  final int id;
  final String name;
  final String code;
  final String? description;
  final int status;
  final String? createdAt;
  final String? updatedAt;

  const PaymentType({
    required this.id,
    required this.name,
    required this.code,
    this.description,
    required this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory PaymentType.fromJson(Map<String, dynamic> json) {
    return PaymentType(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      code: json['code'] as String? ?? '',
      description: json['description'] as String?,
      status: json['status'] as int? ?? 1,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'description': description,
      'status': status,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}

class GoldPackage {
  final int id;
  final String packageName;
  final int golds;
  final int bonusGolds;
  final double price;
  final String currency;
  final int isPopular;
  final int status;

  GoldPackage({
    required this.id,
    required this.packageName,
    required this.golds,
    required this.bonusGolds,
    required this.price,
    required this.currency,
    required this.isPopular,
    required this.status,
  });

  factory GoldPackage.fromJson(Map<String, dynamic> json) {
    return GoldPackage(
      id: json['id'] as int,
      packageName: json['package_name'] as String? ?? '',
      golds: json['golds'] as int,
      bonusGolds: json['bonus_golds'] as int? ?? 0,
      price: double.parse(json['price'].toString()),
      currency: json['currency'] as String? ?? 'INR',
      isPopular: json['is_popular'] as int? ?? 0,
      status: json['status'] as int? ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'package_name': packageName,
      'golds': golds,
      'bonus_golds': bonusGolds,
      'price': price,
      'currency': currency,
      'is_popular': isPopular,
      'status': status,
    };
  }
}

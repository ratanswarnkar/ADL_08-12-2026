class DiamondPackage {
  final int id;
  final String packageName;
  final int diamonds;
  final int bonusDiamonds;
  final double price;
  final String currency;
  final int isPopular;
  final int status;

  DiamondPackage({
    required this.id,
    required this.packageName,
    required this.diamonds,
    required this.bonusDiamonds,
    required this.price,
    required this.currency,
    required this.isPopular,
    required this.status,
  });

  factory DiamondPackage.fromJson(Map<String, dynamic> json) {
    return DiamondPackage(
      id: json['id'] as int,
      packageName: json['package_name'] as String? ?? '',
      diamonds: json['diamonds'] as int,
      bonusDiamonds: json['bonus_diamonds'] as int? ?? 0,
      price: double.parse(json['price'] as String),
      currency: json['currency'] as String? ?? 'INR',
      isPopular: json['is_popular'] as int? ?? 0,
      status: json['status'] as int? ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'package_name': packageName,
      'diamonds': diamonds,
      'bonus_diamonds': bonusDiamonds,
      'price': price,
      'currency': currency,
      'is_popular': isPopular,
      'status': status,
    };
  }
}

class Wallet {
  final int id;
  final int userId;
  final int diamonds;
  final int gold;
  final String lastUpdated;

  Wallet({
    required this.id,
    required this.userId,
    required this.diamonds,
    required this.gold,
    required this.lastUpdated,
  });

  factory Wallet.fromJson(Map<String, dynamic> json) {
    return Wallet(
      id: json['id'] as int,
      userId: json['user_id'] as int,
      diamonds: json['diamonds'] as int,
      gold: json['gold'] as int,
      lastUpdated: json['last_updated'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'diamonds': diamonds,
      'gold': gold,
      'last_updated': lastUpdated,
    };
  }

  Wallet copyWith({
    int? id,
    int? userId,
    int? diamonds,
    int? gold,
    String? lastUpdated,
  }) {
    return Wallet(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      diamonds: diamonds ?? this.diamonds,
      gold: gold ?? this.gold,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}

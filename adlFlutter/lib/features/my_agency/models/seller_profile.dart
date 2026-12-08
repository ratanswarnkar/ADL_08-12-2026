/// Model for seller profile from API (seller_profile array).
class SellerProfile {
  final int id;
  final int userId;
  final String name;
  final String email;
  final String mobile;
  final String? country;
  final String? address;
  final String? paymentType;
  final int walletGold;
  final String walletUsdt;
  final int exchangeRate;
  final int status;
  final String createdAt;
  final String requestStatus;
  final String? adminRemark;
  final String requestedAt;

  const SellerProfile({
    required this.id,
    required this.userId,
    required this.name,
    required this.email,
    required this.mobile,
    this.country,
    this.address,
    this.paymentType,
    required this.walletGold,
    required this.walletUsdt,
    required this.exchangeRate,
    required this.status,
    required this.createdAt,
    required this.requestStatus,
    this.adminRemark,
    required this.requestedAt,
  });

  static String? _parseString(Map<String, dynamic> json, String key) {
    final v = json[key];
    if (v == null) return null;
    if (v is String) return v.isEmpty ? null : v;
    return v.toString();
  }

  /// Parse payment_type: API may return string ("USDT") or object { "name": "USDT", "code": "USDT" }
  static String? _parsePaymentType(Map<String, dynamic> json) {
    final v = json['payment_type'] ?? json['paymentType'];
    if (v == null) return null;
    if (v is String) return v.isEmpty ? null : v;
    if (v is Map<String, dynamic>) {
      final name = v['name'] as String?;
      final code = v['code'] as String?;
      return name ?? code;
    }
    return null;
  }

  factory SellerProfile.fromJson(Map<String, dynamic> json) {
    return SellerProfile(
      id: json['id'] as int? ?? 0,
      userId: json['user_id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      mobile: json['mobile'] as String? ?? '',
      country: json['country'] as String?,
      address: _parseString(json, 'address'),
      paymentType: _parsePaymentType(json),
      walletGold: json['wallet_gold'] as int? ?? 0,
      walletUsdt: json['wallet_usdt'] as String? ?? '0.00',
      exchangeRate: json['exchange_rate'] as int? ?? 0,
      status: json['status'] as int? ?? 0,
      createdAt: json['created_at'] as String? ?? '',
      requestStatus: json['request_status'] as String? ?? '',
      adminRemark: json['admin_remark'] as String?,
      requestedAt: json['requested_at'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'email': email,
      'mobile': mobile,
      'country': country,
      'address': address,
      'payment_type': paymentType,
      'wallet_gold': walletGold,
      'wallet_usdt': walletUsdt,
      'exchange_rate': exchangeRate,
      'status': status,
      'created_at': createdAt,
      'request_status': requestStatus,
      'admin_remark': adminRemark,
      'requested_at': requestedAt,
    };
  }
}

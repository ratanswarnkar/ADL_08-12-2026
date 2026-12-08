/// Model representing a seller in the seller list API
class Seller {
  final int id;
  final int userId;
  final String name;
  final String email;
  final String mobile;
  final String avatarUrl;
  final String displayId;
  final String? address;
  final String? country;
  final int walletGold;
  final String walletUsdt;
  final String? paymentType;
  final List<String> paymentMethods;
  final int successfulOrdersLast30Days;
  final int exchangeRate;
  final int status;
  final String? createdAt;
  final String requestStatus;
  final String? adminRemark;
  final String? requestedAt;
  final int isDeleted;

  Seller({
    required this.id,
    required this.userId,
    required this.name,
    required this.email,
    required this.mobile,
    required this.avatarUrl,
    required this.displayId,
    this.address,
    this.country,
    required this.walletGold,
    required this.walletUsdt,
    this.paymentType,
    required this.paymentMethods,
    required this.successfulOrdersLast30Days,
    required this.exchangeRate,
    required this.status,
    this.createdAt,
    required this.requestStatus,
    this.adminRemark,
    this.requestedAt,
    required this.isDeleted,
  });

  factory Seller.fromJson(Map<String, dynamic> json) {
    return Seller(
      id: _parseInt(json['id'], 0),
      userId: _parseInt(json['user_id'], 0),
      name: _parseString(json['name']) ?? '',
      email: _parseString(json['email']) ?? '',
      mobile: _parseString(json['mobile']) ?? '',
      avatarUrl: _parseString(
            json['image'] ??
                json['avatar'] ??
                json['avatar_url'] ??
                json['profile_image'] ??
                json['photo'],
          ) ??
          '',
      displayId:
          _parseString(json['seller_code'] ?? json['seller_id'] ?? json['uid']) ??
          _parseInt(json['user_id'], 0).toString(),
      address: _parseString(json['address']),
      country: _parseString(json['country']),
      walletGold: _parseInt(json['wallet_gold'], 0),
      walletUsdt: _parseString(json['wallet_usdt']) ?? '0.00',
      paymentType: _parsePaymentType(json),
      paymentMethods: _parsePaymentMethods(json),
      successfulOrdersLast30Days: _parseInt(
        json['successful_orders_last_30_days'] ??
            json['successful_orders_30_days'] ??
            json['successful_orders'] ??
            json['order_count_30_days'] ??
            json['orders_count_30_days'],
        0,
      ),
      exchangeRate: _parseInt(json['exchange_rate'], 0),
      status: _parseInt(json['status'], 0),
      createdAt: _parseString(json['created_at']),
      requestStatus: _parseString(json['request_status']) ?? '',
      adminRemark: _parseString(json['admin_remark']),
      requestedAt: _parseString(json['requested_at']),
      isDeleted: _parseInt(json['is_deleted'], 0),
    );
  }

  static int _parseInt(dynamic value, int defaultValue) {
    if (value == null) return defaultValue;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? defaultValue;
    return defaultValue;
  }

  static String? _parseString(dynamic value) {
    if (value == null) return null;
    if (value is String) {
      final trimmed = value.trim();
      return trimmed.isEmpty ? null : trimmed;
    }
    return value.toString();
  }

  static String? _parsePaymentType(Map<String, dynamic> json) {
    final value = json['payment_type'] ?? json['paymentType'];
    if (value == null) return null;
    if (value is String) return value.trim().isEmpty ? null : value.trim();
    if (value is Map<String, dynamic>) {
      return _parseString(value['name'] ?? value['code']);
    }
    return _parseString(value);
  }

  static List<String> _parsePaymentMethods(Map<String, dynamic> json) {
    final methods = <String>{};

    final rawList =
        json['payment_methods'] ??
        json['paymentMethods'] ??
        json['payment_modes'] ??
        json['paymentModes'];
    if (rawList is List) {
      for (final item in rawList) {
        final method = _parseString(item);
        if (method != null) methods.add(method);
      }
    }

    final flags = <String, String>{
      'bank_transfers': 'Bank Transfers',
      'bank_transfer': 'Bank Transfers',
      'google_pay': 'Google Pay',
      'phone_pe': 'PhonePe',
      'phonepay': 'PhonePe',
      'paytm': 'Paytm',
    };

    for (final entry in flags.entries) {
      final value = json[entry.key];
      if (value == null) continue;
      final enabled =
          value == true ||
          value == 1 ||
          value == '1' ||
          value.toString().toLowerCase() == 'true';
      if (enabled) {
        methods.add(entry.value);
      }
    }

    final paymentType = _parsePaymentType(json);
    if (paymentType != null) {
      methods.add(paymentType);
    }

    return methods.toList();
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'email': email,
      'mobile': mobile,
      'avatar_url': avatarUrl,
      'display_id': displayId,
      'address': address,
      'country': country,
      'wallet_gold': walletGold,
      'wallet_usdt': walletUsdt,
      'payment_type': paymentType,
      'payment_methods': paymentMethods,
      'successful_orders_last_30_days': successfulOrdersLast30Days,
      'exchange_rate': exchangeRate,
      'status': status,
      'created_at': createdAt,
      'request_status': requestStatus,
      'admin_remark': adminRemark,
      'requested_at': requestedAt,
      'is_deleted': isDeleted,
    };
  }

  @override
  String toString() {
    return 'Seller(id: $id, name: $name, email: $email, walletGold: $walletGold)';
  }
}

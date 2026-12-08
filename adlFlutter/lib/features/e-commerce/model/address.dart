class EcomAddress {
  final int id;
  final String name;
  final String mobile;
  final String addressLine1;
  final String? addressLine2;
  final String city;
  final String state;
  final String pincode;
  final int isDefault;
  final DateTime? createdAt;

  const EcomAddress({
    required this.id,
    required this.name,
    required this.mobile,
    required this.addressLine1,
    this.addressLine2,
    required this.city,
    required this.state,
    required this.pincode,
    required this.isDefault,
    this.createdAt,
  });

  factory EcomAddress.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic value, {int fallback = 0}) {
      if (value is int) return value;
      if (value is num) return value.toInt();
      if (value is String) return int.tryParse(value) ?? fallback;
      return fallback;
    }

    DateTime? parseDate(dynamic value) {
      if (value is String && value.isNotEmpty) {
        return DateTime.tryParse(value);
      }
      return null;
    }

    return EcomAddress(
      id: parseInt(json['id']),
      name: (json['name'] ?? '').toString(),
      mobile: (json['mobile'] ?? '').toString(),
      addressLine1: (json['address_line1'] ?? '').toString(),
      addressLine2: json['address_line2']?.toString(),
      city: (json['city'] ?? '').toString(),
      state: (json['state'] ?? '').toString(),
      pincode: (json['pincode'] ?? '').toString(),
      isDefault: parseInt(json['is_default']),
      createdAt: parseDate(json['created_at']),
    );
  }

  String get fullAddress {
    final parts = <String>[
      addressLine1.trim(),
      (addressLine2 ?? '').trim(),
      city.trim(),
      state.trim(),
      pincode.trim(),
    ].where((part) => part.isNotEmpty).toList();

    return parts.join(', ');
  }

  bool get isDefaultAddress => isDefault == 1;
}

class AddEditEcomAddressRequest {
  final int userId;
  final int? id;
  final String name;
  final String mobile;
  final String addressLine1;
  final String? addressLine2;
  final String city;
  final String state;
  final String pincode;
  final int isDefault;

  const AddEditEcomAddressRequest({
    required this.userId,
    this.id,
    required this.name,
    required this.mobile,
    required this.addressLine1,
    this.addressLine2,
    required this.city,
    required this.state,
    required this.pincode,
    this.isDefault = 1,
  });

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'userId': userId,
      'name': name,
      'mobile': mobile,
      'address_line1': addressLine1,
      'address_line2': addressLine2,
      'city': city,
      'state': state,
      'pincode': pincode,
      'is_default': isDefault,
    };
  }
}

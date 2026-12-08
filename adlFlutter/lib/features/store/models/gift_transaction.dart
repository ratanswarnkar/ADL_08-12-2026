import '../../settings/models/gift.dart';

class GiftTransaction {
  final int id;
  final int userId;
  final int giftId;
  final int diamondsUsed;
  final int isAvailable;
  final int validity;
  final String createdAt;

  GiftTransaction({
    required this.id,
    required this.userId,
    required this.giftId,
    required this.diamondsUsed,
    required this.isAvailable,
    required this.validity,
    required this.createdAt,
  });

  /// Profile `purchased_gifts` has gift rows, not purchase rows.
  /// Use a stable synthetic id so reinstall can restore ownership locally.
  factory GiftTransaction.fromPurchasedGift({
    required int userId,
    required Gift gift,
  }) {
    return GiftTransaction(
      id: userId * 1000000 + gift.id,
      userId: userId,
      giftId: gift.id,
      diamondsUsed: gift.coinValue,
      isAvailable: 1,
      validity: 1,
      createdAt: gift.createdAt,
    );
  }

  factory GiftTransaction.fromJson(Map<String, dynamic> json) {
    final id = _parseInt(json['id'], -1);
    final userId = _parseInt(json['user_id'], -1);
    final giftId = _parseInt(json['gift_id'], -1);
    final diamondsUsed = _parseInt(json['diamonds_used'], 0);
    if (id < 0 || userId < 0 || giftId < 0) {
      throw FormatException(
        'GiftTransaction missing required fields: id=$id, user_id=$userId, gift_id=$giftId',
      );
    }
    return GiftTransaction(
      id: id,
      userId: userId,
      giftId: giftId,
      diamondsUsed: diamondsUsed,
      isAvailable: _parseInt(json['is_availble'], _parseInt(json['is_available'], 1)),
      validity: _parseInt(json['validity'], 1),
      createdAt: json['created_at']?.toString() ?? '',
    );
  }

  static int _parseInt(dynamic value, int defaultValue) {
    if (value == null) return defaultValue;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? defaultValue;
    return defaultValue;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'gift_id': giftId,
      'diamonds_used': diamondsUsed,
      'is_availble': isAvailable,
      'validity': validity,
      'created_at': createdAt,
    };
  }
}

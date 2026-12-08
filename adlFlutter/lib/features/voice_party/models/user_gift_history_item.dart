class UserGiftHistoryItem {
  final int id;
  final int senderId;
  final int receiverId;
  final int giftId;
  final int diamondsUsed;
  final DateTime createdAt;
  final String giftName;
  final String giftImage;
  final int coinValue;
  final String senderName;
  final String senderImage;
  final String receiverName;
  final String receiverImage;

  const UserGiftHistoryItem({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.giftId,
    required this.diamondsUsed,
    required this.createdAt,
    required this.giftName,
    required this.giftImage,
    required this.coinValue,
    required this.senderName,
    required this.senderImage,
    required this.receiverName,
    required this.receiverImage,
  });

  factory UserGiftHistoryItem.fromJson(Map<String, dynamic> json) {
    return UserGiftHistoryItem(
      id: _int(json['id']),
      senderId: _int(json['sender_id']),
      receiverId: _int(json['receiver_id']),
      giftId: _int(json['gift_id']),
      diamondsUsed: _int(json['diamonds_used']),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
      giftName: json['gift_name'] as String? ?? '',
      giftImage: json['gift_image'] as String? ?? '',
      coinValue: _int(json['coin_value']),
      senderName: json['sender_name'] as String? ?? '',
      senderImage: json['sender_image'] as String? ?? '',
      receiverName: json['receiver_name'] as String? ?? '',
      receiverImage: json['receiver_image'] as String? ?? '',
    );
  }

  static int _int(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}

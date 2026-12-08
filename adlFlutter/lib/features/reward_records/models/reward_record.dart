enum RewardType {
  coins,
  gift,
  car,
  profilePhotoFrame,
}

class RewardRecord {
  final String id;
  final String title;
  final DateTime dateTime;
  final RewardType rewardType;
  final String amount; // e.g., "x22500", "x30", "x7d"
  final String? iconUrl;

  RewardRecord({
    required this.id,
    required this.title,
    required this.dateTime,
    required this.rewardType,
    required this.amount,
    this.iconUrl,
  });

  String get rewardTypeLabel {
    switch (rewardType) {
      case RewardType.coins:
        return 'coins';
      case RewardType.gift:
        return 'Gift';
      case RewardType.car:
        return 'car';
      case RewardType.profilePhotoFrame:
        return 'Profile photo frame';
    }
  }

  factory RewardRecord.fromJson(Map<String, dynamic> json) {
    return RewardRecord(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Task Rewards',
      dateTime: DateTime.parse(json['date_time'] as String),
      rewardType: _parseRewardType(json['reward_type'] as String? ?? ''),
      amount: json['amount'] as String? ?? '',
      iconUrl: json['icon_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'date_time': dateTime.toIso8601String(),
      'reward_type': rewardType.name,
      'amount': amount,
      if (iconUrl != null) 'icon_url': iconUrl,
    };
  }

  static RewardType _parseRewardType(String type) {
    switch (type.toLowerCase()) {
      case 'coins':
        return RewardType.coins;
      case 'gift':
        return RewardType.gift;
      case 'car':
        return RewardType.car;
      case 'profile_photo_frame':
      case 'profilephotoframe':
        return RewardType.profilePhotoFrame;
      default:
        return RewardType.coins;
    }
  }
}

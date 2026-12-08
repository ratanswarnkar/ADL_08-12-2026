import '../../settings/models/gift.dart';

/// One entry in chrishma_list from gift received (user's gift value in room).
class ChrishmaListItem {
  final int userId;
  final String giftValue;
  final String? name;
  final String? avatarUrl;

  const ChrishmaListItem({
    required this.userId,
    required this.giftValue,
    this.name,
    this.avatarUrl,
  });

  factory ChrishmaListItem.fromJson(Map<String, dynamic> json) {
    final userId = json['user_id'];
    return ChrishmaListItem(
      userId: userId is int
          ? userId
          : (userId is num
                ? userId.toInt()
                : int.tryParse(userId?.toString() ?? '') ?? 0),
      giftValue: (json['gift_value']?.toString() ?? '0'),
      name: json['name'] as String?,
      avatarUrl: json['avatar_url'] as String?,
    );
  }
}

class GiftReceived {
  final int senderId;
  final int hostId;
  final int receiverId;
  final Gift gift;
  final GiftSenderData senderData;
  final GiftReceiverData receiverData;
  final int diamonds;
  final DateTime timestamp;
  final Duration duration;
  /// When true, room charisma mode is on and chrishma_list is present.
  final bool isChrishma;
  /// List of user_id -> gift_value for seat display (when isChrishma is true).
  final List<ChrishmaListItem>? chrishmaList;
  /// All gift receivers (multi-send). Used to bump charisma for users missing from chrishma_list.
  final List<GiftReceiverShare> receivers;
  /// When true (is_lucky: 1), this is a lucky gift. When false (is_lucky: 0), normal gift.
  final bool isLucky;
  /// When true, show lucky trigger glowing circle animation (10th lucky gift).
  final bool luckyTrigger;
  /// Bonus value to display in lucky trigger animation (e.g. "100").
  final String luckyBonus;
  /// Lucky count from API (e.g. 10th lucky gift).
  final int luckyCount;

  const GiftReceived({
    required this.senderId,
    required this.hostId,
    required this.receiverId,
    required this.gift,
    required this.senderData,
    required this.receiverData,
    required this.diamonds,
    required this.timestamp,
    this.duration = const Duration(seconds: 5),
    this.isChrishma = false,
    this.chrishmaList,
    this.receivers = const [],
    this.isLucky = false,
    this.luckyTrigger = false,
    this.luckyBonus = '0',
    this.luckyCount = 0,
  });

  bool get isExpired {
    return DateTime.now().difference(timestamp) > duration;
  }

  factory GiftReceived.fromJson(Map<String, dynamic> json) {
    // Parse gift: backend may send purchaseData: null and only gift_id at top level (room gift).
    Map<String, dynamic> purchaseData =
        json['purchaseData'] as Map<String, dynamic>? ?? {};
    if (purchaseData.isEmpty && json['gift_id'] != null) {
      purchaseData = {
        'id': json['gift_id'],
        'category_id': 0,
        'name': '',
        'animation': '',
        'thumbnail_image': '',
      };
    }
    final gift = Gift.fromJson(purchaseData);

    // Parse senderData
    final senderDataJson = json['senderData'] as Map<String, dynamic>? ?? {};
    final senderData = GiftSenderData.fromJson(senderDataJson);

    // Parse receiverData: backend may send receivers: [{ receiver_id, receiverData }] instead of top-level receiverData
    Map<String, dynamic> receiverDataJson =
        json['receiverData'] as Map<String, dynamic>? ?? {};
    final receivers = json['receivers'] as List<dynamic>?;
    if (receivers != null && receivers.isNotEmpty) {
      final first = receivers.first;
      if (first is Map<String, dynamic>) {
        receiverDataJson =
            first['receiverData'] as Map<String, dynamic>? ?? receiverDataJson;
      }
    }
    final receiverData = GiftReceiverData.fromJson(receiverDataJson);
    final parsedReceivers = <GiftReceiverShare>[];
    if (receivers != null) {
      for (final raw in receivers) {
        if (raw is! Map) continue;
        final item = Map<String, dynamic>.from(raw);
        final id =
            _parseInt(item['receiver_id']) ??
            _parseInt((item['receiverData'] as Map?)?['id']);
        if (id == null || id <= 0) continue;
        parsedReceivers.add(
          GiftReceiverShare(
            userId: id,
            charismaEarned: _parseInt(item['charisma_earned']) ?? 0,
          ),
        );
      }
    }
    final receiverId = parsedReceivers.isNotEmpty
        ? parsedReceivers.first.userId
        : receiverData.id;
    if (parsedReceivers.isEmpty && receiverId > 0) {
      parsedReceivers.add(
        GiftReceiverShare(
          userId: receiverId,
          charismaEarned: _parseInt(json['charisma_earned']) ?? 0,
        ),
      );
    }

    final isChrishma = json['is_chrishma'] == true || json['is_chrishma'] == 1;
    // is_lucky: 1 = lucky gift, 0 = normal. Check top-level or first receiver.
    bool isLucky = json['is_lucky'] == true || json['is_lucky'] == 1;
    if (!isLucky && receivers != null && receivers.isNotEmpty) {
      final first = receivers.first;
      if (first is Map<String, dynamic>) {
        isLucky = first['is_lucky'] == true || first['is_lucky'] == 1;
      }
    }
    // lucky_trigger: top-level, camelCase, or inside first receiver
    // API sends lucky_trigger / luckyTrigger (bool, int 1, or string "true"/"1")
    bool _isTruthy(dynamic v) =>
        v == true || v == 1 || (v?.toString().toLowerCase() ?? '') == 'true' || v?.toString() == '1';
    bool luckyTrigger = _isTruthy(json['lucky_trigger']) || _isTruthy(json['luckyTrigger']);
    if (!luckyTrigger && receivers != null && receivers.isNotEmpty) {
      final first = receivers.first;
      if (first is Map<String, dynamic>) {
        luckyTrigger = _isTruthy(first['lucky_trigger']) || _isTruthy(first['luckyTrigger']);
      }
    }
    // lucky_bonus, lucky_trigger, lucky_count - top-level ya first receiver me
    var lb = json['lucky_bonus'] ?? json['luckyBonus'];
    var lc = json['lucky_count'];
    if (receivers != null && receivers.isNotEmpty) {
      final first = receivers.first;
      if (first is Map<String, dynamic>) {
        lb ??= first['lucky_bonus'] ?? first['luckyBonus'];
        lc ??= first['lucky_count'] ?? first['luckyCount'];
      }
    }
    final luckyBonus = lb?.toString() ?? '0';
    final luckyCount = _parseInt(lc) ?? 0;
    List<ChrishmaListItem>? chrishmaList;
    final listData = json['chrishma_list'] as List<dynamic>?;
    if (listData != null && listData.isNotEmpty) {
      chrishmaList = listData
          .whereType<Map>()
          .map((e) => ChrishmaListItem.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }

    return GiftReceived(
      senderId: json['sender_id'] as int? ?? 0,
      hostId: json['host_id'] as int? ?? 0,
      receiverId: receiverId,
      gift: gift,
      senderData: senderData,
      receiverData: receiverData,
      diamonds: json['diamonds'] as int? ?? 0,
      timestamp: DateTime.now(),
      duration: const Duration(seconds: 3),
      isChrishma: isChrishma,
      chrishmaList: chrishmaList,
      receivers: parsedReceivers,
      isLucky: isLucky,
      luckyTrigger: luckyTrigger,
      luckyBonus: luckyBonus,
      luckyCount: luckyCount,
    );
  }
}

int? _parseInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString());
}

class GiftReceiverShare {
  final int userId;
  final int charismaEarned;

  const GiftReceiverShare({
    required this.userId,
    required this.charismaEarned,
  });
}

class GiftSenderData {
  final int id;
  final String name;
  final String? avatarUrl;
  final String? username;

  const GiftSenderData({
    required this.id,
    required this.name,
    this.avatarUrl,
    this.username,
  });

  factory GiftSenderData.fromJson(Map<String, dynamic> json) {
    return GiftSenderData(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? json['username'] as String? ?? 'Unknown',
      avatarUrl: json['avatar_url'] as String?,
      username: json['username'] as String?,
    );
  }
}

class GiftReceiverData {
  final int id;
  final String name;
  final String? avatarUrl;
  final String? username;

  const GiftReceiverData({
    required this.id,
    required this.name,
    this.avatarUrl,
    this.username,
  });

  factory GiftReceiverData.fromJson(Map<String, dynamic> json) {
    return GiftReceiverData(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? json['username'] as String? ?? 'Unknown',
      avatarUrl: json['avatar_url'] as String?,
      username: json['username'] as String?,
    );
  }
}

/// Item on the Lucky Spin Wheel
class SpinItem {
  final int id;
  final String title;
  final String itemType; // 'golds' | 'gift' | 'vip' | 'empty'
  final int value;
  final String image;
  final double probability;

  const SpinItem({
    required this.id,
    required this.title,
    required this.itemType,
    required this.value,
    required this.image,
    this.probability = 0.0,
  });

  factory SpinItem.fromJson(Map<String, dynamic> json) {
    return SpinItem(
      id: json['id'] is num ? (json['id'] as num).toInt() : 0,
      title: json['title']?.toString() ?? '',
      itemType: json['item_type']?.toString() ?? 'golds',
      value: json['value'] is num ? (json['value'] as num).toInt() : 0,
      image: json['image']?.toString() ?? '',
      probability: json['probability'] is num ? (json['probability'] as num).toDouble() : 0.0,
    );
  }
}

/// Spin play response from POST /api/game/spin
class SpinPlayResult {
  final bool err;
  final String msg;
  final SpinItem? wonItem;
  final int targetIndex;
  final int remainingGolds;

  const SpinPlayResult({
    required this.err,
    required this.msg,
    this.wonItem,
    this.targetIndex = 0,
    this.remainingGolds = 0,
  });

  factory SpinPlayResult.fromJson(Map<String, dynamic> json, List<SpinItem> currentItems) {
    SpinItem? won;
    int index = 0;
    if (json['wonItem'] is Map) {
      won = SpinItem.fromJson(Map<String, dynamic>.from(json['wonItem'] as Map));
      final foundIdx = currentItems.indexWhere((it) => it.id == won?.id);
      if (foundIdx != -1) index = foundIdx;
    }

    return SpinPlayResult(
      err: json['err'] == true,
      msg: json['msg']?.toString() ?? '',
      wonItem: won,
      targetIndex: index,
      remainingGolds: json['remainingGolds'] is num ? (json['remainingGolds'] as num).toInt() : 0,
    );
  }
}

/// Spin history entry
class SpinHistoryItem {
  final int id;
  final int tier;
  final String prizeTitle;
  final int prizeValue;
  final String createdAt;

  const SpinHistoryItem({
    required this.id,
    required this.tier,
    required this.prizeTitle,
    required this.prizeValue,
    required this.createdAt,
  });

  factory SpinHistoryItem.fromJson(Map<String, dynamic> json) {
    return SpinHistoryItem(
      id: json['id'] is num ? (json['id'] as num).toInt() : 0,
      tier: json['tier'] is num ? (json['tier'] as num).toInt() : 100,
      prizeTitle: json['prize_title']?.toString() ?? '',
      prizeValue: json['prize_value'] is num ? (json['prize_value'] as num).toInt() : 0,
      createdAt: json['created_at']?.toString() ?? '',
    );
  }
}

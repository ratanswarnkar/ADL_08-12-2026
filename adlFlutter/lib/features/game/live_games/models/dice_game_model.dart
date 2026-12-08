/// Outcome of Lucky Dice Roll (POST /api/dice/playDiceGame)
class DiceRollResult {
  final bool isWin;
  final String msg;
  final int dice1;
  final int dice2;
  final int sum;
  final int betAmount;
  final int winAmount;
  final double multiplier;
  final int remainingGolds;

  const DiceRollResult({
    required this.isWin,
    required this.msg,
    required this.dice1,
    required this.dice2,
    required this.sum,
    required this.betAmount,
    required this.winAmount,
    required this.multiplier,
    required this.remainingGolds,
  });

  factory DiceRollResult.fromJson(Map<String, dynamic> json) {
    final roll = json['rollResult'] is Map ? Map<String, dynamic>.from(json['rollResult'] as Map) : {};
    return DiceRollResult(
      isWin: json['isWin'] == true,
      msg: json['msg']?.toString() ?? '',
      dice1: roll['dice1'] is num ? (roll['dice1'] as num).toInt() : 1,
      dice2: roll['dice2'] is num ? (roll['dice2'] as num).toInt() : 1,
      sum: roll['sum'] is num ? (roll['sum'] as num).toInt() : 2,
      betAmount: json['betAmount'] is num ? (json['betAmount'] as num).toInt() : 0,
      winAmount: json['winAmount'] is num ? (json['winAmount'] as num).toInt() : 0,
      multiplier: json['multiplier'] is num ? (json['multiplier'] as num).toDouble() : 0.0,
      remainingGolds: json['remainingGolds'] is num ? (json['remainingGolds'] as num).toInt() : 0,
    );
  }
}

/// Dice history log entry
class DiceHistoryItem {
  final int id;
  final int betAmount;
  final int winAmount;
  final int dice1;
  final int dice2;
  final int sum;
  final bool isWin;
  final String createdAt;

  const DiceHistoryItem({
    required this.id,
    required this.betAmount,
    required this.winAmount,
    required this.dice1,
    required this.dice2,
    required this.sum,
    required this.isWin,
    required this.createdAt,
  });

  factory DiceHistoryItem.fromJson(Map<String, dynamic> json) {
    return DiceHistoryItem(
      id: json['id'] is num ? (json['id'] as num).toInt() : 0,
      betAmount: json['bet_amount'] is num ? (json['bet_amount'] as num).toInt() : 0,
      winAmount: json['win_amount'] is num ? (json['win_amount'] as num).toInt() : 0,
      dice1: json['dice_1'] is num ? (json['dice_1'] as num).toInt() : 1,
      dice2: json['dice_2'] is num ? (json['dice_2'] as num).toInt() : 1,
      sum: json['sum'] is num ? (json['sum'] as num).toInt() : 2,
      isWin: json['is_win'] == 1 || json['is_win'] == true,
      createdAt: json['created_at']?.toString() ?? '',
    );
  }
}

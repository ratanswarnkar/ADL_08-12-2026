import 'dart:math' as math;

/// Definition of the 8 Greedy Roulette slots
class GreedyBodgieDef {
  final int index;
  final String name;
  final String category; // 'fruit' | 'car'
  final int multiplier;
  final String iconAsset;

  const GreedyBodgieDef({
    required this.index,
    required this.name,
    required this.category,
    required this.multiplier,
    required this.iconAsset,
  });
}

/// Static 8 slots configured for Greedy Roulette
class GreedyConstants {
  static const List<GreedyBodgieDef> slots = [
    GreedyBodgieDef(index: 0, name: 'Apple', category: 'fruit', multiplier: 5, iconAsset: 'assets/icons/apple.png'),
    GreedyBodgieDef(index: 1, name: 'Orange', category: 'fruit', multiplier: 5, iconAsset: 'assets/icons/orange.png'),
    GreedyBodgieDef(index: 2, name: 'Mango', category: 'fruit', multiplier: 5, iconAsset: 'assets/icons/mango.png'),
    GreedyBodgieDef(index: 3, name: 'Watermelon', category: 'fruit', multiplier: 5, iconAsset: 'assets/icons/watermelon.png'),
    GreedyBodgieDef(index: 4, name: 'BMW', category: 'car', multiplier: 10, iconAsset: 'assets/icons/bmw.png'),
    GreedyBodgieDef(index: 5, name: 'Ferrari', category: 'car', multiplier: 15, iconAsset: 'assets/icons/ferrari.png'),
    GreedyBodgieDef(index: 6, name: 'Lamborghini', category: 'car', multiplier: 25, iconAsset: 'assets/icons/lamborghini.png'),
    GreedyBodgieDef(index: 7, name: 'Porsche', category: 'car', multiplier: 45, iconAsset: 'assets/icons/porsche.png'),
  ];
}

/// Timing synchronization for Greedy 37s round cycle
class GreedyTiming {
  final int serverTime;
  final int roundStartedAt;
  final int bettingEndsAt;
  final int roundEndsAt;
  final int nextRoundAt;

  const GreedyTiming({
    required this.serverTime,
    required this.roundStartedAt,
    required this.bettingEndsAt,
    required this.roundEndsAt,
    required this.nextRoundAt,
  });

  factory GreedyTiming.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return GreedyTiming(
      serverTime: json['serverTime'] is num ? (json['serverTime'] as num).toInt() : now,
      roundStartedAt: json['roundStartedAt'] is num ? (json['roundStartedAt'] as num).toInt() : now,
      bettingEndsAt: json['bettingEndsAt'] is num ? (json['bettingEndsAt'] as num).toInt() : (now + 32000),
      roundEndsAt: json['roundEndsAt'] is num ? (json['roundEndsAt'] as num).toInt() : (now + 32000),
      nextRoundAt: json['nextRoundAt'] is num ? (json['nextRoundAt'] as num).toInt() : (now + 37000),
    );
  }

  int get remainingBetSeconds {
    final now = DateTime.now().millisecondsSinceEpoch;
    final diff = bettingEndsAt - now;
    return math.max(0, (diff / 1000).ceil());
  }
}

/// Active state of Greedy Roulette
class GreedyGameState {
  final String roundNumber;
  final String gameStatus; // 'open' | 'closed'
  final Map<int, int> slotCoins; // slotIndex -> totalCoins placed by all players
  final Map<int, int> myBets; // slotIndex -> my bet amount
  final int? winnerBodgie; // 0..7
  final String? winnerName;
  final int? winnerMultiplier;
  final GreedyTiming? timing;
  final String? lastMessage;
  final bool isSubmittingBet;

  const GreedyGameState({
    this.roundNumber = '',
    this.gameStatus = 'closed',
    this.slotCoins = const {0: 0, 1: 0, 2: 0, 3: 0, 4: 0, 5: 0, 6: 0, 7: 0},
    this.myBets = const {0: 0, 1: 0, 2: 0, 3: 0, 4: 0, 5: 0, 6: 0, 7: 0},
    this.winnerBodgie,
    this.winnerName,
    this.winnerMultiplier,
    this.timing,
    this.lastMessage,
    this.isSubmittingBet = false,
  });

  bool get isOpen => gameStatus == 'open';
  bool get isBettingAllowed => isOpen && (timing?.remainingBetSeconds ?? 0) > 0;
  int get totalPot => slotCoins.values.fold(0, (sum, c) => sum + c);
  int get myTotalBet => myBets.values.fold(0, (sum, c) => sum + c);

  GreedyGameState copyWith({
    String? roundNumber,
    String? gameStatus,
    Map<int, int>? slotCoins,
    Map<int, int>? myBets,
    int? winnerBodgie,
    String? winnerName,
    int? winnerMultiplier,
    GreedyTiming? timing,
    String? lastMessage,
    bool? isSubmittingBet,
  }) {
    return GreedyGameState(
      roundNumber: roundNumber ?? this.roundNumber,
      gameStatus: gameStatus ?? this.gameStatus,
      slotCoins: slotCoins ?? this.slotCoins,
      myBets: myBets ?? this.myBets,
      winnerBodgie: winnerBodgie ?? this.winnerBodgie,
      winnerName: winnerName ?? this.winnerName,
      winnerMultiplier: winnerMultiplier ?? this.winnerMultiplier,
      timing: timing ?? this.timing,
      lastMessage: lastMessage ?? this.lastMessage,
      isSubmittingBet: isSubmittingBet ?? this.isSubmittingBet,
    );
  }
}

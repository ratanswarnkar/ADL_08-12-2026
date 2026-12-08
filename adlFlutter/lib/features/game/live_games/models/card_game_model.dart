import 'dart:math' as math;

/// Single hand outcome item in Teen Patti Lucky 3
class CardWinnerHand {
  final String name; // e.g. "Seat A", "Seat B", "Seat C"
  final List<String> cards; // e.g. ["SA", "HA", "DA"]
  final String rank; // e.g. "Trio / Trail", "Pure Sequence", "Pair", "High Card"
  final bool isWinner;

  const CardWinnerHand({
    required this.name,
    required this.cards,
    required this.rank,
    required this.isWinner,
  });

  factory CardWinnerHand.fromJson(Map<String, dynamic> json) {
    return CardWinnerHand(
      name: json['name']?.toString() ?? '',
      cards: (json['cards'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      rank: json['rank']?.toString() ?? '',
      isWinner: json['isWinner'] == true,
    );
  }
}

/// Timing synchronization for the 37s round cycle
class CardGameTiming {
  final int serverTime;
  final int roundStartedAt;
  final int bettingEndsAt;
  final int roundEndsAt;
  final int nextRoundAt;

  const CardGameTiming({
    required this.serverTime,
    required this.roundStartedAt,
    required this.bettingEndsAt,
    required this.roundEndsAt,
    required this.nextRoundAt,
  });

  factory CardGameTiming.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return CardGameTiming(
      serverTime: json['serverTime'] is num ? (json['serverTime'] as num).toInt() : now,
      roundStartedAt: json['roundStartedAt'] is num ? (json['roundStartedAt'] as num).toInt() : now,
      bettingEndsAt: json['bettingEndsAt'] is num ? (json['bettingEndsAt'] as num).toInt() : (now + 32000),
      roundEndsAt: json['roundEndsAt'] is num ? (json['roundEndsAt'] as num).toInt() : (now + 32000),
      nextRoundAt: json['nextRoundAt'] is num ? (json['nextRoundAt'] as num).toInt() : (now + 37000),
    );
  }

  /// Calculates remaining betting seconds based on local monotonic clock
  int get remainingBetSeconds {
    final now = DateTime.now().millisecondsSinceEpoch;
    final diff = bettingEndsAt - now;
    return math.max(0, (diff / 1000).ceil());
  }

  /// Calculates seconds until the entire round restarts
  int get remainingRoundSeconds {
    final now = DateTime.now().millisecondsSinceEpoch;
    final diff = nextRoundAt - now;
    return math.max(0, (diff / 1000).ceil());
  }
}

/// Active state of Teen Patti Lucky 3 Game
class CardGameState {
  final String roundNumber;
  final String gameStatus; // 'open' | 'closed'
  final int totalSeatA;
  final int totalSeatB;
  final int totalSeatC;
  final int myBetA;
  final int myBetB;
  final int myBetC;
  final String? winSeatName; // 'A' | 'B' | 'C'
  final List<CardWinnerHand> winnerSet;
  final List<String> recentWinners;
  final CardGameTiming? timing;
  final String? lastMessage;
  final bool isSubmittingBet;

  const CardGameState({
    this.roundNumber = '',
    this.gameStatus = 'closed',
    this.totalSeatA = 0,
    this.totalSeatB = 0,
    this.totalSeatC = 0,
    this.myBetA = 0,
    this.myBetB = 0,
    this.myBetC = 0,
    this.winSeatName,
    this.winnerSet = const [],
    this.recentWinners = const [],
    this.timing,
    this.lastMessage,
    this.isSubmittingBet = false,
  });

  bool get isOpen => gameStatus == 'open';
  bool get isBettingAllowed => isOpen && (timing?.remainingBetSeconds ?? 0) > 0;
  int get totalPot => totalSeatA + totalSeatB + totalSeatC;
  int get myTotalBet => myBetA + myBetB + myBetC;

  CardGameState copyWith({
    String? roundNumber,
    String? gameStatus,
    int? totalSeatA,
    int? totalSeatB,
    int? totalSeatC,
    int? myBetA,
    int? myBetB,
    int? myBetC,
    String? winSeatName,
    List<CardWinnerHand>? winnerSet,
    List<String>? recentWinners,
    CardGameTiming? timing,
    String? lastMessage,
    bool? isSubmittingBet,
  }) {
    return CardGameState(
      roundNumber: roundNumber ?? this.roundNumber,
      gameStatus: gameStatus ?? this.gameStatus,
      totalSeatA: totalSeatA ?? this.totalSeatA,
      totalSeatB: totalSeatB ?? this.totalSeatB,
      totalSeatC: totalSeatC ?? this.totalSeatC,
      myBetA: myBetA ?? this.myBetA,
      myBetB: myBetB ?? this.myBetB,
      myBetC: myBetC ?? this.myBetC,
      winSeatName: winSeatName ?? this.winSeatName,
      winnerSet: winnerSet ?? this.winnerSet,
      recentWinners: recentWinners ?? this.recentWinners,
      timing: timing ?? this.timing,
      lastMessage: lastMessage ?? this.lastMessage,
      isSubmittingBet: isSubmittingBet ?? this.isSubmittingBet,
    );
  }
}

/// User bet history record for Teen Patti Lucky 3 (Three Color)
class CardGameUserBetRecord {
  final String roundNumber;
  final String seat; // 'A', 'B', 'C'
  final int coins;
  final String? winningSeat;
  final bool? isWin;
  final int payout;
  final DateTime timestamp;

  const CardGameUserBetRecord({
    required this.roundNumber,
    required this.seat,
    required this.coins,
    this.winningSeat,
    this.isWin,
    this.payout = 0,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'roundNumber': roundNumber,
        'seat': seat,
        'coins': coins,
        'winningSeat': winningSeat,
        'isWin': isWin,
        'payout': payout,
        'timestamp': timestamp.millisecondsSinceEpoch,
      };

  factory CardGameUserBetRecord.fromJson(Map<String, dynamic> json) =>
      CardGameUserBetRecord(
        roundNumber: json['roundNumber']?.toString() ?? '',
        seat: json['seat']?.toString() ?? '',
        coins: json['coins'] is num ? (json['coins'] as num).toInt() : 0,
        winningSeat: json['winningSeat']?.toString(),
        isWin: json['isWin'] as bool?,
        payout: json['payout'] is num ? (json['payout'] as num).toInt() : 0,
        timestamp: json['timestamp'] != null
            ? DateTime.fromMillisecondsSinceEpoch(json['timestamp'] as int)
            : DateTime.now(),
      );
}

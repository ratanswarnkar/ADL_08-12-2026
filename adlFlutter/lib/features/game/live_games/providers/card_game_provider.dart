import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:state_notifier/state_notifier.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/settings/providers/wallet_provider.dart';
import '../models/card_game_model.dart';
import '../services/live_game_socket_service.dart';

final cardGameProvider = StateNotifierProvider<CardGameNotifier, CardGameState>((ref) {
  final socketService = ref.read(liveGameSocketServiceProvider);
  return CardGameNotifier(ref, socketService);
});

class CardGameNotifier extends StateNotifier<CardGameState> {
  final Ref _ref;
  final LiveGameSocketService _socketService;

  CardGameNotifier(this._ref, this._socketService) : super(const CardGameState()) {
    _initSocketListeners();
  }

  void _initSocketListeners() {
    _socketService.listenCardGameEvents(
      onNewStarted: _handleNewStarted,
      onUpdate: _handleUpdate,
      onDeclare: _handleDeclare,
      onSync: _handleSync,
      onGameOver: _handleGameOver,
    );
  }

  /// Normalizes seat string / number to 'A' | 'B' | 'C'
  String? _normalizeSeatName(dynamic raw) {
    if (raw == null) return null;
    final s = raw.toString().trim().toUpperCase();
    if (s == '1' || s == 'A' || s.contains('SEAT A')) return 'A';
    if (s == '2' || s == 'B' || s.contains('SEAT B')) return 'B';
    if (s == '3' || s == 'C' || s.contains('SEAT C')) return 'C';
    return s;
  }

  /// Join Card Game room
  void joinGame() {
    _socketService.joinCardGame();
  }

  /// Leave Card Game room
  void leaveGame() {
    _socketService.leaveCardGame();
  }

  /// Place bet on Seat A, B, or C
  /// Instantly deducts coins locally from wallet for immediate real-time feedback
  Future<bool> placeBet({
    required int userId,
    required String seat, // 'A' | 'B' | 'C'
    required int coins,
    String? name,
    String? profileImage,
  }) async {
    if (!state.isBettingAllowed) {
      state = state.copyWith(lastMessage: 'Betting is closed for this round.');
      return false;
    }

    final normalizedSeat = _normalizeSeatName(seat) ?? seat.toUpperCase();

    // 1. Immediately deduct coins in-memory & locally from wallet!
    final walletController = _ref.read(walletControllerProvider.notifier);
    final deducted = await walletController.deductGold(userId, coins);
    if (!deducted) {
      state = state.copyWith(lastMessage: 'Insufficient coins to place bet.');
      return false;
    }

    state = state.copyWith(isSubmittingBet: true);

    // 2. Optimistically update local bets & pot totals for instant visual feedback
    int newMyA = state.myBetA;
    int newMyB = state.myBetB;
    int newMyC = state.myBetC;
    int newTotalA = state.totalSeatA;
    int newTotalB = state.totalSeatB;
    int newTotalC = state.totalSeatC;

    if (normalizedSeat == 'A') {
      newMyA += coins;
      newTotalA += coins;
    } else if (normalizedSeat == 'B') {
      newMyB += coins;
      newTotalB += coins;
    } else if (normalizedSeat == 'C') {
      newMyC += coins;
      newTotalC += coins;
    }

    state = state.copyWith(
      myBetA: newMyA,
      myBetB: newMyB,
      myBetC: newMyC,
      totalSeatA: newTotalA,
      totalSeatB: newTotalB,
      totalSeatC: newTotalC,
      isSubmittingBet: false,
    );

    // 3. Emit socket event to backend with round number
    _socketService.applyCardGameSeat(
      userId: userId,
      seat: normalizedSeat,
      coins: coins,
      gameSrNumber: state.roundNumber,
      name: name,
      profileImage: profileImage,
    );

    return true;
  }

  void _handleNewStarted(Map<String, dynamic> data) {
    final gameHistory = data['gameHistory'] as Map<dynamic, dynamic>?;
    final cardDetails = gameHistory?['cardGameDetails'] as Map<dynamic, dynamic>?;

    // Capture winner from previous round if present in gameHistory
    final prevWinRaw = gameHistory?['winnerSeat'] ??
        gameHistory?['winSeatName'] ??
        gameHistory?['winner_seat'] ??
        data['winSeatName'] ??
        data['winnerSeat'];
    final prevWinner = _normalizeSeatName(prevWinRaw);
    final updatedWinners = (prevWinner != null &&
            (state.recentWinners.isEmpty || state.recentWinners.first != prevWinner))
        ? [prevWinner, ...state.recentWinners].take(20).toList()
        : state.recentWinners;

    state = CardGameState(
      roundNumber: data['gameSrNumber']?.toString() ?? '',
      gameStatus: 'open',
      totalSeatA: cardDetails?['totalSeatACoins'] is num ? (cardDetails!['totalSeatACoins'] as num).toInt() : 0,
      totalSeatB: cardDetails?['totalSeatBCoins'] is num ? (cardDetails!['totalSeatBCoins'] as num).toInt() : 0,
      totalSeatC: cardDetails?['totalSeatCCoins'] is num ? (cardDetails!['totalSeatCCoins'] as num).toInt() : 0,
      myBetA: 0,
      myBetB: 0,
      myBetC: 0,
      winSeatName: null,
      winnerSet: const [],
      recentWinners: updatedWinners,
      timing: CardGameTiming.fromJson(data),
      lastMessage: data['msg']?.toString(),
    );

    // Refresh wallet for fresh round
    _ref.read(localUserProvider.future).then((user) {
      if (user != null) {
        _ref.read(walletControllerProvider.notifier).bootstrap(user.id, forceRefresh: true);
      }
    });
  }

  void _handleUpdate(Map<String, dynamic> data) {
    final gameHistory = data['gameHistory'] as Map<dynamic, dynamic>?;
    final cardDetails = gameHistory?['cardGameDetails'] as Map<dynamic, dynamic>?;

    state = state.copyWith(
      roundNumber: data['gameSrNumber']?.toString() ?? state.roundNumber,
      totalSeatA: cardDetails?['totalSeatACoins'] is num ? (cardDetails!['totalSeatACoins'] as num).toInt() : state.totalSeatA,
      totalSeatB: cardDetails?['totalSeatBCoins'] is num ? (cardDetails!['totalSeatBCoins'] as num).toInt() : state.totalSeatB,
      totalSeatC: cardDetails?['totalSeatCCoins'] is num ? (cardDetails!['totalSeatCCoins'] as num).toInt() : state.totalSeatC,
      timing: data['serverTime'] != null ? CardGameTiming.fromJson(data) : state.timing,
      lastMessage: data['msg']?.toString(),
    );
  }

  void _handleDeclare(Map<String, dynamic> data) {
    final rawWinSeat = data['winSeatName'] ?? data['winnerSeat'] ?? data['gameHistory']?['winnerSeat'];
    final normalizedWin = _normalizeSeatName(rawWinSeat);

    final rawWinnerSet = data['winnerSet'] as List<dynamic>? ?? [];
    final List<CardWinnerHand> winnerSet = [];

    for (int i = 0; i < rawWinnerSet.length; i++) {
      final item = rawWinnerSet[i];
      if (item is Map) {
        final seatLetter = i == 0 ? 'A' : (i == 1 ? 'B' : 'C');
        final rawCards = (item['cards'] as List<dynamic>?)?.map((c) => c.toString()).toList() ?? [];
        final rankStr = item['rank']?.toString() ?? item['desc']?.toString() ?? item['type']?.toString() ?? '';
        final isWin = item['isWinner'] == true || normalizedWin == seatLetter;

        winnerSet.add(CardWinnerHand(
          name: 'Seat $seatLetter',
          cards: rawCards,
          rank: rankStr,
          isWinner: isWin,
        ));
      }
    }

    final newWinners = [
      if (normalizedWin != null) normalizedWin,
      ...state.recentWinners,
    ].take(20).toList();

    state = state.copyWith(
      gameStatus: 'closed',
      winSeatName: normalizedWin,
      winnerSet: winnerSet,
      recentWinners: newWinners,
      timing: data['serverTime'] != null ? CardGameTiming.fromJson(data) : state.timing,
      lastMessage: data['msg']?.toString(),
    );

    // If local user bet on the winning seat, instantly credit coins to wallet in real time!
    if (normalizedWin != null) {
      int myWinBet = 0;
      if (normalizedWin == 'A') myWinBet = state.myBetA;
      if (normalizedWin == 'B') myWinBet = state.myBetB;
      if (normalizedWin == 'C') myWinBet = state.myBetC;

      if (myWinBet > 0) {
        final winPayout = (myWinBet * 2.7).round();
        _ref.read(localUserProvider.future).then((user) {
          if (user != null) {
            _ref.read(walletControllerProvider.notifier).addGold(user.id, winPayout);
            Future.delayed(const Duration(seconds: 2), () {
              _ref.read(walletControllerProvider.notifier).bootstrap(user.id, forceRefresh: true);
            });
          }
        });
      } else {
        // Sync wallet after round settlement
        _ref.read(localUserProvider.future).then((user) {
          if (user != null) {
            Future.delayed(const Duration(seconds: 2), () {
              _ref.read(walletControllerProvider.notifier).bootstrap(user.id, forceRefresh: true);
            });
          }
        });
      }
    }
  }

  void _handleSync(Map<String, dynamic> data) {
    final gameHistory = data['gameHistory'] as Map<dynamic, dynamic>?;
    final cardDetails = gameHistory?['cardGameDetails'] as Map<dynamic, dynamic>?;

    final rawWinSeat = data['winSeatName'] ?? data['winnerSeat'] ?? data['gameHistory']?['winnerSeat'];
    final normalizedWin = _normalizeSeatName(rawWinSeat);

    final rawWinnerSet = data['winnerSet'] as List<dynamic>? ?? [];
    final List<CardWinnerHand> winnerSet = [];

    for (int i = 0; i < rawWinnerSet.length; i++) {
      final item = rawWinnerSet[i];
      if (item is Map) {
        final seatLetter = i == 0 ? 'A' : (i == 1 ? 'B' : 'C');
        final rawCards = (item['cards'] as List<dynamic>?)?.map((c) => c.toString()).toList() ?? [];
        final rankStr = item['rank']?.toString() ?? item['desc']?.toString() ?? item['type']?.toString() ?? '';
        final isWin = item['isWinner'] == true || normalizedWin == seatLetter;

        winnerSet.add(CardWinnerHand(
          name: 'Seat $seatLetter',
          cards: rawCards,
          rank: rankStr,
          isWinner: isWin,
        ));
      }
    }

    final rawHistory = data['history'] ?? data['lastTenGame'] ?? data['recentWinners'] ?? data['gameHistory']?['history'];
    final List<String> parsedWinners = [];
    if (rawHistory is List) {
      for (final item in rawHistory) {
        if (item is Map) {
          final s = item['winnerSeat'] ?? item['winSeatName'] ?? item['winner_seat'] ?? item['winner'];
          final norm = _normalizeSeatName(s);
          if (norm != null) parsedWinners.add(norm);
        } else if (item != null) {
          final norm = _normalizeSeatName(item);
          if (norm != null) parsedWinners.add(norm);
        }
      }
    }

    state = state.copyWith(
      roundNumber: data['gameSrNumber']?.toString() ?? state.roundNumber,
      gameStatus: data['gameStatus']?.toString() ?? state.gameStatus,
      totalSeatA: cardDetails?['totalSeatACoins'] is num ? (cardDetails!['totalSeatACoins'] as num).toInt() : state.totalSeatA,
      totalSeatB: cardDetails?['totalSeatBCoins'] is num ? (cardDetails!['totalSeatBCoins'] as num).toInt() : state.totalSeatB,
      totalSeatC: cardDetails?['totalSeatCCoins'] is num ? (cardDetails!['totalSeatCCoins'] as num).toInt() : state.totalSeatC,
      winSeatName: normalizedWin ?? state.winSeatName,
      winnerSet: winnerSet.isNotEmpty ? winnerSet : state.winnerSet,
      recentWinners: parsedWinners.isNotEmpty ? parsedWinners : state.recentWinners,
      timing: data['serverTime'] != null ? CardGameTiming.fromJson(data) : state.timing,
    );
  }

  void _handleGameOver(Map<String, dynamic> data) {
    final rawWinSeat = data['winSeatName'] ?? data['winnerSeat'] ?? data['gameHistory']?['winnerSeat'];
    final normalizedWin = _normalizeSeatName(rawWinSeat);

    final newWinners = normalizedWin != null && (state.recentWinners.isEmpty || state.recentWinners.first != normalizedWin)
        ? [normalizedWin, ...state.recentWinners].take(20).toList()
        : state.recentWinners;

    state = state.copyWith(
      gameStatus: 'closed',
      winSeatName: normalizedWin ?? state.winSeatName,
      recentWinners: newWinners,
      timing: data['serverTime'] != null ? CardGameTiming.fromJson(data) : state.timing,
      lastMessage: data['msg']?.toString(),
    );
  }

  @override
  void dispose() {
    _socketService.offCardGameEvents();
    super.dispose();
  }
}

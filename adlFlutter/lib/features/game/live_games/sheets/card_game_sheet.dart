import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/routes/route_name.dart';
import '../../../profile/providers/local_user_provider.dart';
import '../../../settings/providers/wallet_provider.dart';
import '../models/card_game_model.dart';
import '../providers/card_game_provider.dart';
import '../services/live_game_api_service.dart';
import '../widgets/playing_card_widget.dart';
import '../widgets/win_celebration_dialog.dart';
import '../widgets/loss_notice_dialog.dart';
import '../widgets/casino_countdown_timer.dart';

/// Opens the Teen Patti Lucky 3 casino table directly inside a sleek bottom sheet modal
Future<void> showCardGameSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.65),
    builder: (ctx) => const CardGameSheet(),
  );
}

class CardGameSheet extends ConsumerStatefulWidget {
  const CardGameSheet({super.key});

  @override
  ConsumerState<CardGameSheet> createState() => _CardGameSheetState();
}

class _CardGameSheetState extends ConsumerState<CardGameSheet> {
  int _selectedChip = 500;
  List<String> _historyList = [
    'B', 'C', 'B', 'A', 'B', 'B', 'C', 'B', 'B', 'C', 'A', 'B', 'B', 'C', 'A', 'B'
  ];
  List<CardGameUserBetRecord> _myBets = [];
  Timer? _countdownTicker;
  String? _lastCelebratedRound;
  CardGameNotifier? _cardGameNotifier;
  WalletController? _walletController;
  LiveGameApiService? _apiService;

  // 5 Casino chips matching assets in assets/game/three_color/: 100, 500, 1K, 10K, 100K
  static const List<_ChipInfo> _chips = [
    _ChipInfo(
      value: 100,
      label: '100',
      imageAsset: 'assets/game/three_color/100.png',
      glowColor: Color(0xFF00B0FF),
    ),
    _ChipInfo(
      value: 500,
      label: '500',
      imageAsset: 'assets/game/three_color/500.png',
      glowColor: Color(0xFFE53935),
    ),
    _ChipInfo(
      value: 1000,
      label: '1K',
      imageAsset: 'assets/game/three_color/1K.png',
      glowColor: Color(0xFFE040FB),
    ),
    _ChipInfo(
      value: 10000,
      label: '10K',
      imageAsset: 'assets/game/three_color/10K.png',
      glowColor: Color(0xFF880E4F),
    ),
    _ChipInfo(
      value: 100000,
      label: '100K',
      imageAsset: 'assets/game/three_color/100K.png',
      glowColor: Color(0xFFFFD700),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _cardGameNotifier = ref.read(cardGameProvider.notifier);
    _walletController = ref.read(walletControllerProvider.notifier);
    _apiService = ref.read(liveGameApiServiceProvider);

    _loadSavedData();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      _cardGameNotifier?.joinGame();

      final user = await ref.read(localUserProvider.future);
      if (!mounted || user == null) return;
      _walletController?.bootstrap(user.id, forceRefresh: true);

      _fetchHistory();
    });

    _countdownTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _countdownTicker?.cancel();
    _cardGameNotifier?.leaveGame();
    super.dispose();
  }

  Future<void> _loadSavedData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // 1. Load recent winning seats
      final savedHistory = prefs.getStringList('three_color_recent_winners_v2');
      if (savedHistory != null && savedHistory.isNotEmpty && mounted) {
        setState(() {
          _historyList = savedHistory;
        });
      }

      // 2. Load user's bet history
      final rawBetsJson = prefs.getString('three_color_my_bets_v2');
      if (rawBetsJson != null && mounted) {
        final decoded = jsonDecode(rawBetsJson) as List<dynamic>?;
        if (decoded != null) {
          final list = decoded
              .map((e) => CardGameUserBetRecord.fromJson(
                  Map<String, dynamic>.from(e as Map)))
              .toList();
          setState(() {
            _myBets = list;
          });
        }
      }
    } catch (_) {}
  }

  Future<void> _saveHistoryToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('three_color_recent_winners_v2', _historyList);
    } catch (_) {}
  }

  Future<void> _saveMyBetsToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(_myBets.map((b) => b.toJson()).toList());
      await prefs.setString('three_color_my_bets_v2', encoded);
    } catch (_) {}
  }

  Future<void> _fetchHistory() async {
    try {
      // 1. Sync from provider's tracked winners
      final provWinners = ref.read(cardGameProvider).recentWinners;
      if (provWinners.isNotEmpty && mounted) {
        setState(() {
          _historyList = List<String>.from(provWinners);
        });
        _saveHistoryToStorage();
      }

      // 2. Fetch from API with graceful fallbacks
      if (!mounted || _apiService == null) return;
      final res = await _apiService!.getCardGameLastTen();
      if (!mounted) return;
      if (res.isSuccess && res.data != null) {
        final list = (res.data!['history'] ??
                res.data!['lastTenGame'] ??
                res.data!['data'] ??
                res.data!['games']) as List<dynamic>? ??
            [];
        final items = list
            .map((e) {
              if (e is Map) {
                final s = e['winner_seat'] ??
                    e['winnerSeat'] ??
                    e['winSeatName'] ??
                    e['seat'] ??
                    e['winner'];
                return s?.toString().toUpperCase() ?? '';
              }
              return e?.toString().toUpperCase() ?? '';
            })
            .where((s) => s == 'A' || s == 'B' || s == 'C')
            .toList();
        if (mounted && items.isNotEmpty) {
          setState(() {
            _historyList = items;
          });
          _saveHistoryToStorage();
        }
      }
    } catch (_) {}
  }

  void _onSeatTapped(String seat) async {
    final gameState = ref.read(cardGameProvider);

    if (!gameState.isBettingAllowed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Betting is closed for this round. Please wait for the next game!',
          ),
          duration: Duration(seconds: 1),
          backgroundColor: Color(0xFFC2185B),
        ),
      );
      return;
    }

    final user = await ref.read(localUserProvider.future);
    if (user == null) return;

    final wallet = ref.read(walletProvider);
    final currentGold = wallet?.gold ?? 0;

    if (currentGold < _selectedChip) {
      _showInsufficientGoldsDialog();
      return;
    }

    final roundNum = gameState.roundNumber.isNotEmpty
        ? gameState.roundNumber
        : '#${DateTime.now().millisecondsSinceEpoch % 10000}';

    final success = await ref
        .read(cardGameProvider.notifier)
        .placeBet(
          userId: user.id,
          seat: seat,
          coins: _selectedChip,
          name: user.name,
          profileImage: user.avatarUrl,
        );

    if (success && mounted) {
      // Record bet in user's history
      final record = CardGameUserBetRecord(
        roundNumber: roundNum,
        seat: seat.toUpperCase(),
        coins: _selectedChip,
        timestamp: DateTime.now(),
      );
      setState(() {
        _myBets.insert(0, record);
        if (_myBets.length > 30) _myBets.removeLast();
      });
      _saveMyBetsToStorage();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Placed $_selectedChip on Seat $seat!'),
          duration: const Duration(milliseconds: 800),
          backgroundColor: const Color(0xFF00C853),
        ),
      );
    }
  }

  void _checkAndShowWinCelebration(CardGameState gameState) {
    if (gameState.winSeatName == null || gameState.roundNumber.isEmpty) return;
    if (_lastCelebratedRound == gameState.roundNumber) return;
    _lastCelebratedRound = gameState.roundNumber;

    final winningSeat = gameState.winSeatName!.toUpperCase();

    // Dynamically insert winner into history
    if (_historyList.isEmpty || _historyList.first != winningSeat) {
      _historyList.insert(0, winningSeat);
      if (_historyList.length > 25) _historyList.removeLast();
      _saveHistoryToStorage();
    }

    // Update pending bet records for this round
    bool betUpdated = false;
    for (int i = 0; i < _myBets.length; i++) {
      if (_myBets[i].winningSeat == null &&
          (_myBets[i].roundNumber == gameState.roundNumber ||
              _myBets[i].timestamp.isAfter(
                  DateTime.now().subtract(const Duration(minutes: 2))))) {
        final won = _myBets[i].seat.toUpperCase() == winningSeat;
        _myBets[i] = CardGameUserBetRecord(
          roundNumber: _myBets[i].roundNumber,
          seat: _myBets[i].seat,
          coins: _myBets[i].coins,
          winningSeat: winningSeat,
          isWin: won,
          payout: won ? (_myBets[i].coins * 2.7).round() : 0,
          timestamp: _myBets[i].timestamp,
        );
        betUpdated = true;
      }
    }
    if (betUpdated) {
      _saveMyBetsToStorage();
    }

    int myWinningBet = 0;
    if (winningSeat == 'A') myWinningBet = gameState.myBetA;
    if (winningSeat == 'B') myWinningBet = gameState.myBetB;
    if (winningSeat == 'C') myWinningBet = gameState.myBetC;

    final totalMyBet = gameState.myBetA + gameState.myBetB + gameState.myBetC;

    if (myWinningBet > 0) {
      final winAmount = (myWinningBet * 2.7).round();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          WinCelebrationDialog.show(
            context,
            winAmount: winAmount,
            gameName: 'Seat $winningSeat',
          );
        }
      });
    } else if (totalMyBet > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          LossNoticeDialog.show(
            context,
            lossAmount: totalMyBet,
            gameName: 'Three Colour',
            winningSeat: 'Seat $winningSeat',
          );
        }
      });
    }
  }

  void _showInsufficientGoldsDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E163B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Insufficient Coins',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
        ),
        content: const Text(
          'You do not have enough coins to place this bet. Would you like to recharge?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.white54),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFD700),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              context.push(RoutePath.diamondGoldScreen, extra: 0);
            },
            child: const Text(
              'Recharge',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showRulesDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF13172E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.menu_book_rounded, color: Color(0xFFFFD700)),
            SizedBox(width: 8),
            Text(
              'Teen Patti Rules',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '1) At the start of each round White,Red and Blue will each be dealt a hand of 3 cards.Round lenth:30 seconds. The holder of the biggest hand is the winner.',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              SizedBox(height: 8),
              Text(
                ' 2) the game will start and you cand make you chaal.You can send is increments of 100 beans,500 beans 1k beans,and 10k of beans or 100k beans,',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              SizedBox(height: 8),
              Text(
                '3) At the end of the game, the hands of White,Red and Blue will all the shown. If you have gifted the owener of biggest hand, you will win a reward of 2.9 x you total chaal.',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              SizedBox(height: 8),
              Text(
                '4) Hand Rankings(Biggest hand to Smaller): Trail > Pure Sequence>Colour>Sequence>Pair>High Cards',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              SizedBox(height: 8),
              Text(
                '5) What happens if there are two or more same hands at the starting from bigger face value wins.',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),

              SizedBox(height: 8),
              Text(
                ' 6) What happens if 2 are two or more hand AND value. Winner decides by suit (Order:Spades>Hearts>Clubs>Diamonds)',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFD700),
            ),
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'GOT IT',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showHistoryDialog() {
    final history = _historyList.isNotEmpty
        ? _historyList
        : [
            'B', 'C', 'B', 'A', 'B', 'B', 'C', 'B', 'B', 'C', 'A', 'B', 'B', 'C', 'A', 'B'
          ];

    int selectedTab = 0; // 0 = Road Map (Screenshot UI), 1 = My Bets History

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          backgroundColor: const Color(0xFF0C1919),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: Color(0xFF1B3535), width: 1.2),
          ),
          insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 32),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Container(
              color: const Color(0xFF0C1919),
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.76,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ── Top Bar with Tab Pill & Close Icon ──
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 12, 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Tabs selector
                        Container(
                          height: 32,
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF060E0E),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.white12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              GestureDetector(
                                onTap: () => setDialogState(() => selectedTab = 0),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14),
                                  decoration: BoxDecoration(
                                    color: selectedTab == 0
                                        ? const Color(0xFFDE3480)
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: const Center(
                                    child: Text(
                                      'Road Map',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              // GestureDetector(
                              //   onTap: () => setDialogState(() => selectedTab = 1),
                              //   child: Container(
                              //     padding: const EdgeInsets.symmetric(horizontal: 14),
                              //     decoration: BoxDecoration(
                              //       color: selectedTab == 1
                              //           ? const Color(0xFFDE3480)
                              //           : Colors.transparent,
                              //       borderRadius: BorderRadius.circular(14),
                              //     ),
                              //     child: Center(
                              //       child: Text(
                              //         'My Bets (${_myBets.length})',
                              //         style: const TextStyle(
                              //           color: Colors.white,
                              //           fontWeight: FontWeight.bold,
                              //           fontSize: 11,
                              //         ),
                              //       ),
                              //     ),
                              //   ),
                              // ),
                            ],
                          ),
                        ),

                        // Close Button
                        GestureDetector(
                          onTap: () => Navigator.pop(ctx),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white10,
                            ),
                            child: const Icon(
                              Icons.close_rounded,
                              color: Colors.white70,
                              size: 18,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Divider(color: Colors.white10, height: 1),

                  if (selectedTab == 0) ...[
                    // ──────────────────────────────────────────────
                    // TAB 0: ROAD MAP (EXACT SCREENSHOT UI)
                    // ──────────────────────────────────────────────
                    const SizedBox(height: 14),

                    // 1. Pinned 3 Throne Chairs Header
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          _buildRoadMapChairHeader(
                            chairAsset: 'assets/game/three_color/white_chair.png',
                            label: 'White',
                          ),
                          _buildRoadMapChairHeader(
                            chairAsset: 'assets/game/three_color/red_chair.png',
                            label: 'Red',
                          ),
                          _buildRoadMapChairHeader(
                            chairAsset: 'assets/game/three_color/blue_chair.png',
                            label: 'Blue',
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),
                    const Divider(color: Colors.white10, height: 1),

                    // 2. Scrollable Rows of [Lose] [Win] [Lose] Badges
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        itemCount: history.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 14),
                        itemBuilder: (context, idx) {
                          final winSeat = history[idx].toUpperCase();
                          return Row(
                            children: [
                              _buildRoadMapBadge(isWin: winSeat == 'A'),
                              _buildRoadMapBadge(isWin: winSeat == 'B'),
                              _buildRoadMapBadge(isWin: winSeat == 'C'),
                            ],
                          );
                        },
                      ),
                    ),
                  ] else ...[
                    // ──────────────────────────────────────────────
                    // TAB 1: MY BETS HISTORY
                    // ──────────────────────────────────────────────
                    Expanded(
                      child: _myBets.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: const Color(0xFFDE3480).withValues(alpha: 0.15),
                                      ),
                                      child: const Icon(
                                        Icons.receipt_long_rounded,
                                        color: Color(0xFFDE3480),
                                        size: 34,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    const Text(
                                      'No Bets Placed Yet',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    const Text(
                                      'Tap any chair (White, Red, or Blue) to place your bets. Your round outcomes and payouts will show here!',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Colors.white54,
                                        fontSize: 11,
                                        height: 1.3,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              itemCount: _myBets.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 8),
                              itemBuilder: (context, idx) {
                                final bet = _myBets[idx];
                                final seat = bet.seat.toUpperCase();
                                Color seatColor = Colors.white;
                                String chairAsset = 'assets/game/three_color/white_chair.png';
                                if (seat == 'B') {
                                  seatColor = const Color(0xFFE53935);
                                  chairAsset = 'assets/game/three_color/red_chair.png';
                                } else if (seat == 'C') {
                                  seatColor = const Color(0xFF00B0FF);
                                  chairAsset = 'assets/game/three_color/blue_chair.png';
                                }

                                final isPending = bet.winningSeat == null;
                                final isWin = bet.isWin == true;

                                return Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF0E1E1E),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isPending
                                          ? const Color(0xFFFFD700).withValues(alpha: 0.4)
                                          : (isWin
                                              ? const Color(0xFF00E676).withValues(alpha: 0.5)
                                              : Colors.white10),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Image.asset(chairAsset, width: 26, height: 26, fit: BoxFit.contain),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Text(
                                                  'Seat $seat',
                                                  style: TextStyle(
                                                    color: seatColor,
                                                    fontWeight: FontWeight.w900,
                                                    fontSize: 13,
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Text(
                                                  'Bet: ${bet.coins}',
                                                  style: const TextStyle(
                                                    color: Color(0xFFFFD700),
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              'Round ${bet.roundNumber.isNotEmpty ? bet.roundNumber : "#"} • ${_formatBetTime(bet.timestamp)}',
                                              style: const TextStyle(
                                                color: Colors.white38,
                                                fontSize: 10,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (isPending)
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFFFD700).withValues(alpha: 0.15),
                                            borderRadius: BorderRadius.circular(6),
                                            border: Border.all(color: const Color(0xFFFFD700), width: 0.8),
                                          ),
                                          child: const Text(
                                            'IN PLAY',
                                            style: TextStyle(
                                              color: Color(0xFFFFD700),
                                              fontSize: 9,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                        )
                                      else if (isWin)
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            gradient: const LinearGradient(
                                              colors: [Color(0xFF00E676), Color(0xFF00B0FF)],
                                            ),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            '+${bet.payout}',
                                            style: const TextStyle(
                                              color: Colors.black,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                        )
                                      else
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFE53935).withValues(alpha: 0.2),
                                            borderRadius: BorderRadius.circular(6),
                                            border: Border.all(color: const Color(0xFFE53935), width: 0.8),
                                          ),
                                          child: const Text(
                                            'LOST',
                                            style: TextStyle(
                                              color: Color(0xFFFF5252),
                                              fontSize: 9,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoadMapChairHeader({
    required String chairAsset,
    required String label,
  }) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            chairAsset,
            height: 56,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoadMapBadge({required bool isWin}) {
    return Expanded(
      child: Center(
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isWin ? const Color(0xFFDE3480) : Colors.white,
            boxShadow: isWin
                ? [
                    BoxShadow(
                      color: const Color(0xFFDE3480).withValues(alpha: 0.4),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.25),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
          ),
          child: Center(
            child: Text(
              isWin ? 'Win' : 'Lose',
              style: TextStyle(
                color: isWin ? Colors.white : const Color(0xFFC2185B),
                fontSize: 13,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ),
      ),
    );
  }

  static String _formatBetTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(cardGameProvider);
    final wallet = ref.watch(walletProvider);
    final goldsBalance = wallet?.gold ?? 0;

    _checkAndShowWinCelebration(gameState);

    final remainingSec = gameState.timing?.remainingBetSeconds ?? 0;
    final isBettingOpen = gameState.isBettingAllowed;
    final winSeat = gameState.winSeatName?.toUpperCase();

    // Map winnerSet hands
    CardWinnerHand? handA;
    CardWinnerHand? handB;
    CardWinnerHand? handC;
    for (final h in gameState.winnerSet) {
      final name = h.name.toUpperCase();
      if (name.contains('A')) handA = h;
      if (name.contains('B')) handB = h;
      if (name.contains('C')) handC = h;
    }

    final sheetHeight = MediaQuery.of(context).size.height * 0.46;

    return Container(
      height: sheetHeight,
      decoration: const BoxDecoration(
        color: Color(0xFF070B18),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black87,
            blurRadius: 20,
            spreadRadius: 5,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // ── Casino Stage 3D Background with Subtle Stars Overlay ──
          Positioned.fill(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/game/three_color/casino_stage.png',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      decoration: const BoxDecoration(
                        gradient: RadialGradient(
                          center: Alignment.center,
                          radius: 1.2,
                          colors: [Color(0xFF0F1535), Color(0xFF050711)],
                        ),
                      ),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          const Color(0xFF070B18).withValues(alpha: 0.60),
                          const Color(0xFF070B18).withValues(alpha: 0.82),
                        ],
                      ),
                    ),
                  ),
                  CustomPaint(painter: _StarSkyPainter()),
                ],
              ),
            ),
          ),

          // ── Main UI Content ──
          SafeArea(
            top: false,
            child: Column(
              children: [
                // 1. Top Bar: Bean Balance on Left, Green '+' on Right
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Balance Pill
                      Row(
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [Color(0xFFFFB300), Color(0xFFFF6F00)],
                              ),
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.monetization_on_rounded,
                                color: Colors.white,
                                size: 14,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            goldsBalance.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                      // Green '+' button & close
                      Row(
                        children: [
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => context.push(
                              RoutePath.diamondGoldScreen,
                              extra: 0,
                            ),
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(0xFF00E676),
                                boxShadow: [
                                  BoxShadow(
                                    color: Color(0x6600E676),
                                    blurRadius: 6,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.add,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              if (mounted && Navigator.canPop(context)) {
                                Navigator.pop(context);
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              child: const Icon(
                                Icons.close_rounded,
                                color: Colors.white54,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 6),

                // 2. The 3 Groups of Playing Cards (9 Cards total: Seat A, Seat B, Seat C)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildCardsGroup(handA, winSeat == 'A', isBettingOpen),
                      _buildCardsGroup(handB, winSeat == 'B', isBettingOpen),
                      _buildCardsGroup(handC, winSeat == 'C', isBettingOpen),
                    ],
                  ),
                ),

                const SizedBox(height: 6),

                // 3. Pressable Chairs Area (Triangle Throne Formation with Winged Pot Banners)
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final totalW = constraints.maxWidth;
                      final totalH = constraints.maxHeight;

                      const chairW = 88.0;

                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          // ── Animated Casino Star Countdown Timer (Center top, above Red throne) ──
                          Positioned(
                            top: -15,
                            left: 0,
                            right: 0,
                            child: Center(
                              child: CasinoCountdownTimer(
                                remainingSec: remainingSec,
                                isBettingOpen: isBettingOpen,
                                totalSec: gameState.timing != null
                                    ? math.max(
                                        1,
                                        ((gameState.timing!.bettingEndsAt -
                                                    gameState.timing!.roundStartedAt) /
                                                1000)
                                            .round(),
                                      )
                                    : 30,
                              ),
                            ),
                          ),

                          // ── Seat A: White & Gold Throne (Left) ──
                          Positioned(
                            left: 12,
                            top: 8,
                            width: chairW,
                            child: _buildPressableThrone(
                              seatName: 'A',
                              imageAsset:
                                  'assets/game/three_color/white_chair.png',
                              fallbackAsset:
                                  'assets/images/home_section/seat_chair_white.jpg',
                              totalPot: gameState.totalSeatA,
                              myBet: gameState.myBetA,
                              isWinner: winSeat == 'A',
                              accentColor: Colors.white,
                            ),
                          ),

                          // ── Seat C: Blue & Gold Throne (Right) ──
                          Positioned(
                            right: 12,
                            top: 8,
                            width: chairW,
                            child: _buildPressableThrone(
                              seatName: 'C',
                              imageAsset:
                                  'assets/game/three_color/blue_chair.png',
                              fallbackAsset:
                                  'assets/images/home_section/seat_chair_blue.jpg',
                              totalPot: gameState.totalSeatC,
                              myBet: gameState.myBetC,
                              isWinner: winSeat == 'C',
                              accentColor: const Color(0xFF00B0FF),
                            ),
                          ),

                          // ── Seat B: Red & Gold Throne (Center, shifted lower) ──
                          Positioned(
                            left: (totalW - chairW) / 2,
                            top: totalH > 150 ? 36 : 20,
                            width: chairW,
                            child: _buildPressableThrone(
                              seatName: 'B',
                              imageAsset:
                                  'assets/game/three_color/red_chair.png',
                              fallbackAsset:
                                  'assets/images/home_section/seat_chair_red.jpg',
                              totalPot: gameState.totalSeatB,
                              myBet: gameState.myBetB,
                              isWinner: winSeat == 'B',
                              accentColor: const Color(0xFFE53935),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),

                // 4. Bottom Row: Mascot (Casino Queen Aces) + 5 3D Chips + Rules & Crown
                Padding(
                  padding: const EdgeInsets.fromLTRB(0, 0, 0, 0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // Mascot Queen holding 3 Aces on bottom-left
                      Image.asset(
                        'assets/game/three_color/casino_queen_aces.png',
                        width: 60,
                        height: 85,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => Image.asset(
                          'assets/images/home_section/dealer_harlequin.jpg',
                          width: 48,
                          height: 58,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              const SizedBox(width: 44),
                        ),
                      ),
                      const SizedBox(width: 6),

                      // 5 Chips Row (3D casino chip assets)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: _chips.map((chip) {
                              final isSelected = chip.value == _selectedChip;
                              return GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () =>
                                    setState(() => _selectedChip = chip.value),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  transform: isSelected
                                      ? Matrix4.translationValues(0, -12, 0) *
                                            Matrix4.diagonal3Values(
                                              1.18,
                                              1.18,
                                              1.0,
                                            )
                                      : Matrix4.identity(),
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    boxShadow: isSelected
                                        ? [
                                            BoxShadow(
                                              color: chip.glowColor.withValues(
                                                alpha: 0.85,
                                              ),
                                              blurRadius: 10,
                                              spreadRadius: 2,
                                            ),
                                            const BoxShadow(
                                              color: Color(0xFFFFD700),
                                              blurRadius: 5,
                                              spreadRadius: 1,
                                            ),
                                          ]
                                        : [
                                            BoxShadow(
                                              color: Colors.black.withValues(
                                                alpha: 0.45,
                                              ),
                                              blurRadius: 4,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                  ),
                                  child: Image.asset(
                                    chip.imageAsset,
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, __, ___) => Container(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: chip.glowColor,
                                        border: Border.all(
                                          color: isSelected
                                              ? Colors.white
                                              : Colors.white70,
                                          width: isSelected ? 2.2 : 1.2,
                                        ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          chip.label,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w900,
                                            fontSize: 10,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),

                      const SizedBox(width: 6),

                      // Rules Book Icon
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: _showRulesDialog,
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          child: const Icon(
                            Icons.menu_book_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),

                      // Crown History Button
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: _showHistoryDialog,
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFF1E2235),
                            border: Border.all(color: Colors.white24, width: 1),
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.workspace_premium_rounded,
                              color: Color(0xFFFFD700),
                              size: 18,
                            ),
                          ),
                        ),
                      ),
                    
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Builds a group of 3 playing cards for one seat (Seat A, B, or C)
  Widget _buildCardsGroup(
    CardWinnerHand? hand,
    bool isWinner,
    bool isBettingOpen,
  ) {
    final hasCards = hand != null && hand.cards.isNotEmpty && !isBettingOpen;
    final card0 = hasCards && hand.cards.isNotEmpty ? hand.cards[0] : null;
    final card1 = hasCards && hand.cards.length > 1 ? hand.cards[1] : null;
    final card2 = hasCards && hand.cards.length > 2 ? hand.cards[2] : null;

    const cW = 26.0;
    const cH = 38.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: isWinner
                ? Border.all(color: const Color(0xFFFFD700), width: 1.5)
                : Border.all(
                    color: const Color.fromARGB(0, 255, 217, 0),
                    width: 1.5,
                  ),
            boxShadow: isWinner
                ? [
                    BoxShadow(
                      color: const Color(0xFFFFD700).withValues(alpha: 0.5),
                      blurRadius: 8,
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PlayingCardWidget(
                cardCode: card0,
                isFaceDown: !hasCards,
                width: cW,
                height: cH,
                flipDelay: Duration.zero,
              ),
              const SizedBox(width: 2.5),
              PlayingCardWidget(
                cardCode: card1,
                isFaceDown: !hasCards,
                width: cW,
                height: cH,
                flipDelay: const Duration(milliseconds: 90),
              ),
              const SizedBox(width: 2.5),
              PlayingCardWidget(
                cardCode: card2,
                isFaceDown: !hasCards,
                width: cW,
                height: cH,
                flipDelay: const Duration(milliseconds: 180),
              ),
            ],
          ),
        ),
        AnimatedOpacity(
          opacity: (hasCards && hand.rank.isNotEmpty) ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 250),
          child: (hasCards && hand.rank.isNotEmpty)
              ? Container(
                  margin: const EdgeInsets.only(top: 2),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: isWinner ? const Color(0xFFFFD700) : Colors.black54,
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Text(
                    hand.rank.toUpperCase(),
                    style: TextStyle(
                      color: isWinner ? Colors.black : Colors.white70,
                      fontSize: 8,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                )
              : const SizedBox(height: 14),
        ),
      ],
    );
  }

  /// Builds a pressable royal throne chair + winged pot banner for a seat
  Widget _buildPressableThrone({
    required String seatName,
    required String imageAsset,
    String? fallbackAsset,
    required int totalPot,
    required int myBet,
    required bool isWinner,
    required Color accentColor,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _onSeatTapped(seatName),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Winner Crown or Badge

          Opacity(
            opacity: isWinner ? 1 : 0, // 0.0 = transparent, 1.0 = opaque
            child: Container(
              margin: const EdgeInsets.only(bottom: 2),
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFD700), Color(0xFFFF8F00)],
                ),
                borderRadius: BorderRadius.circular(6),
                boxShadow: const [
                  BoxShadow(color: Color(0x99FFD700), blurRadius: 6),
                ],
              ),
              child: const Text(
                'WINNER',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 8,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),

          // The Royal Throne Chair Asset (Pressable Target)
          AnimatedScale(
            scale: myBet > 0 ? 1.05 : 1.0,
            duration: const Duration(milliseconds: 200),
            child: Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: isWinner
                    ? [
                        BoxShadow(
                          color: const Color(0xFFFFD700).withValues(alpha: 0.8),
                          blurRadius: 14,
                          spreadRadius: 3,
                        ),
                      ]
                    : myBet > 0
                    ? [
                        BoxShadow(
                          color: accentColor.withValues(alpha: 0.5),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ]
                    : null,
              ),
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  // Throne Chair Image
                  Positioned.fill(
                    child: Image.asset(
                      imageAsset,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => fallbackAsset != null
                          ? Image.asset(
                              fallbackAsset,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => Icon(
                                Icons.chair_rounded,
                                color: accentColor,
                                size: 42,
                              ),
                            )
                          : Icon(
                              Icons.chair_rounded,
                              color: accentColor,
                              size: 42,
                            ),
                    ),
                  ),

                  // Absolute positioned Pot Banner at bottom
                  Positioned(
                    bottom: 5.8,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        child: Text(
                          'Pot:$totalPot',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            shadows: [
                              Shadow(
                                color: Colors.black,
                                blurRadius: 3,
                                offset: Offset(0.5, 0.5),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 3),

          // Winged Banner with "Pot: X"
          // Stack(
          //   alignment: Alignment.center,
          //   children: [
          //     ClipRRect(
          //       borderRadius: BorderRadius.circular(4),
          //       child: Image.asset(
          //         'assets/images/game/three_color/seat_pot_banner.png',
          //         width: 84,
          //         height: 24,
          //         fit: BoxFit.fill,
          //         errorBuilder: (_, __, ___) => Container(
          //           width: 84,
          //           height: 24,
          //           decoration: BoxDecoration(
          //             color: const Color(0xFF1E2235),
          //             borderRadius: BorderRadius.circular(4),
          //             border: Border.all(color: const Color(0xFFFFD700)),
          //           ),
          //         ),
          //       ),
          //     ),
          //     Text(
          //       'Pot:$totalPot',
          //       style: const TextStyle(
          //         color: Colors.white,
          //         fontSize: 10,
          //         fontWeight: FontWeight.bold,
          //         shadows: [
          //           Shadow(
          //             color: Colors.black,
          //             blurRadius: 3,
          //             offset: Offset(0.5, 0.5),
          //           ),
          //         ],
          //       ),
          //     ),
          //   ],
          // ),

          // const SizedBox(height: 1),

          // User's own bet under the banner (defaults to 0)
          Text(
            '$myBet',
            style: TextStyle(
              color: myBet > 0 ? const Color(0xFFFFD700) : Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w900,
              shadows: const [
                Shadow(
                  color: Colors.black,
                  blurRadius: 3,
                  offset: Offset(0.5, 0.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChipInfo {
  final int value;
  final String label;
  final String imageAsset;
  final Color glowColor;

  const _ChipInfo({
    required this.value,
    required this.label,
    required this.imageAsset,
    required this.glowColor,
  });
}

/// Star Sky background painter for subtle sparkling celestial dots
class _StarSkyPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.6);
    final faintPaint = Paint()..color = Colors.white.withValues(alpha: 0.25);

    final stars = [
      const Offset(0.08, 0.12),
      const Offset(0.20, 0.35),
      const Offset(0.15, 0.65),
      const Offset(0.48, 0.22),
      const Offset(0.52, 0.50),
      const Offset(0.82, 0.18),
      const Offset(0.88, 0.40),
      const Offset(0.92, 0.70),
      const Offset(0.35, 0.85),
      const Offset(0.68, 0.80),
    ];

    for (final s in stars) {
      canvas.drawCircle(
        Offset(s.dx * size.width, s.dy * size.height),
        1.0,
        paint,
      );
    }

    final faintStars = [
      const Offset(0.28, 0.15),
      const Offset(0.72, 0.28),
      const Offset(0.40, 0.68),
      const Offset(0.80, 0.82),
    ];

    for (final s in faintStars) {
      canvas.drawCircle(
        Offset(s.dx * size.width, s.dy * size.height),
        0.7,
        faintPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

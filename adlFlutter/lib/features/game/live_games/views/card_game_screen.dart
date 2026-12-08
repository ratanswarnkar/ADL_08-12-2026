import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routes/route_name.dart';
import '../../../../core/utils/assets_const.dart';
import '../../../profile/providers/local_user_provider.dart';
import '../../../settings/providers/wallet_provider.dart';
import '../models/card_game_model.dart';
import '../providers/card_game_provider.dart';
import '../services/live_game_api_service.dart';
import '../widgets/game_chip_selector.dart';
import '../widgets/game_countdown_timer.dart';
import '../widgets/game_history_ribbon.dart';
import '../widgets/playing_card_widget.dart';
import '../widgets/win_celebration_dialog.dart';

class CardGameScreen extends ConsumerStatefulWidget {
  const CardGameScreen({super.key});

  @override
  ConsumerState<CardGameScreen> createState() => _CardGameScreenState();
}

class _CardGameScreenState extends ConsumerState<CardGameScreen> {
  int _selectedChip = 500;
  List<String> _historyList = [
    'B', 'A', 'C', 'B', 'B', 'A', 'C', 'A', 'B', 'C'
  ];
  Timer? _countdownTicker;
  String? _lastCelebratedRound;
  CardGameNotifier? _cardGameNotifier;
  WalletController? _walletController;
  LiveGameApiService? _apiService;

  @override
  void initState() {
    super.initState();
    _cardGameNotifier = ref.read(cardGameProvider.notifier);
    _walletController = ref.read(walletControllerProvider.notifier);
    _apiService = ref.read(liveGameApiServiceProvider);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      // 1. Join game socket room
      _cardGameNotifier?.joinGame();

      // 2. Load wallet balance
      final user = await ref.read(localUserProvider.future);
      if (!mounted || user == null) return;
      _walletController?.loadWallet(user.id);

      // 3. Fetch recent history
      _fetchHistory();
    });

    // 4. Local 1-second ticker for smooth timer rendering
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

  Future<void> _fetchHistory() async {
    try {
      final provWinners = ref.read(cardGameProvider).recentWinners;
      if (provWinners.isNotEmpty && mounted) {
        setState(() {
          _historyList = List<String>.from(provWinners);
        });
      }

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
        }
      }
    } catch (_) {}
  }

  void _onSeatTapped(String seat) async {
    final gameState = ref.read(cardGameProvider);

    if (!gameState.isBettingAllowed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Betting is closed for this round. Please wait for the next game!'),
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

    final success = await ref.read(cardGameProvider.notifier).placeBet(
          userId: user.id,
          seat: seat,
          coins: _selectedChip,
          name: user.name,
          profileImage: user.avatarUrl,
        );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Placed $_selectedChip golds on Seat $seat!'),
          duration: const Duration(milliseconds: 900),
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
    if (_historyList.isEmpty || _historyList.first != winningSeat) {
      _historyList.insert(0, winningSeat);
      if (_historyList.length > 20) _historyList.removeLast();
    }

    int myWinningBet = 0;
    if (winningSeat == 'A') myWinningBet = gameState.myBetA;
    if (winningSeat == 'B') myWinningBet = gameState.myBetB;
    if (winningSeat == 'C') myWinningBet = gameState.myBetC;

    if (myWinningBet > 0) {
      final winAmount = (myWinningBet * 2.7).round(); // ~3x minus house commission
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          WinCelebrationDialog.show(
            context,
            winAmount: winAmount,
            gameName: 'Seat $winningSeat',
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
        title: const Text('Insufficient Golds', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
        content: const Text(
          'You do not have enough golds to place this bet. Would you like to recharge?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFFD700)),
            onPressed: () {
              Navigator.pop(ctx);
              context.push(RoutePath.diamondGoldScreen, extra: 0);
            },
            child: const Text('Recharge', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900)),
          ),
        ],
      ),
    );
  }

  void _showRulesDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF191535),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Row(
          children: [
            Icon(Icons.info_outline_rounded, color: Color(0xFFFFD700)),
            SizedBox(width: 8),
            Text('Teen Patti Lucky 3 Rules', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900)),
          ],
        ),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('• Choose Seat A, Seat B, or Seat C to bet on.', style: TextStyle(color: Colors.white70, fontSize: 13)),
              SizedBox(height: 6),
              Text('• Each round lasts 37s (32s betting + 5s card reveal).', style: TextStyle(color: Colors.white70, fontSize: 13)),
              SizedBox(height: 6),
              Text('• Standard Teen Patti Hand Ranking:', style: TextStyle(color: Color(0xFFFFD700), fontSize: 13, fontWeight: FontWeight.w800)),
              Padding(
                padding: EdgeInsets.only(left: 8, top: 4),
                child: Text('1. Trio / Trail (AAA > KKK...)\n2. Pure Sequence (AKQ > KQJ...)\n3. Sequence / Normal Run\n4. Color / Flush\n5. Pair\n6. High Card', style: TextStyle(color: Colors.white70, fontSize: 12)),
              ),
              SizedBox(height: 6),
              Text('• Winning seat pays ~3.0x return (minus 10% platform commission).', style: TextStyle(color: Colors.white70, fontSize: 13)),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFFD700)),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('GOT IT', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900)),
          ),
        ],
      ),
    );
  }

  void _showRoadMapHistoryDialog() {
    final history = _historyList.isNotEmpty
        ? _historyList
        : [
            'B', 'C', 'B', 'A', 'B', 'B', 'C', 'B', 'B', 'C', 'A', 'B', 'B', 'C', 'A', 'B'
          ];

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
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
                // Top Bar with Close Icon
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 12, 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.workspace_premium_rounded,
                            color: Color(0xFFFFD700),
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'History',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(ctx),
                        child: Container(
                          padding: const EdgeInsets.all(5),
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
                const SizedBox(height: 14),

                // 3 Pinned Chairs Header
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

                // Scrollable Rows of [Lose] [Win] [Lose] Badges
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
              ],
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

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(cardGameProvider);
    final wallet = ref.watch(walletProvider);
    final goldsBalance = wallet?.gold ?? 0;

    _checkAndShowWinCelebration(gameState);

    final remainingSec = gameState.timing?.remainingBetSeconds ?? 0;
    final isBettingOpen = gameState.isBettingAllowed;

    return Scaffold(
      backgroundColor: const Color(0xFF070B19),
      body: SafeArea(
        child: Column(
          children: [
            // ── Top Header ──
            _buildTopHeader(gameState, goldsBalance),

            // ── Recent History Ribbon ──
            if (_historyList.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _showRoadMapHistoryDialog,
                  child: GameHistoryRibbon(historyItems: _historyList),
                ),
              ),

            // ── Main Casino Felt Board ──
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: Column(
                  children: [
                    // Timer & Status Ribbon
                    _buildTimerStatusSection(remainingSec, isBettingOpen, gameState),
                    const SizedBox(height: 14),

                    // 3 Seats Container
                    _buildSeatsSection(gameState),
                    const SizedBox(height: 14),

                    // Total Pot Banner
                    _buildPotBanner(gameState),
                  ],
                ),
              ),
            ),

            // ── Bottom Fixed Chip Selector ──
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
              child: GameChipSelector(
                selectedValue: _selectedChip,
                onChipSelected: (chip) => setState(() => _selectedChip = chip),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopHeader(CardGameState gameState, int goldsBalance) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: const BoxDecoration(
        color: Color(0xFF0F142A),
        border: Border(bottom: BorderSide(color: Color(0xFF20264A), width: 1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                onPressed: () => context.pop(),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Teen Patti Lucky 3',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                  if (gameState.roundNumber.isNotEmpty)
                    Text(
                      '#${gameState.roundNumber.replaceAll('CG_', '')}',
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ],
          ),
          Row(
            children: [
              // Gold Balance Pill
              GestureDetector(
                onTap: () => context.push(RoutePath.diamondGoldScreen, extra: 0),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1D2245),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFFFD700).withValues(alpha: 0.5)),
                  ),
                  child: Row(
                    children: [
                      Image.asset(
                        Graphics.goldCoinIcon,
                        width: 16,
                        height: 16,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.monetization_on_rounded,
                          color: Color(0xFFFFD700),
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        goldsBalance.toString(),
                        style: const TextStyle(
                          color: Color(0xFFFFD700),
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: const Icon(Icons.workspace_premium_rounded, color: Color(0xFFFFD700), size: 22),
                onPressed: _showRoadMapHistoryDialog,
              ),
              const SizedBox(width: 8),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: const Icon(Icons.help_outline_rounded, color: Colors.white70, size: 22),
                onPressed: _showRulesDialog,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimerStatusSection(int remainingSec, bool isBettingOpen, CardGameState gameState) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF141A38), Color(0xFF0F142D)],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF2E3875)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isBettingOpen ? const Color(0xFF00E676) : const Color(0xFFFF1744),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    isBettingOpen ? 'BETTING OPEN' : 'REVEALING WINNER',
                    style: TextStyle(
                      color: isBettingOpen ? const Color(0xFF00E676) : const Color(0xFFFF1744),
                      fontWeight: FontWeight.w900,
                      fontSize: 13,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                isBettingOpen
                    ? 'Select chip below & tap Seat A, B, or C'
                    : 'Cards revealing! Calculating payouts...',
                style: const TextStyle(
                  color: Colors.white60,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          GameCountdownTimer(
            remainingSeconds: remainingSec,
            isBettingAllowed: isBettingOpen,
            size: 54,
          ),
        ],
      ),
    );
  }

  Widget _buildSeatsSection(CardGameState gameState) {
    final winnerSet = gameState.winnerSet;
    CardWinnerHand? handA;
    CardWinnerHand? handB;
    CardWinnerHand? handC;

    for (final h in winnerSet) {
      if (h.name.toUpperCase().contains('A')) handA = h;
      if (h.name.toUpperCase().contains('B')) handB = h;
      if (h.name.toUpperCase().contains('C')) handC = h;
    }

    final winSeat = gameState.winSeatName?.toUpperCase();

    return Column(
      children: [
        _buildSeatCard(
          seatCode: 'A',
          seatTitle: 'SEAT A',
          seatColor: const Color(0xFF2979FF),
          totalPot: gameState.totalSeatA,
          myBet: gameState.myBetA,
          hand: handA,
          isWinner: winSeat == 'A',
          isBettingOpen: gameState.isBettingAllowed,
          startIndex: 0,
        ),
        const SizedBox(height: 12),
        _buildSeatCard(
          seatCode: 'B',
          seatTitle: 'SEAT B',
          seatColor: const Color(0xFFFFAB00),
          totalPot: gameState.totalSeatB,
          myBet: gameState.myBetB,
          hand: handB,
          isWinner: winSeat == 'B',
          isBettingOpen: gameState.isBettingAllowed,
          startIndex: 3,
        ),
        const SizedBox(height: 12),
        _buildSeatCard(
          seatCode: 'C',
          seatTitle: 'SEAT C',
          seatColor: const Color(0xFFAA00FF),
          totalPot: gameState.totalSeatC,
          myBet: gameState.myBetC,
          hand: handC,
          isWinner: winSeat == 'C',
          isBettingOpen: gameState.isBettingAllowed,
          startIndex: 6,
        ),
      ],
    );
  }

  Widget _buildSeatCard({
    required String seatCode,
    required String seatTitle,
    required Color seatColor,
    required int totalPot,
    required int myBet,
    required CardWinnerHand? hand,
    required bool isWinner,
    required bool isBettingOpen,
    int startIndex = 0,
  }) {
    final cards = hand?.cards ?? [];
    final hasDealtCards = cards.isNotEmpty;

    return GestureDetector(
      onTap: () => _onSeatTapped(seatCode),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isWinner
                ? [const Color(0xFF4A3402), const Color(0xFF1E1400)]
                : [const Color(0xFF131938), const Color(0xFF0C1026)],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isWinner
                ? const Color(0xFFFFD700)
                : (myBet > 0 ? seatColor : const Color(0xFF283168)),
            width: isWinner ? 2.5 : (myBet > 0 ? 1.8 : 1.0),
          ),
          boxShadow: isWinner
              ? [
                  BoxShadow(
                    color: const Color(0xFFFFD700).withValues(alpha: 0.5),
                    blurRadius: 16,
                    spreadRadius: 2,
                  ),
                ]
              : [],
        ),
        child: Row(
          children: [
            // Seat Badge & Title
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [seatColor, seatColor.withValues(alpha: 0.7)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: seatColor.withValues(alpha: 0.4),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  seatCode,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 22,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),

            // Center: 3 Dealt Cards
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        seatTitle,
                        style: TextStyle(
                          color: isWinner ? const Color(0xFFFFD700) : Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                        ),
                      ),
                      if (isWinner) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFD700),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'WINNER 👑',
                            style: TextStyle(
                              color: Color(0xFF2C1900),
                              fontWeight: FontWeight.w900,
                              fontSize: 9,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6),

                  // 3 Playing Cards Row
                  Row(
                    children: [
                      PlayingCardWidget(
                        cardCode: hasDealtCards ? cards[0] : null,
                        isFaceDown: !hasDealtCards,
                        flipDelay: Duration(milliseconds: (startIndex + 0) * 90),
                      ),
                      const SizedBox(width: 6),
                      PlayingCardWidget(
                        cardCode: (hasDealtCards && cards.length > 1) ? cards[1] : null,
                        isFaceDown: !hasDealtCards,
                        flipDelay: Duration(milliseconds: (startIndex + 1) * 90),
                      ),
                      const SizedBox(width: 6),
                      PlayingCardWidget(
                        cardCode: (hasDealtCards && cards.length > 2) ? cards[2] : null,
                        isFaceDown: !hasDealtCards,
                        flipDelay: Duration(milliseconds: (startIndex + 2) * 90),
                      ),
                      if (hand?.rank != null && hand!.rank.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                            decoration: BoxDecoration(
                              color: seatColor.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: seatColor, width: 0.8),
                            ),
                            child: Text(
                              hand.rank,
                              style: TextStyle(
                                color: seatColor,
                                fontWeight: FontWeight.w800,
                                fontSize: 10,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),

            // Right: Bet stats & My Bet
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.monetization_on_rounded, color: Color(0xFFFFD700), size: 14),
                    const SizedBox(width: 3),
                    Text(
                      totalPot.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: myBet > 0
                        ? const Color(0xFF00E676).withValues(alpha: 0.2)
                        : Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: myBet > 0 ? const Color(0xFF00E676) : Colors.white12,
                    ),
                  ),
                  child: Text(
                    myBet > 0 ? 'My: $myBet' : 'Tap to Bet',
                    style: TextStyle(
                      color: myBet > 0 ? const Color(0xFF00E676) : Colors.white54,
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPotBanner(CardGameState gameState) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF0B0F21),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF1E2652)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.sports_soccer_rounded, color: Color(0xFFFFD700), size: 18),
              const SizedBox(width: 8),
              const Text(
                'Total Table Pot:',
                style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600),
              ),
              const SizedBox(width: 6),
              Text(
                '${gameState.totalPot} Golds',
                style: const TextStyle(color: Color(0xFFFFD700), fontSize: 13, fontWeight: FontWeight.w900),
              ),
            ],
          ),
          if (gameState.myTotalBet > 0)
            Text(
              'My Total: ${gameState.myTotalBet}',
              style: const TextStyle(color: Color(0xFF00E676), fontSize: 12, fontWeight: FontWeight.w800),
            ),
        ],
      ),
    );
  }
}

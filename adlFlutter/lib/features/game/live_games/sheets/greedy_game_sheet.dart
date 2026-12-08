import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routes/route_name.dart';
import '../../../../core/utils/assets_const.dart';
import '../../../profile/providers/local_user_provider.dart';
import '../../../settings/providers/wallet_provider.dart';
import '../models/greedy_game_model.dart';
import '../providers/greedy_game_provider.dart';
import '../services/live_game_api_service.dart';
import '../widgets/game_chip_selector.dart';
import '../widgets/game_countdown_timer.dart';
import '../widgets/game_history_ribbon.dart';
import '../widgets/win_celebration_dialog.dart';
import '../widgets/loss_notice_dialog.dart';

/// Opens the Greedy Roulette 8-slot wheel directly inside a bottom sheet modal
Future<void> showGreedyGameSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.65),
    builder: (ctx) => const GreedyGameSheet(),
  );
}

class GreedyGameSheet extends ConsumerStatefulWidget {
  const GreedyGameSheet({super.key});

  @override
  ConsumerState<GreedyGameSheet> createState() => _GreedyGameSheetState();
}

class _GreedyGameSheetState extends ConsumerState<GreedyGameSheet>
    with SingleTickerProviderStateMixin {
  int _selectedChip = 500;
  List<String> _historyList = [];
  Timer? _countdownTicker;
  Timer? _rouletteSpinTimer;
  int _highlightedSlot = 0;
  String? _lastCelebratedRound;

  // Slot definitions with vibrant visuals
  static const List<Map<String, dynamic>> _slotDefs = [
    {'index': 0, 'name': 'Apple', 'cat': 'Fruit', 'multi': 5, 'emoji': '🍎', 'color': Color(0xFFFF5252)},
    {'index': 1, 'name': 'Orange', 'cat': 'Fruit', 'multi': 5, 'emoji': '🍊', 'color': Color(0xFFFF9800)},
    {'index': 2, 'name': 'Mango', 'cat': 'Fruit', 'multi': 5, 'emoji': '🥭', 'color': Color(0xFFFFD600)},
    {'index': 3, 'name': 'Melon', 'cat': 'Fruit', 'multi': 5, 'emoji': '🍉', 'color': Color(0xFF00E676)},
    {'index': 4, 'name': 'BMW', 'cat': 'Car', 'multi': 10, 'emoji': '🏎️', 'color': Color(0xFF00E5FF)},
    {'index': 5, 'name': 'Ferrari', 'cat': 'Car', 'multi': 15, 'emoji': '🏎️', 'color': Color(0xFFFF1744)},
    {'index': 6, 'name': 'Lambo', 'cat': 'Car', 'multi': 25, 'emoji': '🏎️', 'color': Color(0xFFFFAB00)},
    {'index': 7, 'name': 'Porsche', 'cat': 'Car', 'multi': 45, 'emoji': '🏎️', 'color': Color(0xFFE040FB)},
  ];

  GreedyGameNotifier? _greedyGameNotifier;
  WalletController? _walletController;
  LiveGameApiService? _apiService;

  @override
  void initState() {
    super.initState();
    _greedyGameNotifier = ref.read(greedyGameProvider.notifier);
    _walletController = ref.read(walletControllerProvider.notifier);
    _apiService = ref.read(liveGameApiServiceProvider);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      // 1. Join live greedy socket room
      _greedyGameNotifier?.joinGame();

      // 2. Load wallet balance
      final user = await ref.read(localUserProvider.future);
      if (!mounted || user == null) return;
      _walletController?.loadWallet(user.id);

      // 3. Fetch past 10 winners
      _fetchHistory();
    });

    // Local 1-second countdown ticker
    _countdownTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _countdownTicker?.cancel();
    _rouletteSpinTimer?.cancel();
    _greedyGameNotifier?.leaveGame();
    super.dispose();
  }

  Future<void> _fetchHistory() async {
    try {
      if (!mounted || _apiService == null) return;
      final res = await _apiService!.getGreedyLastTen();
      if (!mounted) return;
      if (res.isSuccess && res.data != null) {
        final list = res.data!['history'] as List<dynamic>? ?? [];
        final items = list
            .map((e) => e['bodgie_name']?.toString() ?? '')
            .where((s) => s.isNotEmpty)
            .toList();
        if (mounted && items.isNotEmpty) {
          setState(() {
            _historyList = items;
          });
        }
      }
    } catch (_) {}
  }

  void _onSlotTapped(int slotIndex) async {
    final gameState = ref.read(greedyGameProvider);

    if (!gameState.isBettingAllowed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Betting is closed! Roulette is spinning.'),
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

    final success = await ref.read(greedyGameProvider.notifier).placeBet(
          userId: user.id,
          slotIndex: slotIndex,
          coins: _selectedChip,
        );

    if (success && mounted) {
      final slot = _slotDefs[slotIndex];
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Placed $_selectedChip golds on ${slot['name']} (${slot['multi']}x)!'),
          duration: const Duration(milliseconds: 900),
          backgroundColor: const Color(0xFF00C853),
        ),
      );
    }
  }

  void _checkAndShowWinCelebration(GreedyGameState gameState) {
    if (gameState.winnerBodgie == null || gameState.roundNumber.isEmpty) return;
    if (_lastCelebratedRound == gameState.roundNumber) return;
    _lastCelebratedRound = gameState.roundNumber;

    final winIndex = gameState.winnerBodgie!;
    final myBet = gameState.myBets[winIndex] ?? 0;

    // Trigger spinning light reveal
    _startRevealSpinAnimation(winIndex);

    final totalBet = gameState.myBets.values.fold(0, (a, b) => a + b);

    if (myBet > 0) {
      final multi = gameState.winnerMultiplier ?? _slotDefs[winIndex]['multi'] as int;
      final winAmount = (myBet * multi * 0.9).round();
      final slot = _slotDefs[winIndex];

      Future.delayed(const Duration(milliseconds: 1800), () {
        if (mounted) {
          WinCelebrationDialog.show(
            context,
            winAmount: winAmount,
            gameName: '${slot['emoji']} ${slot['name']} (${slot['multi']}x)',
          );
        }
      });
    } else if (totalBet > 0) {
      final slot = _slotDefs[winIndex];
      Future.delayed(const Duration(milliseconds: 1800), () {
        if (mounted) {
          LossNoticeDialog.show(
            context,
            lossAmount: totalBet,
            gameName: 'Greedy Roulette',
            winningSeat: '${slot['emoji']} ${slot['name']}',
          );
        }
      });
    }
  }

  void _startRevealSpinAnimation(int targetIndex) {
    _rouletteSpinTimer?.cancel();
    int ticks = 0;
    const maxTicks = 24; // 3 full cycles + landing
    _rouletteSpinTimer = Timer.periodic(const Duration(milliseconds: 80), (t) {
      ticks++;
      if (ticks >= maxTicks) {
        t.cancel();
        if (mounted) {
          setState(() {
            _highlightedSlot = targetIndex;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _highlightedSlot = (ticks) % 8;
          });
        }
      }
    });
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
            Text('Greedy Roulette Rules', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900)),
          ],
        ),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('• 8 Slots in Total: 4 Fruits + 4 Supercars', style: TextStyle(color: Color(0xFFFFD700), fontSize: 13, fontWeight: FontWeight.w800)),
              SizedBox(height: 6),
              Text('🍎 Apple, 🍊 Orange, 🥭 Mango, 🍉 Melon → 5.0x Payout\n🏎️ BMW → 10.0x Payout\n🏎️ Ferrari → 15.0x Payout\n🏎️ Lamborghini → 25.0x Payout\n🏎️ Porsche → 45.0x Payout', style: TextStyle(color: Colors.white70, fontSize: 12)),
              SizedBox(height: 8),
              Text('• You can bet on multiple slots at the same time!', style: TextStyle(color: Colors.white70, fontSize: 13)),
              SizedBox(height: 6),
              Text('• 37s Round: 32s betting + 5s roulette spin.', style: TextStyle(color: Colors.white70, fontSize: 13)),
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

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(greedyGameProvider);
    final wallet = ref.watch(walletProvider);
    final goldsBalance = wallet?.gold ?? 0;

    _checkAndShowWinCelebration(gameState);

    final remainingSec = gameState.timing?.remainingBetSeconds ?? 0;
    final isBettingOpen = gameState.isBettingAllowed;
    final sheetHeight = MediaQuery.of(context).size.height * 0.85;

    return Container(
      height: sheetHeight,
      decoration: const BoxDecoration(
        color: Color(0xFF0C091E),
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        border: Border(
          top: BorderSide(color: Color(0xFF673AB7), width: 1.5),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black87,
            blurRadius: 20,
            spreadRadius: 5,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── Drag Handle ──
          Container(
            margin: const EdgeInsets.only(top: 8, bottom: 4),
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white38,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // ── Top Header ──
          _buildTopHeader(gameState, goldsBalance),

          // ── Recent History Ribbon ──
          if (_historyList.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: GameHistoryRibbon(historyItems: _historyList),
            ),

          // ── Roulette Grid ──
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: Column(
                children: [
                  // Timer & Status Ribbon
                  _buildTimerStatusSection(remainingSec, isBettingOpen, gameState),
                  const SizedBox(height: 12),

                  // 8 Slots Grid (4 Fruits + 4 Cars)
                  _buildRouletteGrid(gameState),
                  const SizedBox(height: 12),

                  // Total Pot Banner
                  _buildPotBanner(gameState),
                ],
              ),
            ),
          ),

          // ── Bottom Fixed Chip Selector ──
          Container(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 16),
            decoration: const BoxDecoration(
              color: Color(0xFF0F0B26),
              border: Border(top: BorderSide(color: Color(0xFF261D4C), width: 1)),
            ),
            child: GameChipSelector(
              selectedValue: _selectedChip,
              onChipSelected: (chip) => setState(() => _selectedChip = chip),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopHeader(GreedyGameState gameState, int goldsBalance) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: const BoxDecoration(
        color: Color(0xFF140F30),
        border: Border(bottom: BorderSide(color: Color(0xFF281F54), width: 1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFE040FB), Color(0xFF7C4DFF)],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.casino_rounded, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Greedy Roulette',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                    ),
                  ),
                  if (gameState.roundNumber.isNotEmpty)
                    Text(
                      '#${gameState.roundNumber.replaceAll('GR_', '')}',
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
                    color: const Color(0xFF221A4C),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFFFD700).withValues(alpha: 0.5)),
                  ),
                  child: Row(
                    children: [
                      Image.asset(
                        Graphics.goldCoinIcon,
                        width: 15,
                        height: 15,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.monetization_on_rounded,
                          color: Color(0xFFFFD700),
                          size: 15,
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
                      const SizedBox(width: 4),
                      const Icon(Icons.add_circle, color: Color(0xFFFFD700), size: 14),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: const Icon(Icons.help_outline_rounded, color: Colors.white70, size: 20),
                onPressed: _showRulesDialog,
              ),
              const SizedBox(width: 6),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: const Icon(Icons.close_rounded, color: Colors.white, size: 22),
                onPressed: () {
                  if (mounted && Navigator.canPop(context)) {
                    Navigator.pop(context);
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimerStatusSection(int remainingSec, bool isBettingOpen, GreedyGameState gameState) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1F1648), Color(0xFF140E34)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF3D2C85)),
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
                    isBettingOpen ? 'BETTING OPEN' : 'ROULETTE SPINNING',
                    style: TextStyle(
                      color: isBettingOpen ? const Color(0xFF00E676) : const Color(0xFFFF1744),
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                isBettingOpen
                    ? 'Pick chip & tap any of 8 slots'
                    : 'Spinning wheel! Revealing winner...',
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
            size: 46,
          ),
        ],
      ),
    );
  }

  Widget _buildRouletteGrid(GreedyGameState gameState) {
    final winIndex = gameState.winnerBodgie;
    final isSpinning = !gameState.isBettingAllowed;

    return Column(
      children: [
        // Fruits Row (Slots 0..3)
        _buildCategoryHeader('FRUITS (5X MULTIPLIER)', const Color(0xFFFFD700)),
        const SizedBox(height: 6),
        Row(
          children: [
            for (int i = 0; i < 4; i++) ...[
              Expanded(
                child: _buildSlotCard(
                  slotIndex: i,
                  slotDef: _slotDefs[i],
                  gameState: gameState,
                  isWinner: winIndex == i,
                  isHighlighted: isSpinning && _highlightedSlot == i,
                ),
              ),
              if (i < 3) const SizedBox(width: 6),
            ],
          ],
        ),
        const SizedBox(height: 12),

        // Supercars Row (Slots 4..7)
        _buildCategoryHeader('SUPERCARS (UP TO 45X)', const Color(0xFFE040FB)),
        const SizedBox(height: 6),
        Row(
          children: [
            for (int i = 4; i < 8; i++) ...[
              Expanded(
                child: _buildSlotCard(
                  slotIndex: i,
                  slotDef: _slotDefs[i],
                  gameState: gameState,
                  isWinner: winIndex == i,
                  isHighlighted: isSpinning && _highlightedSlot == i,
                ),
              ),
              if (i < 7) const SizedBox(width: 6),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildCategoryHeader(String title, Color accent) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 12,
          decoration: BoxDecoration(
            color: accent,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          title,
          style: TextStyle(
            color: accent,
            fontWeight: FontWeight.w900,
            fontSize: 11,
            letterSpacing: 0.6,
          ),
        ),
      ],
    );
  }

  Widget _buildSlotCard({
    required int slotIndex,
    required Map<String, dynamic> slotDef,
    required GreedyGameState gameState,
    required bool isWinner,
    required bool isHighlighted,
  }) {
    final myBet = gameState.myBets[slotIndex] ?? 0;
    final totalPool = gameState.slotCoins[slotIndex] ?? 0;
    final color = slotDef['color'] as Color;
    final multi = slotDef['multi'] as int;

    return GestureDetector(
      onTap: () => _onSlotTapped(slotIndex),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isWinner
                ? [const Color(0xFF4A3500), const Color(0xFF261B00)]
                : isHighlighted
                    ? [color.withValues(alpha: 0.5), color.withValues(alpha: 0.2)]
                    : [const Color(0xFF1A133A), const Color(0xFF110C27)],
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isWinner
                ? const Color(0xFFFFD700)
                : isHighlighted
                    ? Colors.white
                    : (myBet > 0 ? color : color.withValues(alpha: 0.25)),
            width: isWinner ? 2.5 : (isHighlighted ? 2.5 : (myBet > 0 ? 1.8 : 1)),
          ),
          boxShadow: isWinner || isHighlighted
              ? [
                  BoxShadow(
                    color: (isWinner ? const Color(0xFFFFD700) : color).withValues(alpha: 0.5),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ]
              : null,
        ),
        child: Column(
          children: [
            // Multiplier Tag
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '${multi}x',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w900,
                  fontSize: 10,
                ),
              ),
            ),
            const SizedBox(height: 4),

            // Emoji / Visual Icon
            Text(
              slotDef['emoji'] as String,
              style: const TextStyle(fontSize: 26),
            ),
            const SizedBox(height: 2),

            // Name
            Text(
              slotDef['name'] as String,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 11,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),

            // Total pool
            Text(
              '$totalPool',
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 9,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),

            // My Bet / Tap Button
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 3.5),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: myBet > 0
                      ? [color, color.withValues(alpha: 0.8)]
                      : [const Color(0xFF271C50), const Color(0xFF1B1439)],
                ),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: myBet > 0 ? Colors.white70 : color.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: Center(
                child: Text(
                  myBet > 0 ? '$myBet' : 'BET',
                  style: TextStyle(
                    color: myBet > 0 ? Colors.black : Colors.white70,
                    fontWeight: FontWeight.w900,
                    fontSize: 9,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPotBanner(GreedyGameState gameState) {
    int totalRoundPool = 0;
    int myTotalBet = 0;
    gameState.slotCoins.forEach((_, v) => totalRoundPool += v);
    gameState.myBets.forEach((_, v) => myTotalBet += v);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF160F35),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF2D1F65)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.monetization_on_rounded, color: Color(0xFFFFD700), size: 16),
              const SizedBox(width: 6),
              const Text('Total Roulette Pot: ', style: TextStyle(color: Colors.white60, fontSize: 12)),
              Text(
                '$totalRoundPool golds',
                style: const TextStyle(
                  color: Color(0xFFFFD700),
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          if (myTotalBet > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFF00E676).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF00E676)),
              ),
              child: Text(
                'My Bet: $myTotalBet',
                style: const TextStyle(
                  color: Color(0xFF00E676),
                  fontWeight: FontWeight.w900,
                  fontSize: 11,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

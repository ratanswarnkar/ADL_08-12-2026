import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routes/route_name.dart';
import '../../../../core/utils/assets_const.dart';
import '../../../profile/providers/local_user_provider.dart';
import '../../../settings/providers/wallet_provider.dart';
import '../models/dice_game_model.dart';
import '../providers/dice_game_provider.dart';
import '../widgets/game_chip_selector.dart';
import '../widgets/win_celebration_dialog.dart';
import '../widgets/loss_notice_dialog.dart';

/// Opens Lucky 7 Dice directly inside a bottom sheet modal
Future<void> showDiceGameSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.65),
    builder: (ctx) => const DiceGameSheet(),
  );
}

class DiceGameSheet extends ConsumerStatefulWidget {
  const DiceGameSheet({super.key});

  @override
  ConsumerState<DiceGameSheet> createState() => _DiceGameSheetState();
}

class _DiceGameSheetState extends ConsumerState<DiceGameSheet>
    with SingleTickerProviderStateMixin {
  late AnimationController _shakeController;
  int _displayDice1 = 3;
  int _displayDice2 = 4;
  Timer? _diceRollTimer;
  bool _isRolling = false;

  WalletController? _walletController;
  DiceGameNotifier? _diceGameNotifier;

  @override
  void initState() {
    super.initState();
    _diceGameNotifier = ref.read(diceGameProvider.notifier);
    _walletController = ref.read(walletControllerProvider.notifier);

    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final user = await ref.read(localUserProvider.future);
      if (!mounted || user == null) return;
      _walletController?.loadWallet(user.id);
      _diceGameNotifier?.loadHistory(user.id);
    });
  }

  @override
  void dispose() {
    _diceRollTimer?.cancel();
    _shakeController.stop();
    _shakeController.dispose();
    super.dispose();
  }

  void _onRollPressed() async {
    if (_isRolling) return;

    final user = await ref.read(localUserProvider.future);
    if (!mounted || user == null) return;

    final diceState = ref.read(diceGameProvider);
    final wallet = ref.read(walletProvider);
    final currentGold = wallet?.gold ?? 0;

    if (currentGold < diceState.betAmount) {
      _showInsufficientGoldsDialog();
      return;
    }

    setState(() => _isRolling = true);
    _shakeController.repeat(reverse: true);

    // Fast dice number shuffling animation
    _diceRollTimer = Timer.periodic(const Duration(milliseconds: 70), (_) {
      if (mounted) {
        setState(() {
          _displayDice1 = 1 + math.Random().nextInt(6);
          _displayDice2 = 1 + math.Random().nextInt(6);
        });
      }
    });

    final result = await _diceGameNotifier?.rollDice(user.id);

    // Stop shaking after at least 1.2s for dramatic suspense
    await Future.delayed(const Duration(milliseconds: 1200));

    _diceRollTimer?.cancel();
    _shakeController.stop();

    if (!mounted) return;

    if (result != null) {
      setState(() {
        _displayDice1 = result.dice1;
        _displayDice2 = result.dice2;
        _isRolling = false;
      });

      if (result.isWin && result.winAmount > 0) {
        WinCelebrationDialog.show(
          context,
          winAmount: result.winAmount,
          gameName: 'Dice ${result.sum} (${result.multiplier}x)',
        );
      } else {
        final betAmt = ref.read(diceGameProvider).betAmount;
        LossNoticeDialog.show(
          context,
          lossAmount: betAmt,
          gameName: 'Lucky 7 Dice',
          winningSeat: 'Rolled ${result.sum}',
        );
      }
    } else {
      setState(() => _isRolling = false);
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
          'You do not have enough golds to roll. Would you like to recharge?',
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
            Text('Lucky 7 Dice Rules', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900)),
          ],
        ),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('• Guess the sum of two rolled dice (2 to 12):', style: TextStyle(color: Color(0xFFFFD700), fontSize: 13, fontWeight: FontWeight.w800)),
              SizedBox(height: 6),
              Text('📉 DOWN (2 to 6) → 2.0x Payout\n⭐ LUCKY 7 (Exactly 7) → 5.0x Payout\n📈 UP (8 to 12) → 2.0x Payout', style: TextStyle(color: Colors.white70, fontSize: 12)),
              SizedBox(height: 8),
              Text('• Select your bet chip, pick your side, and roll!', style: TextStyle(color: Colors.white70, fontSize: 13)),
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
    final diceState = ref.watch(diceGameProvider);
    final wallet = ref.watch(walletProvider);
    final goldsBalance = wallet?.gold ?? 0;
    final sheetHeight = MediaQuery.of(context).size.height * 0.85;

    return Container(
      height: sheetHeight,
      decoration: const BoxDecoration(
        color: Color(0xFF090E1F),
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        border: Border(
          top: BorderSide(color: Color(0xFF00E676), width: 1.5),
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
          _buildTopHeader(goldsBalance),

          // ── Dice Arena & Betting ──
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  // 3D Rolling Dice Table
                  _buildDiceTable(),
                  const SizedBox(height: 14),

                  // 3 Betting Options (Down, Lucky 7, Up)
                  _buildBettingOptions(diceState.guessType),
                  const SizedBox(height: 14),

                  // Roll History Ribbon
                  if (diceState.history.isNotEmpty)
                    _buildHistoryRibbon(diceState.history),
                ],
              ),
            ),
          ),

          // ── Bottom Fixed Chip Selector & Roll Button ──
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
            decoration: const BoxDecoration(
              color: Color(0xFF0C132B),
              border: Border(top: BorderSide(color: Color(0xFF1B2859), width: 1)),
            ),
            child: Column(
              children: [
                GameChipSelector(
                  selectedValue: diceState.betAmount,
                  onChipSelected: (chip) =>
                      ref.read(diceGameProvider.notifier).setBetAmount(chip),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00E676),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                      elevation: 6,
                    ),
                    onPressed: _isRolling ? null : _onRollPressed,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.casino_rounded, color: Colors.black, size: 22),
                        const SizedBox(width: 8),
                        Text(
                          _isRolling ? 'ROLLING DICE...' : 'ROLL DICE FOR ${diceState.betAmount} GOLDS',
                          style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.w900,
                            fontSize: 14,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopHeader(int goldsBalance) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: const BoxDecoration(
        color: Color(0xFF0E1631),
        border: Border(bottom: BorderSide(color: Color(0xFF1F2D63), width: 1)),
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
                    colors: [Color(0xFF00E676), Color(0xFF00B0FF)],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.casino_rounded, color: Colors.black, size: 18),
              ),
              const SizedBox(width: 8),
              const Text(
                'Lucky 7 Dice',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                ),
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
                    color: const Color(0xFF1B264E),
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

  Widget _buildDiceTable() {
    final currentSum = _displayDice1 + _displayDice2;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF111A3D), Color(0xFF0C132E)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF26387A)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // 2 Dice in Felt Bowl
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildSingleDice(_displayDice1),
              const SizedBox(width: 24),
              _buildSingleDice(_displayDice2),
            ],
          ),
          const SizedBox(height: 12),

          // Total Sum Tag
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: currentSum == 7
                    ? [const Color(0xFFFFD700), const Color(0xFFFFA000)]
                    : [const Color(0xFF00E676), const Color(0xFF00B0FF)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              currentSum == 7 ? 'LUCKY 7! (SUM: 7)' : 'SUM: $currentSum',
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.w900,
                fontSize: 13,
                letterSpacing: 0.6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSingleDice(int value) {
    return AnimatedBuilder(
      animation: _shakeController,
      builder: (context, child) {
        final offset = _isRolling
            ? math.sin(_shakeController.value * math.pi * 2) * 4
            : 0.0;
        return Transform.translate(
          offset: Offset(offset, -offset),
          child: Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.6),
                  blurRadius: 8,
                  offset: const Offset(2, 4),
                ),
              ],
              border: Border.all(color: const Color(0xFFE0E0E0), width: 2),
            ),
            child: _buildDiceDots(value),
          ),
        );
      },
    );
  }

  Widget _buildDiceDots(int value) {
    Widget dot() => Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: value == 1 ? const Color(0xFFFF1744) : Colors.black87,
            shape: BoxShape.circle,
          ),
        );

    switch (value) {
      case 1:
        return Center(
          child: Container(
            width: 18,
            height: 18,
            decoration: const BoxDecoration(
              color: Color(0xFFFF1744),
              shape: BoxShape.circle,
            ),
          ),
        );
      case 2:
        return Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Align(alignment: Alignment.topLeft, child: dot()),
              Align(alignment: Alignment.bottomRight, child: dot()),
            ],
          ),
        );
      case 3:
        return Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Align(alignment: Alignment.topLeft, child: dot()),
              Center(child: dot()),
              Align(alignment: Alignment.bottomRight, child: dot()),
            ],
          ),
        );
      case 4:
        return Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [dot(), dot()]),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [dot(), dot()]),
            ],
          ),
        );
      case 5:
        return Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [dot(), dot()]),
              Center(child: dot()),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [dot(), dot()]),
            ],
          ),
        );
      case 6:
      default:
        return Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [dot(), dot(), dot()]),
              Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [dot(), dot(), dot()]),
            ],
          ),
        );
    }
  }

  Widget _buildBettingOptions(String selectedGuess) {
    return Row(
      children: [
        // Under 7 (2..6)
        Expanded(
          child: _buildBetOptionCard(
            title: 'DOWN',
            subtitle: '2 - 6',
            multiplier: '2.0x',
            guessType: 'under',
            isSelected: selectedGuess == 'under',
            accentColor: const Color(0xFF00E5FF),
          ),
        ),
        const SizedBox(width: 8),

        // Lucky 7
        Expanded(
          child: _buildBetOptionCard(
            title: 'LUCKY 7',
            subtitle: 'Exact 7',
            multiplier: '5.0x',
            guessType: 'lucky',
            isSelected: selectedGuess == 'lucky',
            accentColor: const Color(0xFFFFD700),
          ),
        ),
        const SizedBox(width: 8),

        // Over 7 (8..12)
        Expanded(
          child: _buildBetOptionCard(
            title: 'UP',
            subtitle: '8 - 12',
            multiplier: '2.0x',
            guessType: 'over',
            isSelected: selectedGuess == 'over',
            accentColor: const Color(0xFFFF4081),
          ),
        ),
      ],
    );
  }

  Widget _buildBetOptionCard({
    required String title,
    required String subtitle,
    required String multiplier,
    required String guessType,
    required bool isSelected,
    required Color accentColor,
  }) {
    return GestureDetector(
      onTap: _isRolling
          ? null
          : () {
              ref.read(diceGameProvider.notifier).setGuessType(guessType);
            },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isSelected
                ? [accentColor.withValues(alpha: 0.35), accentColor.withValues(alpha: 0.15)]
                : [const Color(0xFF131A3B), const Color(0xFF0E142F)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? accentColor : accentColor.withValues(alpha: 0.25),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: accentColor.withValues(alpha: 0.3),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: Column(
          children: [
            Text(
              multiplier,
              style: TextStyle(
                color: accentColor,
                fontWeight: FontWeight.w900,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: isSelected ? accentColor : Colors.white12,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                isSelected ? 'SELECTED' : 'PICK',
                style: TextStyle(
                  color: isSelected ? Colors.black : Colors.white60,
                  fontWeight: FontWeight.w900,
                  fontSize: 9,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryRibbon(List<DiceHistoryItem> history) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'RECENT ROLLS',
          style: TextStyle(
            color: Colors.white54,
            fontWeight: FontWeight.w800,
            fontSize: 10,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 32,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: history.length > 10 ? 10 : history.length,
            separatorBuilder: (_, __) => const SizedBox(width: 6),
            itemBuilder: (context, idx) {
              final item = history[idx];
              final isSeven = item.sum == 7;
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isSeven ? const Color(0xFFFFD700) : const Color(0xFF16214B),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSeven ? const Color(0xFFFFD700) : const Color(0xFF28397B),
                  ),
                ),
                child: Center(
                  child: Text(
                    '${item.sum}',
                    style: TextStyle(
                      color: isSeven ? Colors.black : Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

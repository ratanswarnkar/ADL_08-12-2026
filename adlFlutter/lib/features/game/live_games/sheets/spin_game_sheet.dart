import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routes/route_name.dart';
import '../../../../core/utils/assets_const.dart';
import '../../../profile/providers/local_user_provider.dart';
import '../../../settings/providers/wallet_provider.dart';
import '../models/spin_game_model.dart';
import '../providers/spin_game_provider.dart';
import '../widgets/win_celebration_dialog.dart';
import '../widgets/loss_notice_dialog.dart';

/// Opens the Lucky Spin Wheel directly inside a bottom sheet modal
Future<void> showSpinGameSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.65),
    builder: (ctx) => const SpinGameSheet(),
  );
}

class SpinGameSheet extends ConsumerStatefulWidget {
  const SpinGameSheet({super.key});

  @override
  ConsumerState<SpinGameSheet> createState() => _SpinGameSheetState();
}

class _SpinGameSheetState extends ConsumerState<SpinGameSheet>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _animation;
  double _currentAngle = 0.0;
  bool _isAnimating = false;
  WalletController? _walletController;

  @override
  void initState() {
    super.initState();
    _walletController = ref.read(walletControllerProvider.notifier);

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    );

    _animation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final user = await ref.read(localUserProvider.future);
      if (!mounted || user == null) return;
      _walletController?.loadWallet(user.id);
    });
  }

  @override
  void dispose() {
    _animController.stop();
    _animController.dispose();
    super.dispose();
  }

  void _onSpinPressed() async {
    if (_isAnimating) return;

    final user = await ref.read(localUserProvider.future);
    if (!mounted || user == null) return;

    final spinState = ref.read(spinGameProvider);
    final wallet = ref.read(walletProvider);
    final currentGold = wallet?.gold ?? 0;

    if (currentGold < spinState.selectedTier) {
      _showInsufficientGoldsDialog();
      return;
    }

    setState(() => _isAnimating = true);

    final result = await ref.read(spinGameProvider.notifier).playSpin(user.id);
    if (!mounted) return;

    if (result == null || result.err) {
      setState(() => _isAnimating = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result?.msg ?? 'Failed to spin. Please try again.'),
            backgroundColor: const Color(0xFFC2185B),
          ),
        );
      }
      return;
    }

    // Calculate rotation to land on targetIndex
    final totalItems = spinState.items.isNotEmpty ? spinState.items.length : 8;
    final sliceAngle = (2 * math.pi) / totalItems;
    final targetIndex = result.targetIndex;

    // Pointer is at the top (-pi/2)
    // Each item's center is at: index * sliceAngle + sliceAngle / 2
    // We want that item to end at the top
    final targetCenterAngle = (targetIndex * sliceAngle) + (sliceAngle / 2);
    final extraFullRotations = (5 + math.Random().nextInt(2)) * 2 * math.pi;
    final finalAngle = _currentAngle + extraFullRotations + (2 * math.pi - targetCenterAngle);

    final startAngle = _currentAngle;
    _animation = Tween<double>(begin: startAngle, end: finalAngle).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
    )..addListener(() {
        if (mounted) {
          setState(() {
            _currentAngle = _animation.value;
          });
        }
      });

    _animController.forward(from: 0.0).then((_) {
      if (!mounted) return;
      setState(() => _isAnimating = false);
      _currentAngle = finalAngle % (2 * math.pi);

      // Show win modal if user won, else loss notice
      if (result.wonItem != null && result.wonItem!.value > 0 && mounted) {
        final won = result.wonItem!;
        WinCelebrationDialog.show(
          context,
          winAmount: won.value,
          gameName: won.title.isNotEmpty ? won.title : 'Lucky Wheel Reward',
        );
      } else if (mounted) {
        final tier = ref.read(spinGameProvider).selectedTier;
        LossNoticeDialog.show(
          context,
          lossAmount: tier,
          gameName: 'Lucky Wheel',
          winningSeat: 'Better Luck Next Spin',
        );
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
          'You do not have enough golds for this spin. Would you like to recharge?',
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

  @override
  Widget build(BuildContext context) {
    final spinState = ref.watch(spinGameProvider);
    final wallet = ref.watch(walletProvider);
    final goldsBalance = wallet?.gold ?? 0;
    final sheetHeight = MediaQuery.of(context).size.height * 0.85;

    return Container(
      height: sheetHeight,
      decoration: const BoxDecoration(
        color: Color(0xFF0F0B24),
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        border: Border(
          top: BorderSide(color: Color(0xFF00E5FF), width: 1.5),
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

          // ── Tier Switcher (100, 1K, 10K) ──
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: _buildTierSelector(spinState.selectedTier),
          ),

          // ── Wheel Arena ──
          Expanded(
            child: Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Outer Glow Ring
                  Container(
                    width: 270,
                    height: 270,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00E5FF).withValues(alpha: 0.25),
                          blurRadius: 24,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                  ),

                  // Spinning Canvas Wheel
                  Transform.rotate(
                    angle: _currentAngle,
                    child: CustomPaint(
                      size: const Size(260, 260),
                      painter: _SpinWheelPainter(items: spinState.items),
                    ),
                  ),

                  // Center Spin Button
                  GestureDetector(
                    onTap: _isAnimating ? null : _onSpinPressed,
                    child: Container(
                      width: 74,
                      height: 74,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFFD700), Color(0xFFFFA000)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.5),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          _isAnimating ? '...' : 'SPIN',
                          style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Top Pointer Arrow
                  Positioned(
                    top: 0,
                    child: Container(
                      width: 24,
                      height: 28,
                      decoration: const BoxDecoration(
                        color: Colors.transparent,
                      ),
                      child: const Icon(
                        Icons.arrow_drop_down_rounded,
                        color: Color(0xFFFF1744),
                        size: 42,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Bottom Action Button ──
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
            decoration: const BoxDecoration(
              color: Color(0xFF130E2E),
              border: Border(top: BorderSide(color: Color(0xFF281E57), width: 1)),
            ),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFD700),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  elevation: 6,
                ),
                onPressed: _isAnimating ? null : _onSpinPressed,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.stars_rounded, color: Colors.black, size: 22),
                    const SizedBox(width: 8),
                    Text(
                      _isAnimating ? 'SPINNING...' : 'SPIN FOR ${spinState.selectedTier} GOLDS',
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
          ),
        ],
      ),
    );
  }

  Widget _buildTopHeader(int goldsBalance) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: const BoxDecoration(
        color: Color(0xFF150F33),
        border: Border(bottom: BorderSide(color: Color(0xFF291E57), width: 1)),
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
                    colors: [Color(0xFF00E5FF), Color(0xFF00B0FF)],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.rotate_right_rounded, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 8),
              const Text(
                'Lucky Spin Wheel',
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
                    color: const Color(0xFF231B4D),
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

  Widget _buildTierSelector(int selectedTier) {
    const tiers = [100, 1000, 10000];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFF1B1443),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF332578)),
      ),
      child: Row(
        children: tiers.map((tier) {
          final isSelected = selectedTier == tier;
          final label = tier >= 1000 ? '${tier ~/ 1000}K Golds' : '$tier Golds';

          return Expanded(
            child: GestureDetector(
              onTap: _isAnimating
                  ? null
                  : () {
                      ref.read(spinGameProvider.notifier).changeTier(tier);
                    },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? const LinearGradient(
                          colors: [Color(0xFF00E5FF), Color(0xFF0091EA)],
                        )
                      : null,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: isSelected ? Colors.black : Colors.white60,
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Custom Canvas Painter for the 8-Slice Fortune Wheel
class _SpinWheelPainter extends CustomPainter {
  final List<SpinItem> items;

  _SpinWheelPainter({required this.items});

  static const List<Color> _sliceColors = [
    Color(0xFFE91E63),
    Color(0xFF9C27B0),
    Color(0xFF3F51B5),
    Color(0xFF00BCD4),
    Color(0xFF4CAF50),
    Color(0xFFFF9800),
    Color(0xFFFF5722),
    Color(0xFF795548),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final totalSlices = items.isNotEmpty ? items.length : 8;
    final sweepAngle = (2 * math.pi) / totalSlices;

    final paint = Paint()..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = const Color(0xFFFFD700)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final linePaint = Paint()
      ..color = Colors.white30
      ..strokeWidth = 1.5;

    for (int i = 0; i < totalSlices; i++) {
      final startAngle = i * sweepAngle;
      paint.color = _sliceColors[i % _sliceColors.length];

      // Draw slice
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        true,
        paint,
      );

      // Draw separator line
      final x = center.dx + radius * math.cos(startAngle);
      final y = center.dy + radius * math.sin(startAngle);
      canvas.drawLine(center, Offset(x, y), linePaint);

      // Draw text label on each slice
      final itemText = items.isNotEmpty ? items[i].title : '${(i + 1) * 100}';
      final textAngle = startAngle + (sweepAngle / 2);

      canvas.save();
      canvas.translate(
        center.dx + (radius * 0.65) * math.cos(textAngle),
        center.dy + (radius * 0.65) * math.sin(textAngle),
      );
      canvas.rotate(textAngle + math.pi / 2);

      final textSpan = TextSpan(
        text: itemText,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w900,
        ),
      );
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(
        canvas,
        Offset(-textPainter.width / 2, -textPainter.height / 2),
      );
      canvas.restore();
    }

    // Outer gold border ring
    canvas.drawCircle(center, radius, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _SpinWheelPainter oldDelegate) => true;
}

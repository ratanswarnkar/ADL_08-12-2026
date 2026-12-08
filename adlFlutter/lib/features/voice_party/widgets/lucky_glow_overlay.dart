import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:grandMastii/generated/assets.dart';

// --- Provider + Data (all in one file) ---

class LuckyGlowData {
  const LuckyGlowData({
    required this.glowColor,
    required this.luckyBonus,
    this.senderAvatarUrl,
    this.senderName,
    this.count = 1,
  });

  final Color glowColor;
  final String luckyBonus;
  final String? senderAvatarUrl;
  final String? senderName;
  final int count;
}

final _colors = [
  Colors.amber,
  const Color(0xFFFFB6C1),
  const Color(0xFFE6E6FA),
  Colors.blue,
  Colors.red,
  Colors.cyan,
  const Color(0xFF98FB98),
  const Color(0xFFFFD700),
];
int _colorIdx = 0;
Color _nextColor() {
  final c = _colors[_colorIdx % _colors.length];
  _colorIdx++;
  return c;
}

final luckyGlowProvider =
    StateNotifierProvider<LuckyGlowController, LuckyGlowData?>(
      (ref) => LuckyGlowController(),
    );

class LuckyGlowController extends StateNotifier<LuckyGlowData?> {
  LuckyGlowController() : super(null);

  static int _triggerCount = 0;

  void trigger({
    required String luckyBonus,
    String? senderAvatarUrl,
    String? senderName,
    int count = 1,
  }) {
    _triggerCount++;
    print(
      '🎁 [LUCKY] >>> TRIGGER #$_triggerCount | luckyBonus=$luckyBonus count=$count',
    );
    state = LuckyGlowData(
      glowColor: _nextColor(),
      luckyBonus: luckyBonus,
      senderAvatarUrl: senderAvatarUrl,
      senderName: senderName,
      count: count,
    );
  }

  void clear() => state = null;
}

// --- Overlay + Animation (all in one file) ---

/// Single overlay: shows glowing circle when lucky_trigger is true.
/// Uses Overlay.insert (like LuckyGiftThrowOverlay) so it appears above everything.
class LuckyGlowOverlay extends ConsumerStatefulWidget {
  const LuckyGlowOverlay({super.key});

  @override
  ConsumerState<LuckyGlowOverlay> createState() => _LuckyGlowOverlayState();
}

class _LuckyGlowOverlayState extends ConsumerState<LuckyGlowOverlay> {
  OverlayEntry? _overlayEntry;

  void _showOverlay(LuckyGlowData data) {
    _overlayEntry?.remove();
    _overlayEntry = null;

    final controller = ref.read(luckyGlowProvider.notifier);
    _overlayEntry = OverlayEntry(
      builder: (context) => Positioned.fill(
        child: IgnorePointer(
          child: _LuckyGlowAnimation(
            glowColor: data.glowColor,
            luckyBonus: data.luckyBonus,
            senderAvatarUrl: data.senderAvatarUrl,
            senderName: data.senderName,
            count: data.count,
            onComplete: () {
              controller.clear();
              _overlayEntry?.remove();
              _overlayEntry = null;
            },
          ),
        ),
      ),
    );
    Overlay.of(context, rootOverlay: true).insert(_overlayEntry!);
    print(
      '🎁 [LUCKY] Overlay INSERTED - animation showing (luckyBonus=${data.luckyBonus})',
    );
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  @override
  void dispose() {
    _removeOverlay();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<LuckyGlowData?>(luckyGlowProvider, (prev, next) {
      if (next == null) {
        _removeOverlay();
      } else {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _showOverlay(next);
        });
      }
    });
    return const SizedBox.shrink();
  }
}

class _LuckyGlowAnimation extends StatefulWidget {
  final Color glowColor;
  final String luckyBonus;
  final String? senderAvatarUrl;
  final String? senderName;
  final int count;
  final VoidCallback onComplete;

  const _LuckyGlowAnimation({
    required this.glowColor,
    required this.luckyBonus,
    this.senderAvatarUrl,
    this.senderName,
    this.count = 1,
    required this.onComplete,
  });

  @override
  State<_LuckyGlowAnimation> createState() => _LuckyGlowAnimationState();
}

class _LuckyGlowAnimationState extends State<_LuckyGlowAnimation>
    with TickerProviderStateMixin {
  late AnimationController _main;
  late AnimationController _pulse;
  late AnimationController _rotate;
  late Animation<double> _move;
  late Animation<double> _expand;
  late Animation<double> _fade;
  late Animation<double> _countFadeIn;
  late Animation<double> _rot;

  @override
  void initState() {
    super.initState();
    print('🎁 [LUCKY] _LuckyGlowAnimation initState - starting animation');
    _main = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    );
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
    _rotate = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat(reverse: true);

    _move = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _main,
        curve: const Interval(0, 0.2, curve: Curves.easeOut),
      ),
    );
    _expand = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _main,
        curve: const Interval(0.15, 0.3, curve: Curves.elasticOut),
      ),
    );
    _fade = Tween<double>(begin: 1, end: 0).animate(
      CurvedAnimation(
        parent: _main,
        curve: const Interval(0.85, 1, curve: Curves.easeIn),
      ),
    );
    // Show "times <count>" quickly as the circle forms.
    _countFadeIn = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _main,
        curve: const Interval(0.28, 0.42, curve: Curves.easeOutCubic),
      ),
    );
    _rot = Tween<double>(
      begin: -0.3,
      end: 0.3,
    ).animate(CurvedAnimation(parent: _rotate, curve: Curves.easeInOut));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _main.forward();
    });
    _main.addStatusListener((s) {
      if (s == AnimationStatus.completed && mounted) widget.onComplete();
    });
  }

  @override
  void dispose() {
    _pulse.dispose();
    _rotate.dispose();
    _main.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_main, _pulse, _rotate]),
      builder: (_, __) {
        final size = MediaQuery.of(context).size;
        final startY = size.height - 70;
        final endY = size.height * 0.32;
        final y = startY + (endY - startY) * _move.value;
        final cx = size.width / 2;
        // Slightly bigger circle than before
        final r = size.width * 0.24 * _expand.value;
        final op = _fade.value.clamp(0.0, 1.0);
        // Count should appear near the end and fade out with overlay.
        final countInnerOpacity = (_countFadeIn.value * op).clamp(0.0, 1.0);

        return Stack(
          fit: StackFit.expand,
          children: [
            if (_move.value < 0.6)
              Positioned(
                left: cx - 4,
                top: startY - 4,
                child: Opacity(
                  opacity: (op * (1 - _move.value * 2)).clamp(0.0, 1.0),
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: widget.glowColor,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: widget.glowColor,
                          blurRadius: 12,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            Positioned(
              left: cx - r,
              top: y - r,
              child: Opacity(
                opacity: op,
                child: Transform.rotate(
                  angle: _rot.value,
                  child: SizedBox(
                    width: r * 2,
                    height: r * 2,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // --- Real coin images behind glow circle (dense & close) ---
                        if (_expand.value > 0.12)
                          ...List.generate(36, (i) {
                            final t = _main.value.clamp(0.0, 1.0);
                            final flyT = Curves.easeOutCubic.transform(
                              ((t - 0.18) / 0.82).clamp(0.0, 1.0),
                            );
                            final ringIndex = i ~/ 12; // 0,1,2
                            final inRingIndex = i % 12;

                            // base radius per ring - just a bit away from circle
                            final baseRadiusFactor =
                                0.75 + ringIndex * 0.22; // 0.75, 0.97, 1.19
                            // Outward drift (coins "nikalte hue") as animation progresses
                            final outward = 1.0 + 0.55 * flyT;
                            final localR =
                                r * (baseRadiusFactor + 0.10 * t) * outward;

                            final angle =
                                (inRingIndex / 12) * 2 * pi +
                                (ringIndex * 0.22);
                            final jitter = 0.04 * (ringIndex + 1);
                            final offsetX =
                                cos(angle) * localR * (1.0 + jitter);
                            // small upward float to feel like coins are leaving
                            final upward = -r * 0.35 * flyT;
                            final offsetY =
                                sin(angle) * localR * (0.6 + jitter) + upward;

                            final scaleBase = 0.55 + 0.07 * ringIndex;
                            // slight pop then settle while flying out
                            final scale = scaleBase + 0.22 * flyT;

                            final fadeIn = (t * 1.7 - ringIndex * 0.18).clamp(
                              0.0,
                              1.0,
                            );
                            // Fade coins slightly as they fly out (still tied to overlay fade)
                            final flyFade = (1.0 - 0.35 * flyT).clamp(0.0, 1.0);
                            final coinOpacity =
                                (0.3 + 0.7 * fadeIn) * op * flyFade;
                            final spin = (i.isEven ? 1 : -1) * (0.6 * flyT);

                            return Transform.translate(
                              offset: Offset(offsetX, offsetY),
                              child: Transform.rotate(
                                angle: spin,
                                child: Transform.scale(
                                  scale: scale,
                                  child: Opacity(
                                    opacity: coinOpacity,
                                    child: SizedBox(
                                      width: r * 0.30,
                                      height: r * 0.30,
                                      child: Image.asset(
                                        Assets
                                            .assets
                                            .icons
                                            .profile
                                            .goldCoin
                                            .path,
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        CustomPaint(
                          size: Size(r * 2, r * 2),
                          painter: _GlowPainter(
                            radius: r,
                            pulse: _pulse.value,
                            color: widget.glowColor,
                          ),
                        ),
                        if (_expand.value > 0.3)
                          Padding(
                            padding: EdgeInsets.all(r * 0.15),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CircleAvatar(
                                  radius: r * 0.4,
                                  backgroundColor: Colors.white24,
                                  child:
                                      (widget.senderAvatarUrl != null &&
                                          widget.senderAvatarUrl!.isNotEmpty &&
                                          widget.senderAvatarUrl!.startsWith(
                                            'http',
                                          ))
                                      ? ClipOval(
                                          child: CachedImage(
                                            imageUrl: widget.senderAvatarUrl!,
                                            width: r * 0.8,
                                            height: r * 0.8,
                                            fit: BoxFit.cover,
                                            errorWidget: Icon(
                                              Icons.person,
                                              color: Colors.white,
                                              size: r * 0.5,
                                            ),
                                          ),
                                        )
                                      : Icon(
                                          Icons.person,
                                          color: Colors.white,
                                          size: r * 0.5,
                                        ),
                                ),
                                SizedBox(height: r * 0.12),
                                Text(
                                  '+${widget.luckyBonus}',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: (r * 0.26).clamp(16.0, 32.0),
                                    fontWeight: FontWeight.bold,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black87,
                                        blurRadius: 4,
                                      ),
                                      Shadow(
                                        color: widget.glowColor,
                                        blurRadius: 8,
                                      ),
                                    ],
                                  ),
                                ),
                                if (widget.count > 0) ...[
                                  SizedBox(height: r * 0.05),
                                  Opacity(
                                    opacity: countInnerOpacity,
                                    child: Text(
                                      '${widget.count} times',
                                      style: TextStyle(
                                        color: Colors.white.withValues(
                                          alpha: 0.95,
                                        ),
                                        fontSize: (r * 0.16).clamp(12.0, 20.0),
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.3,
                                        shadows: [
                                          const Shadow(
                                            color: Colors.black87,
                                            blurRadius: 4,
                                            offset: Offset(0, 2),
                                          ),
                                          Shadow(
                                            color: widget.glowColor.withValues(
                                              alpha: 0.55,
                                            ),
                                            blurRadius: 8,
                                            offset: const Offset(0, 0),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _GlowPainter extends CustomPainter {
  final double radius;
  final double pulse;
  final Color color;

  _GlowPainter({
    required this.radius,
    required this.pulse,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (radius <= 0) return;
    final c = Offset(size.width / 2, size.height / 2);
    // Keep center/inside bright, but make outer aura a bit darker.
    final outerColor = Color.lerp(color, Colors.black, 0.22) ?? color;
    final rand = Random(42);
    for (int i = 0; i < 12; i++) {
      final a = (i * 0.52 + pulse * 0.5) * pi;
      final o = Offset(
        cos(a) * radius * (0.3 + rand.nextDouble() * 0.4),
        sin(a) * radius * (0.3 + rand.nextDouble() * 0.4),
      );
      final lr = radius * (1.2 + rand.nextDouble() * 0.8);
      final op = (0.03 + rand.nextDouble() * 0.08) * (0.8 + pulse * 0.2);
      final p = Paint()
        ..shader = RadialGradient(
          colors: [
            Color.lerp(
              outerColor,
              Colors.white,
              rand.nextDouble(),
            )!.withValues(alpha: op),
            Colors.transparent,
          ],
          stops: const [0.0, 1.0],
        ).createShader(Rect.fromCircle(center: c + o, radius: lr));
      canvas.drawCircle(c + o, lr, p);
    }
    for (int i = 3; i >= 0; i--) {
      final gr = radius * (1.5 + i * 0.4 + pulse * 0.15);
      final op = 0.15 - i * 0.03;
      final p = Paint()
        ..shader = RadialGradient(
          colors: [
            outerColor.withValues(alpha: op * 0.55),
            outerColor.withValues(alpha: op * 0.32),
            Colors.transparent,
          ],
          stops: const [0.3, 0.6, 1.0],
        ).createShader(Rect.fromCircle(center: c, radius: gr));
      canvas.drawCircle(c, gr, p);
    }
    final bp = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: 0.4),
          color.withValues(alpha: 0.6), // inner stays original
          outerColor.withValues(alpha: 0.32),
          Colors.transparent,
        ],
        stops: const [0.0, 0.5, 0.8, 1.0],
      ).createShader(Rect.fromCircle(center: c, radius: radius * 1.2));
    canvas.drawCircle(c, radius * 1.05, bp);
    final rp = Paint()
      ..shader = SweepGradient(
        center: Alignment.center,
        colors: [
          outerColor.withValues(alpha: 0.45),
          Colors.white.withValues(alpha: 0.45),
          outerColor.withValues(alpha: 0.34),
          Colors.white.withValues(alpha: 0.38),
          outerColor.withValues(alpha: 0.45),
        ],
        stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
      ).createShader(Rect.fromCircle(center: c, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(c, radius * 0.9, rp);
  }

  @override
  bool shouldRepaint(covariant _GlowPainter o) =>
      o.radius != radius || o.pulse != pulse || o.color != color;
}

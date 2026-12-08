import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:grandMastii/core/theme/back_ground_theme.dart';
import 'package:grandMastii/core/utils/assets_const.dart';
import 'package:grandMastii/generated/assets.dart';

import '../../../shared/live_kit/config/livekit_config.dart';
import '../../../shared/live_kit/services/livekit/livekit_service.dart';
import '../providers/audio_chat_provider.dart';

class VoiceChatScreen extends ConsumerStatefulWidget {
  final String roomName;
  final String participantName;
  final String serverUrl;
  final String token;
  const VoiceChatScreen({
    super.key,
    required this.roomName,
    required this.participantName,
    required this.serverUrl,
    required this.token,
  });

  @override
  ConsumerState<VoiceChatScreen> createState() => _VoiceChatScreenState();
}

class _VoiceChatScreenState extends ConsumerState<VoiceChatScreen>
    with TickerProviderStateMixin {
  late AnimationController _waveCtrl;
  late AnimationController _glowCtrl;
  late AnimationController _particleCtrl;

  final LiveKitService _service = LiveKitService();
  final serverUrl = LiveKitConfig.serverUrl;

  StreamSubscription? _participantsSub;
  StreamSubscription? _connectionSub;
  StreamSubscription? _muteSub;

  bool _isConnected = false;
  bool _isMuted = false;
  bool _isCallStarted = false;

  @override
  void initState() {
    super.initState();

    _connectCall();

    _waveCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();

    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _particleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _waveCtrl.dispose();
    _glowCtrl.dispose();
    _particleCtrl.dispose();

    _participantsSub?.cancel();
    _connectionSub?.cancel();
    _muteSub?.cancel();

    ref.read(callTimerProvider.notifier).reset();

    _service.disconnect();
    super.dispose();
  }

  // ================== LIVEKIT ==================

  Future<void> _connectCall() async {
    _listen();

    await _service.connect(url: serverUrl, token: widget.token);

    await _service.enableMicrophone();
  }

  void _listen() {
    _connectionSub = _service.connectionStateStream.listen((connected) {
      setState(() => _isConnected = connected);
    });

    _participantsSub = _service.participantsStream.listen((list) {
      if (!mounted) return;

      if (list.isNotEmpty && _isConnected && !_isCallStarted) {
        _isCallStarted = true;

        ref.read(callTimerProvider.notifier).start();
      }
    });

    // _participantsSub = _service.participantsStream.listen((list) {
    //   /// ✅ start timer when 2 users
    //   if (list.isNotEmpty && _isConnected && !_isCallStarted) {
    //     _isCallStarted = true;
    //     ref.read(callTimerProvider.notifier).start();
    //   }
    // });

    _muteSub = _service.muteStateStream.listen((m) {
      setState(() => _isMuted = m);
    });
  }

  Future<void> _toggleMute() async {
    await _service.toggleMicrophone();
  }

  Future<void> _endCall() async {
    if (!mounted) return;

    ref.read(callTimerProvider.notifier).reset();

    await _service.disconnect();

    if (mounted) Navigator.pop(context);
  }

  // Future<void> _endCall() async {
  //   ref.read(callTimerProvider.notifier).reset();
  //   await _service.disconnect();
  //
  //   if (mounted) Navigator.pop(context);
  // }

  // ================== UI ==================

  @override
  Widget build(BuildContext context) {
    final callTimerProvider = StateNotifierProvider<CallTimerNotifier, int>((
      ref,
    ) {
      return CallTimerNotifier();
    });
    // final callTimerProvider = StateNotifierProvider<CallTimerNotifier, int>((
    //   ref,
    // ) {
    //   return CallTimerNotifier();
    // });

    final timerNotifier = ref.read(callTimerProvider.notifier);
    ref.watch(callTimerProvider);

    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _TopBar(onEnd: _endCall),

            const SizedBox(height: 24),

            _GlowingAvatar(glowCtrl: _glowCtrl, size: size),

            const SizedBox(height: 28),

            _NameTimer(timerNotifier: timerNotifier),

            const SizedBox(height: 24),

            SizedBox(
              height: 64,
              child: _AnimatedWaveform(controller: _waveCtrl),
            ),

            const Spacer(),

            /// 🔥 Dynamic status
            _StatusPill(isConnected: _isConnected, isStarted: _isCallStarted),

            const SizedBox(height: 28),

            _BottomControls(
              isMuted: _isMuted,
              onMute: _toggleMute,
              onEnd: _endCall,
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class CallTimerNotifier extends StateNotifier<int> {
  CallTimerNotifier() : super(0);

  Timer? _timer;

  void start() {
    _timer?.cancel();

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      state++;
    });
  }

  void reset() {
    _timer?.cancel();
    state = 0;
  }

  String get formatted {
    final min = (state ~/ 60).toString().padLeft(2, '0');
    final sec = (state % 60).toString().padLeft(2, '0');
    return "$min:$sec";
  }
}

class _TopBar extends StatelessWidget {
  final VoidCallback onEnd;

  const _TopBar({required this.onEnd});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: onEnd,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.chevron_left, color: Colors.white),
            ),
          ),
          const Spacer(),
          Image.asset(Graphics.appLogo, scale: 5),
          const Spacer(),
          Row(
            children: const [
              _CircleIconButton(icon: Icons.volume_up_rounded),
              SizedBox(width: 10),
              _CircleIconButton(icon: Icons.more_horiz),
            ],
          ),
        ],
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  const _CircleIconButton({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: Colors.white),
    );
  }
}

class _GlowingAvatar extends StatelessWidget {
  final AnimationController glowCtrl;
  final Size size;

  const _GlowingAvatar({required this.glowCtrl, required this.size});

  @override
  Widget build(BuildContext context) {
    final avatarSize = size.width * 0.45;

    return AnimatedBuilder(
      animation: glowCtrl,
      builder: (_, __) {
        final glow = glowCtrl.value;
        return SizedBox(
          width: avatarSize + 24,
          height: avatarSize + 24,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Outer glow halo
              Container(
                width: avatarSize + 24,
                height: avatarSize + 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Color.lerp(
                        const Color(0x88FF1493),
                        const Color(0x88FF6B35),
                        glow,
                      )!,
                      blurRadius: 28 + glow * 18,
                      spreadRadius: 4 + glow * 6,
                    ),
                  ],
                ),
              ),

              // Neon ring border
              Container(
                width: avatarSize + 8,
                height: avatarSize + 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: SweepGradient(
                    colors: [
                      const Color(0xFFFF69B4),
                      const Color(0xFFFF1493),
                      const Color(0xFFFF6347),
                      const Color(0xFFFF69B4),
                    ],
                    transform: GradientRotation(glow * 2 * pi),
                  ),
                ),
              ),

              // Avatar circle
              Container(
                width: avatarSize,
                height: avatarSize,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFF2A0A20),
                ),
                clipBehavior: Clip.antiAlias,
                child: const _AvatarPlaceholder(),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Replace this with Image.asset('assets/kate.jpg') when you have the image
class _AvatarPlaceholder extends StatelessWidget {
  const _AvatarPlaceholder();

  @override
  Widget build(BuildContext context) {
    // TODO: Replace with → Image.asset('assets/images/kate.jpg', fit: BoxFit.cover)
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF5C1A3A), Color(0xFF2A0A20)],
        ),
      ),
      child: const Icon(Icons.person, size: 80, color: Color(0x66FFFFFF)),
    );
  }
}

// ─────────────────────────────────────────────
//  NAME + TIMER
// ─────────────────────────────────────────────

class _NameTimer extends ConsumerWidget {
  final CallTimerNotifier timerNotifier;

  const _NameTimer({required this.timerNotifier});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(callTimerProvider);

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Kate',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(width: 8),
            const Text('🩷', style: TextStyle(fontSize: 22)),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          timerNotifier.formatted,
          style: const TextStyle(
            fontSize: 20,
            color: Colors.white,
            fontWeight: FontWeight.w400,
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  ANIMATED WAVEFORM
// ─────────────────────────────────────────────

class _AnimatedWaveform extends StatelessWidget {
  final AnimationController controller;
  const _AnimatedWaveform({required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) {
        return CustomPaint(
          painter: _WaveformPainter(controller.value),
          size: const Size(double.infinity, 64),
        );
      },
    );
  }
}

class _WaveformPainter extends CustomPainter {
  final double t;
  static const _barCount = 40;

  _WaveformPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final barWidth = size.width / (_barCount * 1.6);
    final spacing = size.width / _barCount;
    final centerY = size.height / 2;

    for (int i = 0; i < _barCount; i++) {
      final phase = (i / _barCount) * 2 * pi;
      final wave1 = sin(phase * 3 + t * 2 * pi);
      final wave2 = sin(phase * 5 + t * 2 * pi * 1.3 + 1.2);
      final combined = (wave1 * 0.6 + wave2 * 0.4).abs();

      final minH = size.height * 0.12;
      final maxH = size.height * 0.88;
      final barH = minH + combined * (maxH - minH);

      final x = i * spacing + spacing / 2;

      // Color gradient per bar position
      final progress = i / _barCount;
      final color = Color.lerp(
        const Color(0xFFFF1493),
        const Color(0xFFFF6347),
        progress,
      )!;

      final paint = Paint()
        ..color = color.withValues(alpha: 0.85)
        ..style = PaintingStyle.fill
        ..strokeCap = StrokeCap.round;

      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(x, centerY),
          width: barWidth,
          height: barH,
        ),
        const Radius.circular(4),
      );
      canvas.drawRRect(rect, paint);
    }
  }

  @override
  bool shouldRepaint(_WaveformPainter old) => old.t != t;
}

// ─────────────────────────────────────────────
//  STATUS PILL
// ─────────────────────────────────────────────
class _StatusPill extends StatelessWidget {
  final bool isConnected;
  final bool isStarted;

  const _StatusPill({required this.isConnected, required this.isStarted});

  @override
  Widget build(BuildContext context) {
    String text;

    if (!isConnected) {
      text = "Connecting...";
    } else if (!isStarted) {
      text = "Waiting for user...";
    } else {
      text = "You are now connected";
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(text, style: const TextStyle(color: Colors.white)),
    );
  }
}

class _BottomControls extends StatelessWidget {
  final bool isMuted;
  final VoidCallback onMute;
  final VoidCallback onEnd;

  const _BottomControls({
    required this.isMuted,
    required this.onMute,
    required this.onEnd,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _btn(
            icon: isMuted ? Icons.mic_off : Icons.mic,
            label: isMuted ? "Unmute" : "Mute",
            onTap: onMute,
          ),

          _btn(
            icon: Icons.call_end,
            label: "End",
            color: Colors.red,
            onTap: onEnd,
          ),
        ],
      ),
    );
  }

  Widget _btn({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color color = Colors.white,
  }) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color == Colors.red ? color : color.withValues(alpha: 0.2),
            ),
            child: Icon(
              icon,
              color: color == Colors.red ? Colors.white : color,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(color: Colors.white)),
      ],
    );
  }
}

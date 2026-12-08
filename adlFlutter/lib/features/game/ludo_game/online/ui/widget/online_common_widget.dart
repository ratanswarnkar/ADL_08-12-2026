// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../constant/game_helper/game_helper.dart';
import '../../../constant/model/player.dart';
import '../../../repo/model/buy_coins_list_model.dart';
import '../../../res/const_text.dart';
import 'ludo_package_chip.dart';
import '../../../shared_common_widget/animation/animation_ludo_home_screen_common.dart';

// ════════════════════════════════════════════════════════════════
// SHARED WIDGETS
// ════════════════════════════════════════════════════════════════

Widget onlinePlayerAvatarChild({
  required String? avatarUrl,
  required String fallbackInitial,
  required Color tintColor,
  required double size,
}) {
  final url = avatarUrl?.trim() ?? '';
  if (url.isNotEmpty) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: CachedImage(
        imageUrl: url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorWidget: _onlinePlayerInitialAvatar(
          fallbackInitial,
          tintColor,
          size,
        ),
      ),
    );
  }
  return _onlinePlayerInitialAvatar(fallbackInitial, tintColor, size);
}

Widget _onlinePlayerInitialAvatar(
  String fallbackInitial,
  Color tintColor,
  double size,
) {
  return Center(
    child: ConstText(
      text: fallbackInitial.isNotEmpty ? fallbackInitial[0].toUpperCase() : '?',
      color: tintColor,
      fontSize: size * 0.38,
      fontWeight: FontWeight.w900,
    ),
  );
}

// ── OnlineTopBar ──────────────────────────────────────────────
class OnlineTopBar extends StatelessWidget {
  final VoidCallback onBack;
  final bool isConnected;
  final AnimationController pulseAnim;

  const OnlineTopBar({
    super.key,
    required this.onBack,
    required this.isConnected,
    required this.pulseAnim,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: onBack,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.4),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white24),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
          const Spacer(),
          AnimatedBuilder(
            animation: pulseAnim,
            builder: (_, __) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.3),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isConnected
                          ? Color.lerp(
                              Colors.greenAccent.shade400,
                              Colors.green,
                              pulseAnim.value,
                            )
                          : Colors.red,
                    ),
                  ),
                  const SizedBox(width: 6),
                  ConstText(
                    text: isConnected ? 'Connected' : 'Reconnecting...',
                    color: isConnected ? Colors.greenAccent : Colors.red,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── OnlineGoldTitle ───────────────────────────────────────────
class OnlineGoldTitle extends StatelessWidget {
  const OnlineGoldTitle({super.key});

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (b) => const LinearGradient(
        colors: [Color(0xFFFFD700), Color(0xFFFFA000), Color(0xFFFFD700)],
      ).createShader(b),
      child: ConstText(
        text: 'ONLINE MULTIPLAYER',
        color: Colors.white,
        fontSize: 22,
        fontWeight: FontWeight.w900,
        letterSpacing: 1.5,
      ),
    );
  }
}

// ── OnlineGameModeTable ───────────────────────────────────────
class OnlineGameModeTable extends StatelessWidget {
  final int entryAmount;
  const OnlineGameModeTable({super.key, required this.entryAmount});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.35),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white12),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(10),
                ),
              ),
              child: const Row(
                children: [
                  Expanded(
                    child: ConstText(
                      text: 'Game Mode',
                      textAlign: TextAlign.center,
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  Expanded(
                    child: ConstText(
                      text: 'Entry Amount',
                      textAlign: TextAlign.center,
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  const Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ConstText(text: '🏆', fontSize: 16),
                        SizedBox(width: 6),
                        ConstText(
                          text: 'Classic',
                          color: Color(0xFFFFD700),
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: LudoPackageEntryLabel(
                        amount: entryAmount,
                        fontSize: 15,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── OnlineLudoLogo ────────────────────────────────────────────
class OnlineLudoLogo extends StatefulWidget {
  const OnlineLudoLogo({super.key});

  @override
  State<OnlineLudoLogo> createState() => _OnlineLudoLogoState();
}

class _OnlineLudoLogoState extends State<OnlineLudoLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) => Transform.translate(
        offset: Offset(0, -4 * _c.value),
        child: const Text('🎲', style: TextStyle(fontSize: 52)),
      ),
    );
  }
}

// ── OnlinePlayerAvatar ────────────────────────────────────────
class OnlinePlayerAvatar extends StatelessWidget {
  final Player? player;
  final String fallbackName;
  final AnimationController glowAnim;
  final double size;

  const OnlinePlayerAvatar({
    super.key,
    required this.player,
    required this.fallbackName,
    required this.glowAnim,
    this.size = 100,
  });

  @override
  Widget build(BuildContext context) {
    final Color baseColor = (player != null)
        ? GameHelper.uiColorFromPlayerColor(player!.color)
        : Colors.blueAccent;

    return AnimatedBuilder(
      animation: glowAnim,
      builder: (_, __) {
        if (player == null) return const SizedBox();

        final String name = player!.isLocalPlayer
            ? 'You'
            : (player!.name.isEmpty ? fallbackName : player!.name);
        final playerColor = GameHelper.uiColorFromPlayerColor(player!.color);
        return Column(
          children: [
            Stack(
              children: [
                Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Color.lerp(
                        playerColor.withOpacity(0.4),
                        playerColor,
                        glowAnim.value,
                      )!,
                      width: 2.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: playerColor.withOpacity(
                          0.25 + glowAnim.value * 0.25,
                        ),
                        blurRadius: 16,
                      ),
                    ],
                    color: playerColor.withOpacity(0.2),
                  ),
                  child: onlinePlayerAvatarChild(
                    avatarUrl: player!.avatarUrl,
                    fallbackInitial: name,
                    tintColor: playerColor,
                    size: size,
                  ),
                ),

                if (player?.isHost == true)
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 2),
                      decoration: BoxDecoration(
                        color: Color(0xFFFFD700).withOpacity(0.9),
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(10),
                          bottomRight: Radius.circular(10),
                        ),
                      ),
                      child: ConstText(
                        text: 'HOST',
                        textAlign: TextAlign.center,
                        color: Colors.black,
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: 6),
            ConstText(
              text: name,
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ],
        );
      },
    );
  }
}

// ── OnlineTreasureChest ───────────────────────────────────────
class OnlineTreasureChest extends StatelessWidget {
  final AnimationController anim;
  const OnlineTreasureChest({super.key, required this.anim});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: anim,
      builder: (_, __) => Transform.scale(
        scale: 1.0 + anim.value * 0.06,
        child: const ConstText(text: '💰', fontSize: 48),
      ),
    );
  }
}

// ── OnlinePlayerSlot ──────────────────────────────────────────
class OnlinePlayerSlot extends StatelessWidget {
  final Player? player;
  final double size;
  final String roomCode;

  const OnlinePlayerSlot({
    super.key,
    required this.player,
    required this.roomCode,
    this.size = 80,
  });

  void _openShareSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _ShareOptionSheet(roomCode: roomCode),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (player == null) {
      return GestureDetector(
        onTap: () {
          _openShareSheet(context);
        },
        child: Column(
          children: [
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.white.withOpacity(0.3),
                  width: 1.5,
                ),
              ),
              child: Icon(
                Icons.person_add_rounded,
                color: Colors.white,
                size: size * 0.38,
              ),
            ),
            const SizedBox(height: 4),
            ConstText(
              text: 'Waiting...',
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ],
        ),
      );
    }

    final color = GameHelper.uiColorFromPlayerColor(player!.color);
    return Column(
      children: [
        Stack(
          children: [
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: color.withOpacity(0.6), width: 2),
                boxShadow: [
                  BoxShadow(color: color.withOpacity(0.3), blurRadius: 10),
                ],
              ),
              child: onlinePlayerAvatarChild(
                avatarUrl: player!.avatarUrl,
                fallbackInitial: player!.name,
                tintColor: color,
                size: size,
              ),
            ),
            if (player!.isReady)
              Positioned(
                top: 4,
                right: 4,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: const BoxDecoration(
                    color: Colors.greenAccent,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    size: 12,
                    color: Colors.black,
                  ),
                ),
              ),
            if (player!.isHost)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFD700).withOpacity(0.9),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(10),
                      bottomRight: Radius.circular(10),
                    ),
                  ),
                  child: ConstText(
                    text: 'HOST',
                    textAlign: TextAlign.center,
                    color: Colors.black,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        SizedBox(
          width: size,
          child: ConstText(
            text: player!.name,
            textAlign: TextAlign.center,
            color: Colors.white70,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            overflow: TextOverflow.ellipsis,
            maxLine: 1,
          ),
        ),
      ],
    );
  }
}

class OnlineRoomCodeBox extends StatefulWidget {
  final String roomCode;
  const OnlineRoomCodeBox({super.key, required this.roomCode});

  @override
  State<OnlineRoomCodeBox> createState() => _OnlineRoomCodeBoxState();
}

class _OnlineRoomCodeBoxState extends State<OnlineRoomCodeBox> {
  bool _copied = false;

  void _copy() {
    Clipboard.setData(ClipboardData(text: widget.roomCode));
    setState(() => _copied = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white, size: 16),
            SizedBox(width: 8),
            ConstText(text: 'Room code copied!'),
          ],
        ),
        backgroundColor: Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  // ── Share icon tap → premium bottom sheet ──
  void _openShareSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _ShareOptionSheet(roomCode: widget.roomCode),
    );
  }

  // ── WhatsApp icon tap → whatsapp directly ──
  void _openWhatsAppSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _ShareOptionSheet(
        roomCode: widget.roomCode,
        openWhatsAppDirectly: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.2), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFFD700).withOpacity(0.08),
              blurRadius: 20,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Column(
          children: [
            // ── Code Row ──────────────────────────────────
            Row(
              children: [
                const ConstText(
                  text: 'Room Code : ',
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),

                // ✅ AnimatedShimmerText on the code
                AnimatedShimmerText(
                  text: widget.roomCode,
                  style: const TextStyle(
                    color: Color(0xFFFFD700),
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                  ),
                ),

                const Spacer(),

                // Copy button
                GestureDetector(
                  onTap: _copy,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: _copied
                          ? Colors.green.withOpacity(0.3)
                          : Colors.white.withOpacity(0.12),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _copied ? Colors.greenAccent : Colors.white24,
                      ),
                    ),
                    child: Icon(
                      _copied ? Icons.check_rounded : Icons.copy_rounded,
                      color: _copied ? Colors.greenAccent : Colors.white70,
                      size: 16,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 3),

            ConstText(
              text: 'Share this room code with friends and ask them to join',
              textAlign: TextAlign.center,
              color: Colors.white60,
              fontSize: 11,
              letterHeight: 1.3,
            ),

            const SizedBox(height: 07),

            // ── Bottom Icons row ──────────────────────────
            // Tap pe share sheet opens
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // ── Share Icon ──
                PremiumPressEffect(
                  onTap: _openShareSheet,
                  glowColor: const Color(0xFF1E88E5),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E88E5).withOpacity(0.15),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF1E88E5).withOpacity(0.5),
                        width: 1.5,
                      ),
                    ),
                    child: const Icon(
                      Icons.share_rounded,
                      color: Color(0xFF64B5F6),
                      size: 22,
                    ),
                  ),
                ),

                const SizedBox(width: 20),

                // ── WhatsApp Icon ──
                PremiumPressEffect(
                  onTap: _openWhatsAppSheet,
                  glowColor: const Color(0xFF25D366),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFF25D366).withOpacity(0.15),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF25D366).withOpacity(0.5),
                        width: 1.5,
                      ),
                    ),
                    child: const Icon(
                      Icons.chat_rounded,
                      color: Color(0xFF25D366),
                      size: 22,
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
}

// ════════════════════════════════════════════════════════════════
// _ShareOptionSheet — Premium bottom sheet
//
// Opens when share or whatsapp icon is tapped
// Shows: Copy Code, Share, WhatsApp options with premium feel
// ════════════════════════════════════════════════════════════════
class _ShareOptionSheet extends StatefulWidget {
  final String roomCode;
  final bool openWhatsAppDirectly;

  const _ShareOptionSheet({
    required this.roomCode,
    this.openWhatsAppDirectly = false,
  });

  @override
  State<_ShareOptionSheet> createState() => _ShareOptionSheetState();
}

class _ShareOptionSheetState extends State<_ShareOptionSheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entryCtrl;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;
  bool _codeCopied = false;

  @override
  void initState() {
    super.initState();
    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _fadeAnim = CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut));
    _entryCtrl.forward();

    // Direct WhatsApp tap
    if (widget.openWhatsAppDirectly) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _shareWhatsApp());
    }
  }

  @override
  void dispose() {
    _entryCtrl.dispose();
    super.dispose();
  }

  void _copyCode() {
    Clipboard.setData(ClipboardData(text: widget.roomCode));
    setState(() => _codeCopied = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _codeCopied = false);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white, size: 16),
            SizedBox(width: 8),
            ConstText(text: 'Room code copied!'),
          ],
        ),
        backgroundColor: Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _shareGeneral() {
    Share.share(
      '🎲 Join my Ludo game!\nRoom Code: ${widget.roomCode}\nDownload the app and join now!',
      subject: 'Ludo Game Invite',
    );
  }

  void _shareWhatsApp() async {
    final msg = Uri.encodeComponent(
      '🎲 Join my Ludo game!\nRoom Code: *${widget.roomCode}*\nDownload app and join now!',
    );
    final url = Uri.parse('https://wa.me/?text=$msg');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnim,
      child: SlideTransition(
        position: _slideAnim,
        child: Container(
          padding: EdgeInsets.fromLTRB(
            20,
            0,
            20,
            MediaQuery.of(context).padding.bottom + 20,
          ),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF1A1A2E), Color(0xFF0D0D1A)],
            ),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: 20),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // ── Title + code pill ──────────────────────
              if (widget.roomCode.isNotEmpty)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const ConstText(
                      text: 'Share  ',
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                    if (widget.roomCode.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1565C0),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.white24),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF1E88E5).withOpacity(0.3),
                              blurRadius: 12,
                            ),
                          ],
                        ),
                        child: AnimatedShimmerText(
                          text: widget.roomCode,
                          style: const TextStyle(
                            color: Color(0xFFFFD700),
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 3,
                          ),
                        ),
                      ),
                  ],
                ),

              const SizedBox(height: 8),

              ConstText(
                text: 'Invite friends to join your room',
                color: Colors.white.withOpacity(0.4),
                fontSize: 12,
              ),

              SizedBox(height: 24),

              // ── Share Options ──────────────────────────
              _buildOption(
                icon: _codeCopied ? Icons.check_rounded : Icons.copy_rounded,
                iconColor: _codeCopied ? Colors.greenAccent : Colors.white,
                bgColor: _codeCopied
                    ? Colors.green.withOpacity(0.1)
                    : Colors.white.withOpacity(0.08),
                borderColor: _codeCopied
                    ? Colors.greenAccent.withOpacity(0.5)
                    : Colors.white.withOpacity(0.12),
                label: _codeCopied ? 'Copied!' : 'Copy Room Code',
                subtitle: 'Copy code to clipboard',
                glowColor: Colors.green,
                onTap: _copyCode,
              ),

              const SizedBox(height: 10),

              _buildOption(
                icon: Icons.share_rounded,
                iconColor: const Color(0xFF64B5F6),
                bgColor: const Color(0xFF1E88E5).withOpacity(0.12),
                borderColor: const Color(0xFF1E88E5).withOpacity(0.3),
                label: 'Share Invite',
                subtitle: 'Share via any app',
                glowColor: const Color(0xFF1E88E5),
                onTap: () {
                  Navigator.pop(context);
                  _shareGeneral();
                },
              ),

              const SizedBox(height: 10),

              _buildOption(
                icon: Icons.chat_rounded,
                iconColor: const Color(0xFF25D366),
                bgColor: const Color(0xFF25D366).withOpacity(0.1),
                borderColor: const Color(0xFF25D366).withOpacity(0.3),
                label: 'Share on WhatsApp',
                subtitle: 'Send directly via WhatsApp',
                glowColor: const Color(0xFF25D366),
                onTap: () {
                  Navigator.pop(context);
                  _shareWhatsApp();
                },
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOption({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required Color borderColor,
    required String label,
    required String subtitle,
    required Color glowColor,
    required VoidCallback onTap,
  }) {
    return PremiumPressEffect(
      onTap: onTap,
      glowColor: glowColor,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          // color: bgColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Row(
          children: [
            // Icon circle
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.12),
                shape: BoxShape.circle,
                border: Border.all(color: iconColor.withOpacity(0.3)),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),

            const SizedBox(width: 14),

            // Label + subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ConstText(
                    text: label,
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                  SizedBox(height: 2),
                  ConstText(
                    text: subtitle,
                    color: Colors.white.withOpacity(0.4),
                    fontSize: 11,
                  ),
                ],
              ),
            ),

            Icon(
              Icons.chevron_right_rounded,
              color: Colors.white.withOpacity(0.3),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

// ── OnlineWaitingIndicator ────────────────────────────────────
class OnlineWaitingIndicator extends StatelessWidget {
  final int joinedCount;
  final int totalCount;
  final AnimationController pulseAnim;

  const OnlineWaitingIndicator({
    super.key,
    required this.joinedCount,
    required this.totalCount,
    required this.pulseAnim,
  });

  @override
  Widget build(BuildContext context) {
    if (joinedCount >= totalCount) {
      return const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_circle_rounded, color: Colors.greenAccent, size: 18),
          SizedBox(width: 6),
          ConstText(
            text: 'All players joined!',
            color: Colors.greenAccent,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ],
      );
    }

    return AnimatedBuilder(
      animation: pulseAnim,
      builder: (_, __) => Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color.lerp(
                    Colors.white38,
                    Colors.white,
                    pulseAnim.value,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ConstText(
                text: '$joinedCount / $totalCount players joined',
                color: Color.lerp(
                  const Color(0xFFFFD700).withOpacity(0.6),
                  const Color(0xFFFFD700),
                  pulseAnim.value,
                ),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── OnlineSearchingText ───────────────────────────────────────
class OnlineSearchingText extends StatelessWidget {
  final AnimationController blinkAnim;
  const OnlineSearchingText({super.key, required this.blinkAnim});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: blinkAnim,
      builder: (_, __) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Color.lerp(
                Colors.white30,
                const Color(0xFFFFD700),
                blinkAnim.value,
              ),
            ),
          ),
          const SizedBox(width: 8),
          ConstText(
            text: 'SEARCHING FOR PLAYERS...',
            color: Color.lerp(
              const Color(0xFFFFD700).withOpacity(0.5),
              const Color(0xFFFFD700),
              blinkAnim.value,
            ),
            fontSize: 14,
            fontWeight: FontWeight.w900,
            letterSpacing: 1,
          ),
        ],
      ),
    );
  }
}

// ── OnlineTimerBox ────────────────────────────────────────────
class OnlineTimerBox extends StatelessWidget {
  final String timerText;
  const OnlineTimerBox({super.key, required this.timerText});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.35),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.15)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const ConstText(text: '⏱', fontSize: 18),
          const SizedBox(width: 8),
          ConstText(
            text: timerText,
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
          ),
        ],
      ),
    );
  }
}

// ── OnlinePlayerCountSelector ─────────────────────────────────
class OnlinePlayerCountSelector extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onChanged;

  const OnlinePlayerCountSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ConstText(
          text: 'PLAYERS',
          color: Colors.white.withOpacity(0.5),
          fontSize: 11,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.5,
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [2, 3, 4].map((count) {
            final sel = selected == count;
            return GestureDetector(
              onTap: () => onChanged(count),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 6),
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: sel
                      ? const LinearGradient(
                          colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
                        )
                      : null,
                  color: sel ? null : Colors.white.withOpacity(0.1),
                  border: Border.all(
                    color: sel
                        ? Colors.transparent
                        : Colors.white.withOpacity(0.2),
                    width: 1.5,
                  ),
                  boxShadow: sel
                      ? [
                          BoxShadow(
                            color: const Color(0xFFFFD700).withOpacity(0.4),
                            blurRadius: 12,
                          ),
                        ]
                      : [],
                ),
                child: ConstText(
                  text: '${count}P',
                  color: sel ? Colors.black : Colors.white70,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                  letterSpacing: 1,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

// ════════════════════════════════════════════════════════════════
// SHEET WIDGETS — OnlineFriendsSheet
// ════════════════════════════════════════════════════════════════

class OnlineSheetTabBtn extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const OnlineSheetTabBtn({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(
                  colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
                )
              : null,
          color: isSelected ? null : Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? Colors.transparent
                : Colors.white.withOpacity(0.2),
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFFFFD700).withOpacity(0.3),
                    blurRadius: 10,
                  ),
                ]
              : [],
        ),
        child: ConstText(
          text: label,
          color: isSelected ? Colors.black : Colors.white70,
          fontWeight: FontWeight.w800,
          fontSize: 13,
        ),
      ),
    );
  }
}

class OnlineSheetSectionLabel extends StatelessWidget {
  final String label;
  const OnlineSheetSectionLabel({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        color: Colors.white.withOpacity(0.5),
        fontSize: 11,
        fontWeight: FontWeight.w900,
        letterSpacing: 1.5,
      ),
    );
  }
}

class OnlineSheetNameField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const OnlineSheetNameField({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        decoration: InputDecoration(
          hintText: 'Enter your name',
          hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
          prefixIcon: Icon(
            Icons.person_rounded,
            color: Colors.white.withOpacity(0.4),
            size: 20,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
      ),
    );
  }
}

class OnlineSheetRoomCodeField extends StatelessWidget {
  final TextEditingController controller;
  // final ValueChanged<String> onChanged;

  const OnlineSheetRoomCodeField({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1565C0).withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF1E88E5).withOpacity(0.5)),
      ),
      child: TextField(
        controller: controller,
        // onChanged: (v) => onChanged(),
        // textCapitalization: TextCapitalization.characters,
        textCapitalization: TextCapitalization.none, // ← yeh add karo

        maxLength: 6,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.text,
        style: const TextStyle(
          color: Color(0xFFFFD700),
          fontSize: 28,
          fontWeight: FontWeight.w900,
          letterSpacing: 6,
        ),
        decoration: InputDecoration(
          hintText: 'XXXXXX',
          hintStyle: TextStyle(
            color: Colors.white.withOpacity(0.2),
            fontSize: 28,
            fontWeight: FontWeight.w900,
            letterSpacing: 6,
          ),
          counterText: '',
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
      ),
    );
  }
}

class OnlineSheetAmountChips extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onSelect;
  final List<BetValueModel> amounts;
  final bool lightSurface;

  const OnlineSheetAmountChips({
    super.key,
    required this.selected,
    required this.onSelect,
    required this.amounts,
    this.lightSurface = false,
  });

  int _parseAmount(dynamic amount) {
    if (amount == null) return 0;
    if (amount is int) return amount;
    if (amount is double) return amount.round();
    if (amount is String) {
      return double.tryParse(amount)?.toInt() ?? 0;
    }
    return double.tryParse(amount.toString())?.toInt() ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: amounts.map((pack) {
        final amt = _parseAmount(pack.amount);
        final sel = selected == amt;

        return GestureDetector(
          onTap: () => onSelect(amt),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              gradient: sel
                  ? const LinearGradient(
                      colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
                    )
                  : null,
              color: sel
                  ? null
                  : (lightSurface
                        ? Colors.black.withOpacity(0.05)
                        : Colors.white.withOpacity(0.08)),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: sel
                    ? Colors.transparent
                    : (lightSurface
                          ? Colors.black26
                          : Colors.white.withOpacity(0.2)),
              ),
            ),
            child: LudoPackageChipLabel(
              amount: amt,
              selected: sel,
              textColor: lightSurface ? Colors.black87 : Colors.white70,
            ),
          ),
        );
      }).toList(),
    );
  }
}

class OnlineSheetInfoCard extends StatelessWidget {
  final String icon;
  final String title;
  final String subtitle;

  const OnlineSheetInfoCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          ConstText(text: icon, fontSize: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ConstText(
                  text: title,
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
                const SizedBox(height: 2),
                ConstText(
                  text: subtitle,
                  color: Colors.white54,
                  fontSize: 11,
                  letterHeight: 1.3,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class OnlineSheetActionBtn extends StatelessWidget {
  final String label;
  final bool enabled;
  final VoidCallback onTap;
  final bool isLoading;

  const OnlineSheetActionBtn({
    super.key,
    required this.label,
    required this.enabled,
    required this.onTap,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: PremiumPressEffect(
        onTap: (enabled && !(isLoading ?? false)) ? onTap : () {},
        glowColor: enabled ? const Color(0xFFFFD700) : Colors.transparent,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 54,
          decoration: BoxDecoration(
            gradient: enabled
                ? const LinearGradient(
                    colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
                  )
                : LinearGradient(
                    colors: [
                      Colors.white.withOpacity(0.12),
                      Colors.white.withOpacity(0.05),
                    ],
                  ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: enabled
                  ? Colors.transparent
                  : Colors.white.withOpacity(0.25),
            ),
          ),
          child: Center(
            child: (isLoading ?? false)
                ? SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.black,
                    ),
                  )
                : ConstText(
                    text: label,
                    color: enabled ? Colors.black : Colors.white38,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
          ),
        ),
      ),
    );
  }
}

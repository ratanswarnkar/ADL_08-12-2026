// ignore_for_file: deprecated_member_use

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/features/game/ludo_game/ui/provider/profile_provider.dart';
import 'package:grandMastii/features/game/ludo_game/ui/widget/wallet_sheet.dart';

import 'package:provider/provider.dart';

import '../../../profile/view/profile_screen.dart';
import '../online/provider/online_game_provider.dart';
import '../online/ui/widget/online_play_friend_sheet.dart';
import '../res/const_text.dart';
import '../shared_common_widget/animation/animation_ludo_home_screen_common.dart';
import '../shared_common_widget/common/exit_app_bottom_sheet.dart';

class LudoHomeScreen extends StatefulWidget {
  const LudoHomeScreen({super.key});

  @override
  State<LudoHomeScreen> createState() => _LudoHomeScreenState();
}

class _LudoHomeScreenState extends State<LudoHomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // context.read<ProfileProvider>().fetchCoinPacks();
      // context.read<ProfileProvider>().getCoinValueApi();
    });
  }

  final List<_CardData> _cards = [
    _CardData(
      label: 'Play Friends',
      imagePath: 'assets/uiImage/four.png',
      accentColor: const Color(0xFF2255DD),
    ),

    // _CardData(
    //   label: 'Play Online',
    //   imagePath: 'assets/uiImage/four.png',
    //   accentColor: const Color(0xFF2255DD),
    // ),
    _CardData(
      label: 'Play Offline',
      imagePath: 'assets/uiImage/one.png',
      accentColor: const Color(0xFFFFB300),
    ),

    _CardData(
      label: 'Play Computer',
      imagePath: 'assets/uiImage/four.png',
      accentColor: const Color(0xFFEA55FF),
    ),
  ];

  final List<String> _tickers = [
    '🏆  Rahul won 5 games in a row!',
    '🎲  Priya rolled 6 six times!',
    '⚡  New record: game in 4 mins',
    '🔥  200 games played today!',
    '👑  Amit reached King rank!',
  ];

  void _onCardTap(BuildContext context, int index) {
    if (index == 0) {
      // Play Online
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => ChangeNotifierProvider.value(
          value: context.read<OnlineGameProvider>(),
          child: OnlineFriendsSheet(),
        ),
      );

      // Navigator.push(context, CupertinoPageRoute(builder: (context)=>VoiceCallTestScreen()));
    }
    //
    //
    // if (index == 1) {
    //   // Offline
    //   showModalBottomSheet(
    //     context: context,
    //     isScrollControlled: true,
    //     backgroundColor: Colors.transparent,
    //     builder: (_) => ChangeNotifierProvider.value(
    //       value: context.read<SetupProvider>(),
    //       child: const SetupOfflinePlayerSelectBottomSheet(gameMode: GameMode.offline),
    //     ),
    //   );
    // }else if(index==2){
    //   showModalBottomSheet(
    //     context: context,
    //     isScrollControlled: true,
    //     backgroundColor: Colors.transparent,
    //     builder: (_) => ChangeNotifierProvider.value(
    //       value: context.read<SetupProvider>(),
    //       child: PlayWithComputerSheet(),
    //     ),
    //   );
    //
    // }

    // index 0 = online → future
  }

  void _showExitSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const ExitAppBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final profileProvider = Provider.of<ProfileProvider>(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        /// exit popup
        _showExitSheet();
      },
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/uiImage/ludobg.png'),
              fit: BoxFit.fill,
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                _buildTopBar(),

                // ── HEADER: Crown + LUDO KING title ──
                _buildHeader(),

                _buildStatsRow(size, profileProvider),

                SizedBox(height: ScreenSize.height * 0.011),

                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            children: [
                              Container(
                                width: 3,
                                height: 16,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFD700),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(width: 8),
                              ConstText(
                                text: 'CHOOSE YOUR MODE',
                                color: Colors.white.withAlpha(160),
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 2,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: ScreenSize.height * 0.013),

                        Expanded(
                          child: GridView.count(
                            crossAxisCount: 2,
                            crossAxisSpacing: 20,
                            mainAxisSpacing: 20,
                            physics: const NeverScrollableScrollPhysics(),
                            children: List.generate(_cards.length, (i) {
                              return AnimatedFloat(
                                // animation: _floatAnims[i],
                                // builder: (context, child) => Transform.translate(
                                //   offset: Offset(0, _floatAnims[i].value),
                                //   child: child,
                                // ),
                                child: ModeCard(
                                  label: _cards[i].label,
                                  imagePath: _cards[i].imagePath,
                                  accentColor: _cards[i].accentColor,
                                  onTap: () => _onCardTap(context, i),
                                ),
                              );
                            }),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ── TICKER ──
                _buildTicker(size),

                SizedBox(height: ScreenSize.height * 0.013),

                // ── BOTTOM BAR: Version + decorative ──
                _buildBottomBar(),

                SizedBox(height: ScreenSize.height * 0.013),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ────────────────────────────────────────────
  // HEADER
  // ────────────────────────────────────────────
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Column(
        children: [
          // Logo image
          Image.asset(
            'assets/uiImage/ludo_logo.png',
            width: ScreenSize.width * 0.28,
            height: ScreenSize.height * 0.1,
            fit: BoxFit.fill,
          ),
          const AnimatedShimmerText(
            text: "LUDO KING",
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w900,
              letterSpacing: 5,
            ),
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _dot(4, const Color(0xFFFFD700).withAlpha(80)),
              const SizedBox(width: 4),
              _dot(6, const Color(0xFFFFD700)),
              const SizedBox(width: 4),
              AnimatedRotationWidget(
                child: const ConstText(text: '🎲', fontSize: 30),
              ),
              const SizedBox(width: 4),
              _dot(6, const Color(0xFFFFD700)),
              const SizedBox(width: 4),
              _dot(4, const Color(0xFFFFD700).withAlpha(80)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _dot(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }

  // ────────────────────────────────────────────
  // STATS ROW
  // ────────────────────────────────────────────
  Widget _buildStatsRow(Size size, ProfileProvider profile) {
    final stats = [
      {'icon': '🎮', 'label': 'Games', 'value': '${profile.gamesPlayed}'},
      {'icon': '👥', 'label': 'Lost', 'value': '${profile.gamesLost ?? 0}'},
      {'icon': '🏆', 'label': 'Wins', 'value': '${profile.gamesWon}'},
      {'icon': '⭐', 'label': 'Level', 'value': 'Lv. ${profile.level ?? 1}'},
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.35),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: stats.map((stat) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ConstText(text: stat['icon']!, fontSize: 18),
                const SizedBox(height: 2),
                ConstText(
                  text: stat['value']!,
                  color: const Color(0xFFFFD700),
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
                ConstText(
                  text: stat['label']!,
                  color: Colors.white.withAlpha(90),
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  } // ────────────────────────────────────────────

  // TICKER
  // ────────────────────────────────────────────
  Widget _buildTicker(Size size) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withAlpha(80),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFFFD700).withAlpha(50),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // LIVE badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFFFFD700),
              borderRadius: BorderRadius.circular(6),
            ),
            child: ConstText(
              text: 'LIVE',
              color: Colors.black,
              fontSize: 9,
              fontWeight: FontWeight.w900,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(width: 10),

          Expanded(
            child: AutoTicker(
              messages: _tickers,
              style: TextStyle(
                color: Colors.white.withAlpha(200),
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ────────────────────────────────────────────
  // BOTTOM BAR
  // ────────────────────────────────────────────
  Widget _buildBottomBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ConstText(
            text: 'v1.0.0',
            color: Colors.white.withAlpha(120),
            fontSize: 11,
          ),
          Padding(
            padding: const EdgeInsets.only(left: 30.0),
            child: Row(
              children: [
                _colorDot(const Color(0xFFE53935)),
                const SizedBox(width: 4),
                _colorDot(const Color(0xFF43A047)),
                const SizedBox(width: 4),
                _colorDot(const Color(0xFF1E88E5)),
                const SizedBox(width: 4),
                _colorDot(const Color(0xFFFDD835)),
              ],
            ),
          ),
          ConstText(
            text: 'Made with ❤️',
            color: Colors.white.withAlpha(120),
            fontSize: 11,
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Consumer<ProfileProvider>(
      builder: (context, auth, _) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // ── Profile pill ──
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ProfileScreen()),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.45),
                    borderRadius: BorderRadius.circular(40),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.15),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFFFD700).withOpacity(0.2),
                          border: Border.all(
                            color: const Color(0xFFFFD700).withOpacity(0.6),
                            width: 1.5,
                          ),
                        ),
                        child: ClipOval(
                          child: auth.currentAvatarUrl.isNotEmpty
                              ? CachedNetworkImage(
                                  imageUrl: auth.currentAvatarUrl,
                                  fit: BoxFit.cover,
                                  placeholder: (_, __) => const Center(
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Color(0xFFFFD700),
                                    ),
                                  ),
                                  errorWidget: (_, __, ___) => const Icon(
                                    Icons.person,
                                    color: Colors.white54,
                                    size: 32,
                                  ),
                                )
                              : const Icon(
                                  Icons.person,
                                  color: Colors.white54,
                                  size: 32,
                                ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ConstText(
                            text: auth.userName.split(' ').first, // ✅
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                          ConstText(
                            text:
                                '${auth.gamesWon}/${auth.gamesPlayed} wins', // ✅
                            color: Colors.white.withAlpha(140),
                            fontSize: 10,
                          ),
                        ],
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: Colors.white.withAlpha(160),
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ),

              // ── Wallet pill ──
              GestureDetector(
                onTap: () {
                  //
                  // Navigator.push(context,
                  //     MaterialPageRoute(builder: (_) => const WalletScreen()));
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.45),
                    borderRadius: BorderRadius.circular(40),
                    border: Border.all(
                      color: const Color(0xFFFFD700).withOpacity(0.35),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFFFD700).withOpacity(0.2),
                        ),
                        child: const Center(
                          child: Text('🪙', style: TextStyle(fontSize: 15)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ConstText(
                            text: '${auth.coins}',
                            color: const Color(0xFFFFD700),
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                          ConstText(
                            text: 'coins',
                            color: Colors.white.withAlpha(140),
                            fontSize: 10,
                            letterHeight: 0,
                          ),
                        ],
                      ),
                      const SizedBox(width: 6),
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFFFD700).withOpacity(0.25),
                        ),
                        child: const Icon(
                          Icons.add,
                          color: Color(0xFFFFD700),
                          size: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _colorDot(Color color) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [BoxShadow(color: color.withOpacity(0.6), blurRadius: 4)],
      ),
    );
  }
}

class _CardData {
  final String label;
  final String imagePath;
  final Color accentColor;
  const _CardData({
    required this.label,
    required this.imagePath,
    required this.accentColor,
  });
}

class ModeCard extends StatelessWidget {
  final String label;
  final String imagePath;
  final Color accentColor;
  final VoidCallback onTap;

  const ModeCard({
    super.key,
    required this.label,
    required this.imagePath,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PremiumPressEffect(
      glowColor: accentColor,
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    accentColor.withAlpha(60),
                    Colors.black.withAlpha(140),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              bottom: 28,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 4),
                child: Image.asset(imagePath, fit: BoxFit.contain),
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 9,
                  horizontal: 12,
                ),
                color: accentColor.withAlpha(50),
                child: Center(
                  child: ConstText(
                    text: label.toUpperCase(),
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    maxLine: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

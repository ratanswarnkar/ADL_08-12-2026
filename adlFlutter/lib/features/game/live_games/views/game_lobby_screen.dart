import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routes/route_name.dart';
import '../../../../core/utils/assets_const.dart';
import '../../../profile/providers/local_user_provider.dart';
import '../../../settings/providers/wallet_provider.dart';

class GameLobbyScreen extends ConsumerStatefulWidget {
  const GameLobbyScreen({super.key});

  @override
  ConsumerState<GameLobbyScreen> createState() => _GameLobbyScreenState();
}

class _GameLobbyScreenState extends ConsumerState<GameLobbyScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final user = await ref.read(localUserProvider.future);
      if (user != null) {
        ref.read(walletControllerProvider.notifier).loadWallet(user.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final wallet = ref.watch(walletProvider);
    final goldsBalance = wallet?.gold ?? 0;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0B1D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF14122B),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => context.pop(),
        ),
        title: const Row(
          children: [
            Icon(Icons.sports_esports_rounded, color: Color(0xFFFFD700), size: 22),
            SizedBox(width: 8),
            Text(
              'Gaming Arena',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 18,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        actions: [
          // Golds Balance Pill
          GestureDetector(
            onTap: () => context.push(RoutePath.diamondGoldScreen, extra: 0),
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2E2254), Color(0xFF1B1438)],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFFFD700).withValues(alpha: 0.6), width: 1.2),
              ),
              child: Row(
                children: [
                  Image.asset(
                    Graphics.goldCoinIcon,
                    width: 18,
                    height: 18,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.monetization_on_rounded,
                      color: Color(0xFFFFD700),
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    goldsBalance.toString(),
                    style: const TextStyle(
                      color: Color(0xFFFFD700),
                      fontWeight: FontWeight.w900,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.add_circle_rounded, color: Color(0xFFFFD700), size: 16),
                ],
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero Banner
            _buildHeroBanner(),
            const SizedBox(height: 20),

            // Section Title
            const Text(
              'POPULAR LIVE GAMES',
              style: TextStyle(
                color: Color(0xFFFFD700),
                fontWeight: FontWeight.w900,
                fontSize: 14,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 12),

            // Game Cards
            _buildGameCard(
              title: 'Teen Patti Lucky 3',
              subtitle: 'Predict winning seat (A, B, C) — 37s real-time rounds',
              badgeText: 'LIVE 37s',
              badgeColor: const Color(0xFFFF1744),
              gradientColors: [const Color(0xFF311B92), const Color(0xFF1A237E)],
              icon: Icons.style_rounded,
              iconColor: const Color(0xFF64B5F6),
              multiplierText: '3.0x WIN',
              onTap: () => context.push(RoutePath.cardGameScreen),
            ),
            const SizedBox(height: 14),

            _buildGameCard(
              title: 'Greedy Roulette',
              subtitle: '8-Slot Fruit & Supercar Roulette with multiplier spin',
              badgeText: 'HOT 45x',
              badgeColor: const Color(0xFFFF6D00),
              gradientColors: [const Color(0xFF4A148C), const Color(0xFF880E4F)],
              icon: Icons.directions_car_filled_rounded,
              iconColor: const Color(0xFFFFD54F),
              multiplierText: 'Up to 45x',
              onTap: () => context.push(RoutePath.greedyGameScreen),
            ),
            const SizedBox(height: 14),

            _buildGameCard(
              title: 'Lucky Spin Wheel',
              subtitle: 'Fortune wheel — 100, 1K & 10K gold entry tiers',
              badgeText: 'INSTANT',
              badgeColor: const Color(0xFF00C853),
              gradientColors: [const Color(0xFF004D40), const Color(0xFF1B5E20)],
              icon: Icons.pie_chart_rounded,
              iconColor: const Color(0xFF69F0AE),
              multiplierText: 'Win Gifts',
              onTap: () => context.push(RoutePath.spinGameScreen),
            ),
            const SizedBox(height: 14),

            _buildGameCard(
              title: 'Lucky Dice Roll',
              subtitle: 'Predict High, Low, or Lucky 7 with fast instant rewards',
              badgeText: 'FAST',
              badgeColor: const Color(0xFF2979FF),
              gradientColors: [const Color(0xFF0D47A1), const Color(0xFF006064)],
              icon: Icons.casino_rounded,
              iconColor: const Color(0xFF40C4FF),
              multiplierText: '2.0x - 5.0x',
              onTap: () => context.push(RoutePath.diceGameScreen),
            ),
            const SizedBox(height: 24),

            // Fair Play Footer
            _buildFairPlayFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF512DA8), Color(0xFF311B92), Color(0xFF1A237E)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFFFD700).withValues(alpha: 0.5), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF512DA8).withValues(alpha: 0.4),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFD700),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'REAL-TIME ARENA',
                  style: TextStyle(
                    color: Color(0xFF21153B),
                    fontWeight: FontWeight.w900,
                    fontSize: 10,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const Icon(Icons.flash_on_rounded, color: Color(0xFFFFD700), size: 24),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'WIN HUGE REWARDS!',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 22,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Join live multiplayer tables, bet with golds, and withdraw instant payouts safely.',
            style: TextStyle(
              color: Colors.white70,
              fontWeight: FontWeight.w500,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameCard({
    required String title,
    required String subtitle,
    required String badgeText,
    required Color badgeColor,
    required List<Color> gradientColors,
    required IconData icon,
    required Color iconColor,
    required String multiplierText,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.15), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Icon Avatar
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: iconColor.withValues(alpha: 0.5), width: 1.5),
                  ),
                  child: Icon(icon, color: iconColor, size: 30),
                ),
                const SizedBox(width: 14),

                // Text Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: badgeColor,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              badgeText,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 9,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.w500,
                          fontSize: 11,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),

                // Play Action
                Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFD700).withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFFFD700), width: 1),
                      ),
                      child: Text(
                        multiplierText,
                        style: const TextStyle(
                          color: Color(0xFFFFD700),
                          fontWeight: FontWeight.w900,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: 32,
                      height: 32,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: Color(0xFF1B1438),
                        size: 22,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFairPlayFooter() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF121026),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: const Row(
        children: [
          Icon(Icons.verified_user_rounded, color: Color(0xFF00E676), size: 20),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Certified Provably Fair Engine. All rounds are settled automatically via ACID SQL smart ledger.',
              style: TextStyle(
                color: Colors.white54,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

/// Opens the unified Game Center bottom sheet modal matching the clean modern UI.
/// Returns the selected game key: 'card' | 'spin' | 'dice' | 'greedy' | 'ludo' | 'chess', or null if closed.
Future<String?> showAllGamesModal(
  BuildContext context, {
  bool isCreatingLudo = false,
  bool isCreatingChess = false,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.5),
    builder: (ctx) => AllGamesModal(
      isCreatingLudo: isCreatingLudo,
      isCreatingChess: isCreatingChess,
    ),
  );
}

class AllGamesModal extends StatelessWidget {
  final bool isCreatingLudo;
  final bool isCreatingChess;

  const AllGamesModal({
    super.key,
    this.isCreatingLudo = false,
    this.isCreatingChess = false,
  });

  @override
  Widget build(BuildContext context) {
    final games = [
      _GameItem(
        id: 'card',
        title: 'Three Colour',
        asset: 'assets/images/home_section/game_three_colour.jpg',
        fallbackIcon: Icons.style_rounded,
        fallbackColor: const Color(0xFFFF9800),
      ),
      // _GameItem(
      //   id: 'spin',
      //   title: 'Spin',
      //   asset: 'assets/images/home_section/game_spin.jpg',
      //   fallbackIcon: Icons.rotate_right_rounded,
      //   fallbackColor: const Color(0xFF9C27B0),
      // ),
      // _GameItem(
      //   id: 'dice',
      //   title: 'Dice',
      //   asset: 'assets/images/home_section/game_dice.jpg',
      //   fallbackIcon: Icons.casino_rounded,
      //   fallbackColor: const Color(0xFFFFB300),
      // ),
      // _GameItem(
      //   id: 'greedy',
      //   title: 'Greedy',
      //   asset: 'assets/images/home_section/game_greedy.jpg',
      //   fallbackIcon: Icons.directions_car_rounded,
      //   fallbackColor: const Color(0xFFE91E63),
      // ),
    
      _GameItem(
        id: 'ludo',
        title: 'Ludo',
        asset: 'assets/images/home_section/game_ludo.jpg',
        fallbackIcon: Icons.grid_view_rounded,
        fallbackColor: const Color(0xFF2196F3),
        isLoading: isCreatingLudo,
      ),
      _GameItem(
        id: 'chess',
        title: 'Chess',
        asset: 'assets/images/home_section/game_chess.jpg',
        fallbackIcon: Icons.shield_rounded,
        fallbackColor: const Color(0xFFFFC107),
        isLoading: isCreatingChess,
      ),
      // BAISHUN catalog (preview only in test builds).
      _GameItem(
        id: 'more_games',
        title: 'More Games',
        asset: '',
        fallbackIcon: Icons.casino_rounded,
        fallbackColor: const Color(0xFF7C4DFF),
      ),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Header: "Game center" centered, "✕" on top-right ──
            Padding(
              padding: const EdgeInsets.only(top: 16, bottom: 8, left: 16, right: 12),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Text(
                    'Game center',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                      letterSpacing: 0.2,
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        if (Navigator.canPop(context)) {
                          Navigator.pop(context, null);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        child: const Icon(
                          Icons.close,
                          size: 22,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // ── Grid of Games: 3 columns, small circular icons, labels below ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: games.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 18,
                      childAspectRatio: 0.95,
                    ),
                    itemBuilder: (context, index) {
                      final item = games[index];
                      return _buildGameItem(context, item);
                    },
                  );
                },
              ),
            ),

            const SizedBox(height: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildGameItem(BuildContext context, _GameItem item) {
    const iconSize = 64.0;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: item.isLoading
          ? null
          : () {
              if (Navigator.canPop(context)) {
                Navigator.pop(context, item.id);
              }
            },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Circular Icon with subtle glow/shadow
          Container(
            width: iconSize,
            height: iconSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: ClipOval(
              child: item.isLoading
                  ? const Center(
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.black54,
                        ),
                      ),
                    )
                  : Image.asset(
                      item.asset,
                      fit: BoxFit.cover,
                      width: iconSize,
                      height: iconSize,
                      errorBuilder: (_, __, ___) => Container(
                        decoration: BoxDecoration(
                          color: item.fallbackColor,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Icon(
                            item.fallbackIcon,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 8),
          // Game Title
          Text(
            item.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF222222),
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}

class _GameItem {
  final String id;
  final String title;
  final String asset;
  final IconData fallbackIcon;
  final Color fallbackColor;
  final bool isLoading;

  const _GameItem({
    required this.id,
    required this.title,
    required this.asset,
    required this.fallbackIcon,
    required this.fallbackColor,
    this.isLoading = false,
  });
}

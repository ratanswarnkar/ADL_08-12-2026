import 'package:flutter/material.dart';

class GameHistoryRibbon extends StatelessWidget {
  final List<String> historyItems; // e.g. ["A", "B", "A", "C", "B"]
  final String title;

  const GameHistoryRibbon({
    super.key,
    required this.historyItems,
    this.title = 'RECENT',
  });

  Color _getBadgeColor(String target) {
    switch (target.toUpperCase()) {
      case 'A':
        return const Color(0xFF2979FF); // Blue
      case 'B':
        return const Color(0xFFFFAB00); // Amber
      case 'C':
        return const Color(0xFFAA00FF); // Purple
      default:
        return const Color(0xFF00E676); // Green (or number/slot)
    }
  }

  @override
  Widget build(BuildContext context) {
    if (historyItems.isEmpty) return const SizedBox.shrink();

    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF100F26).withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF2E2B5C), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(Icons.history_rounded, color: Color(0xFFFFD600), size: 16),
              const SizedBox(width: 4),
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFFFFD600),
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(width: 8),
              Container(width: 1, height: 16, color: Colors.white24),
              const SizedBox(width: 8),
            ],
          ),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              scrollDirection: Axis.horizontal,
              itemCount: historyItems.length,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (context, index) {
                final item = historyItems[index];
                final color = _getBadgeColor(item);
                final isLatest = index == 0;

                return Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [color, color.withValues(alpha: 0.7)],
                    ),
                    border: Border.all(
                      color: isLatest ? Colors.white : Colors.white.withValues(alpha: 0.3),
                      width: isLatest ? 2 : 1,
                    ),
                    boxShadow: isLatest
                        ? [
                            BoxShadow(
                              color: color.withValues(alpha: 0.8),
                              blurRadius: 6,
                              spreadRadius: 1,
                            ),
                          ]
                        : [],
                  ),
                  child: Center(
                    child: Text(
                      item,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 11,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

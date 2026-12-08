import 'package:flutter/material.dart';

class GameChipData {
  final int value;
  final String label;
  final Color primaryColor;
  final Color secondaryColor;

  const GameChipData({
    required this.value,
    required this.label,
    required this.primaryColor,
    required this.secondaryColor,
  });
}

class GameChipSelector extends StatelessWidget {
  final int selectedValue;
  final ValueChanged<int> onChipSelected;

  static const List<GameChipData> chips = [
    GameChipData(value: 100, label: '100', primaryColor: Color(0xFF2979FF), secondaryColor: Color(0xFF1565C0)),
    GameChipData(value: 500, label: '500', primaryColor: Color(0xFF00E676), secondaryColor: Color(0xFF00C853)),
    GameChipData(value: 1000, label: '1K', primaryColor: Color(0xFFFFD600), secondaryColor: Color(0xFFFFAB00)),
    GameChipData(value: 5000, label: '5K', primaryColor: Color(0xFFFF6D00), secondaryColor: Color(0xFFE65100)),
    GameChipData(value: 10000, label: '10K', primaryColor: Color(0xFFFF1744), secondaryColor: Color(0xFFC51162)),
    GameChipData(value: 50000, label: '50K', primaryColor: Color(0xFFAA00FF), secondaryColor: Color(0xFF6A1B9A)),
  ];

  const GameChipSelector({
    super.key,
    required this.selectedValue,
    required this.onChipSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF13132B).withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: const Color(0xFF333366), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: chips.map((chip) {
          final isSelected = chip.value == selectedValue;
          return GestureDetector(
            onTap: () => onChipSelected(chip.value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutBack,
              transform: isSelected ? Matrix4.diagonal3Values(1.15, 1.15, 1.0) : Matrix4.identity(),
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [chip.primaryColor, chip.secondaryColor],
                ),
                border: Border.all(
                  color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.4),
                  width: isSelected ? 2.5 : 1.2,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: chip.primaryColor.withValues(alpha: 0.8),
                          blurRadius: 12,
                          spreadRadius: 2,
                        ),
                      ]
                    : [],
              ),
              child: Center(
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.6),
                      width: 1,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      chip.label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 12,
                        shadows: [
                          Shadow(
                            color: Colors.black,
                            blurRadius: 4,
                            offset: Offset(1, 1),
                          ),
                        ],
                      ),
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

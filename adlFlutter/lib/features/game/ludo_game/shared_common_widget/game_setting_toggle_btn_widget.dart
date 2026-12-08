import 'package:flutter/material.dart';

import '../../../../core/utils/app_sizing.dart';
import '../res/const_text.dart';

class OptionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const OptionTile({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 07),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.25), width: 1),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                fontFamily: 'Poppins',
              ),
            ),
            const Spacer(),
            Icon(
              Icons.chevron_right_rounded,
              color: color.withOpacity(0.5),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class AudioToggleTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final bool isEnabled;
  final VoidCallback onToggle;

  const AudioToggleTile({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.isEnabled,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
        decoration: BoxDecoration(
          color: isEnabled
              ? iconColor.withOpacity(0.08)
              : Colors.white.withOpacity(0.03),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isEnabled
                ? iconColor.withOpacity(0.35)
                : Colors.white.withOpacity(0.1),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: isEnabled
                    ? iconColor.withOpacity(0.15)
                    : Colors.white.withOpacity(0.06),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: isEnabled ? iconColor : Colors.white38,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ConstText(
                text: label,
                color: isEnabled ? Colors.white : Colors.white54,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            Transform.scale(
              scale: 0.85,
              child: Switch(
                value: isEnabled,
                onChanged: (_) => onToggle(),
                activeColor: iconColor,
                activeTrackColor: iconColor.withOpacity(0.3),
                inactiveThumbColor: Colors.white38,
                inactiveTrackColor: Colors.white12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GameSettingMenuBtn extends StatelessWidget {
  final VoidCallback onTap;
  const GameSettingMenuBtn({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: ScreenSize.width * 0.09,
        height: ScreenSize.width * 0.09,
        decoration: BoxDecoration(
          color: Colors.black.withAlpha(100),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withAlpha(50), width: 1.5),
          boxShadow: [
            BoxShadow(color: Colors.black.withAlpha(30), blurRadius: 8),
          ],
        ),
        child: Icon(
          Icons.more_vert,
          color: Colors.white,
          size: ScreenSize.width * 0.06,
        ),
      ),
    );
  }
}

// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import '../../res/const_text.dart';

class GameActionButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  final bool enabled;

  const GameActionButton({
    super.key,
    required this.text,
    this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,

      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        height: 54,

        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),

          gradient: enabled
              ? const LinearGradient(
                  colors: [Color(0xFFFFD700), Color(0xFFFF6B00)],
                )
              : null,

          color: enabled ? null : Colors.white.withOpacity(0.1),

          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: const Color(0xFFFFD700).withOpacity(0.4),
                    blurRadius: 16,
                    spreadRadius: 2,
                  ),
                ]
              : [],
        ),

        child: Center(
          child: ConstText(
            text: text,
            color: enabled ? Colors.black : Colors.white38,
            fontSize: 17,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
          ),
        ),
      ),
    );
  }
}

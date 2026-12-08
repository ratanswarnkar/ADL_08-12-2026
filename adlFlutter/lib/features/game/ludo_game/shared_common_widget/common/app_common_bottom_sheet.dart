import 'package:flutter/material.dart';

class AppCommonBottomSheet extends StatefulWidget {
  final Widget child;

  const AppCommonBottomSheet({
    super.key,
    required this.child,
  });

  @override
  State<AppCommonBottomSheet> createState() => _AppCommonBottomSheetState();
}

class _AppCommonBottomSheetState extends State<AppCommonBottomSheet> with SingleTickerProviderStateMixin {

  late final AnimationController _slideCtrl;
  late final Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();

    _slideCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );

    _slideAnim = Tween(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _slideCtrl, curve: Curves.easeOutCubic),
    );

    _slideCtrl.forward();
  }

  @override
  void dispose() {
    _slideCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final screenHeight = MediaQuery.of(context).size.height;

    return SlideTransition(
      position: _slideAnim,
      child: AnimatedPadding(
        padding: EdgeInsets.only(bottom: keyboardHeight),
        duration: const Duration(milliseconds: 200),

        child: SafeArea(
          top: false,
          child: Container(
            constraints: BoxConstraints(
              maxHeight: screenHeight * 0.85,
            ),
            padding: const EdgeInsets.all(18),
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF1A3A7A),
                  Color(0xFF0D1E4A),
                ],
              ),
            ),

            child: Column(
              children: [

                /// drag handle
                Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(70),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),

                /// child content
                Flexible(
                  child: widget.child,
                ),

              ],
            ),
          ),
        ),
      ),
    );
  }
}
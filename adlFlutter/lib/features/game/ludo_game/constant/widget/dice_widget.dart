import 'dart:math';

import 'package:flutter/material.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';

import '../../res/const_text.dart';

class DiceWidget extends StatefulWidget {
  final int value;
  final bool shouldRoll;
  final VoidCallback onRollComplete;
  final Color borderColor;
  final bool canRoll;
  final bool showImage;
  final String playerName;

  const DiceWidget({
    super.key,
    required this.value,
    required this.shouldRoll,
    required this.onRollComplete,
    required this.borderColor,
    required this.canRoll,
    required this.showImage,
    required this.playerName,
  });

  @override
  State<DiceWidget> createState() => _DiceWidgetState();
}

class _DiceWidgetState extends State<DiceWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  late Animation<double> _scale;

  late Animation<double> _translateY;

  late Animation<double> _rotation;

  int _frameIndex = 1;
  bool _rolling = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    // Scale animation: 1.0 → 1.6 → 1.0
    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 1.0,
          end: 1.4,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.4,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.bounceOut)),
        weight: 50,
      ),
    ]).animate(_controller);

    _translateY = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 0.0,
          end: -30.0,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: -30.0,
          end: 0.0,
        ).chain(CurveTween(curve: Curves.bounceOut)),
        weight: 50,
      ),
    ]).animate(_controller);

    _rotation = Tween<double>(
      begin: 0,
      end: pi * 6,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.addListener(() {
      if (_rolling) {
        setState(() {
          _frameIndex = Random().nextInt(5) + 1;
        });
      }
    });

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          _rolling = false;
        });
        widget.onRollComplete();
      }
    });
  }

  @override
  void didUpdateWidget(covariant DiceWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shouldRoll && !_rolling) {
      _startRoll();
    }
  }

  void _startRoll() {
    setState(() {
      _rolling = true;
    });
    _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: ScreenSize.width * 0.18,
          height: ScreenSize.height * 0.08,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF5DA9FF), Color(0xFF1E5ED8)],
            ),
            border: Border.all(
              color: widget.canRoll ? widget.borderColor : Colors.grey,
              width: 2,
            ),
            borderRadius: BorderRadius.circular(8),
            boxShadow: widget.canRoll
                ? [
                    BoxShadow(
                      color: widget.borderColor.withOpacity(0.4),
                      blurRadius: 10,
                      spreadRadius: 1,
                    ),
                  ]
                : null,
          ),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: widget.showImage
                ? AnimatedBuilder(
                    animation: _controller,
                    builder: (_, __) {
                      return Transform.translate(
                        offset: Offset(0, _rolling ? _translateY.value : 0),
                        child: Transform.scale(
                          scale: _rolling ? _scale.value : 1.0,
                          child: Transform.rotate(
                            angle: _rolling ? _rotation.value : 0,
                            child: Image.asset(
                              _rolling
                                  ? 'assets/images/dices/red_dices/movement/dice_movement_$_frameIndex.png'
                                  : 'assets/images/dices/red_dices/faces/r_face_${widget.value}.png',
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      );
                    },
                  )
                : SizedBox(),
          ),
        ),
        const SizedBox(height: 4),
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: widget.showImage
                ? widget.borderColor.withAlpha(170)
                : Colors.black.withAlpha(100),
            borderRadius: BorderRadius.circular(20),
          ),
          child: ConstText(
            text: widget.playerName,
            maxLine: 1,
            overflow: TextOverflow.ellipsis,
            color: Colors.white,
            fontSize: 11,
            fontWeight: widget.showImage ? FontWeight.w800 : FontWeight.w500,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

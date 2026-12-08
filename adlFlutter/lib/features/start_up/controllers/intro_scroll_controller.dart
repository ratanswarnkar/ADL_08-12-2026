import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class IntroScrollController {
  IntroScrollController(this.ref);

  final Ref ref;

  final ScrollController leftColumnController = ScrollController();
  final ScrollController rightColumnController = ScrollController();

  static const Duration _tickInterval = Duration(milliseconds: 16);
  static const double _leftSpeed = 0.2;
  static const double _rightSpeed = 0.3;
  static const double _leftDirection = 1;
  static const double _rightDirection = -1;

  Timer? _leftTicker;
  Timer? _rightTicker;

  void startAutoScroll() {
    _leftTicker ??= Timer.periodic(
      _tickInterval,
      (_) => _tick(leftColumnController, _leftSpeed, isLeft: true),
    );
    _rightTicker ??= Timer.periodic(
      _tickInterval,
      (_) => _tick(rightColumnController, _rightSpeed, isLeft: false),
    );
  }

  void stopAutoScroll() {
    _leftTicker?.cancel();
    _rightTicker?.cancel();
    _leftTicker = null;
    _rightTicker = null;
  }

  void _tick(
    ScrollController controller,
    double speed, {
    required bool isLeft,
  }) {
    if (!controller.hasClients) return;
    final position = controller.position;
    final maxExtent = position.maxScrollExtent;
    if (maxExtent <= 0) return;

    final direction = isLeft ? _leftDirection : _rightDirection;
    var target = controller.offset + (speed * direction);

    if (direction > 0 && target >= maxExtent) {
      final overshoot = target - maxExtent;
      target = overshoot;
    } else if (direction < 0 && target <= 0) {
      final overshoot = target;
      target = maxExtent + overshoot;
    }

    controller.jumpTo(target.clamp(0.0, maxExtent));
  }

  void dispose() {
    stopAutoScroll();
    leftColumnController.dispose();
    rightColumnController.dispose();
  }
}


import 'dart:ui';

import 'package:flutter/material.dart';

/// Blocks user interactions (tap + back) while `isBlocking` is true.
class LoadingInteractionOverlay extends StatelessWidget {
  const LoadingInteractionOverlay({
    super.key,
    required this.isBlocking,
    required this.child,
    this.showBarrier = true,
    this.showGlassBarrier = false,
    this.barrierColor,
    this.showIndicator = false,
    this.loadingIndicatorColor
  });

  final bool isBlocking;
  final Widget child;
  final bool showBarrier;
  final bool showGlassBarrier;
  final Color? barrierColor;
  final Color? loadingIndicatorColor;
  final bool showIndicator;

  @override
  Widget build(BuildContext context) {
    final overlayColor = barrierColor ?? Colors.black.withValues(alpha:0.05);

    return WillPopScope(
      onWillPop: () async => !isBlocking,
      child: Stack(
        children: [
          AbsorbPointer(absorbing: isBlocking, child: child),
          if (isBlocking && showBarrier && !showGlassBarrier)
            ModalBarrier(color: overlayColor, dismissible: false),
          if (showGlassBarrier)
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
                child: Material(color: Colors.black.withValues(alpha: .25),),
              ),
            ),
          if (isBlocking && showIndicator)
             Center(child: CircularProgressIndicator(strokeWidth: 2,color: loadingIndicatorColor,)),
        ],
      ),
    );
  }
}

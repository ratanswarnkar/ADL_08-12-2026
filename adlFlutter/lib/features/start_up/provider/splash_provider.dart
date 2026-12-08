import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/splash_control.dart';

/// This provider handles the splash timer and navigation.
/// Using keepAlive to prevent disposal during async operations
final splashProvider = Provider<SplashController>((ref) {
  return SplashController(ref);
});


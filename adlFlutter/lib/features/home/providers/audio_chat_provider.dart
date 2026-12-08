import 'dart:async';
// top-level provider (place near top of file)
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

final callTimerProvider = StateNotifierProvider<CallTimerNotifier, int>(
  (ref) => CallTimerNotifier(),
);

// import 'package:flutter_riverpod/legacy.dart';
//
// final callTimerProvider = StateNotifierProvider<CallTimerNotifier, int>(
//   (ref) => CallTimerNotifier(),
// );

class CallTimerNotifier extends StateNotifier<int> {
  CallTimerNotifier() : super(0);

  Timer? _timer;

  /// START TIMER
  void start() {
    if (_timer != null) return; // already running

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      state++;
    });
  }

  /// RESET TIMER
  void reset() {
    _timer?.cancel();
    _timer = null;
    state = 0;
  }

  /// STOP (optional)
  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  String get formatted {
    final m = state ~/ 60;
    final s = state % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
}

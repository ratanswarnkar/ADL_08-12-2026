import 'dart:async';

/// Debouncer utility to delay function execution
/// Useful for search inputs, API calls, etc.
class Debouncer {
  final Duration delay;
  Timer? _timer;

  Debouncer({this.delay = const Duration(milliseconds: 500)});

  /// Execute callback after delay, cancelling previous calls
  void call(void Function() callback) {
    _timer?.cancel();
    _timer = Timer(delay, callback);
  }

  /// Cancel any pending execution
  void cancel() {
    _timer?.cancel();
  }

  /// Dispose resources
  void dispose() {
    _timer?.cancel();
  }
}

/// Throttler utility to limit function execution frequency
/// Useful for scroll events, button clicks, etc.
class Throttler {
  final Duration delay;
  DateTime? _lastRun;
  Timer? _timer;

  Throttler({this.delay = const Duration(milliseconds: 300)});

  /// Execute callback, but only if enough time has passed
  void call(void Function() callback) {
    final now = DateTime.now();
    
    if (_lastRun == null || 
        now.difference(_lastRun!) >= delay) {
      _lastRun = now;
      callback();
    } else {
      _timer?.cancel();
      _timer = Timer(
        delay - now.difference(_lastRun!),
        () {
          _lastRun = DateTime.now();
          callback();
        },
      );
    }
  }

  /// Cancel any pending execution
  void cancel() {
    _timer?.cancel();
  }

  /// Dispose resources
  void dispose() {
    _timer?.cancel();
  }
}


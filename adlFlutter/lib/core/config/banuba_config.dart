import 'banuba_secrets.dart' as secrets;

/// Banuba Face AR configuration.
abstract final class BanubaConfig {
  /// Token from Banuba dashboard (14-day trial or license).
  static String get clientToken {
    const fromEnv = String.fromEnvironment('BANUBA_CLIENT_TOKEN');
    if (fromEnv.isNotEmpty) return fromEnv;
    return secrets.banubaClientToken;
  }

  static bool get hasToken =>
      clientToken.isNotEmpty &&
      clientToken != 'PASTE_YOUR_BANUBA_CLIENT_TOKEN_HERE';

  static const effectTouchUp = 'effects/TouchUp';
}

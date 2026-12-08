import 'package:grandMastii/core/api/api_config.dart';

/// Ludo module REST + asset base URLs — **must match main app** so the same
/// JWT from [TokenService] is accepted by `createLudoRoom`, `joinLudoRoom`, etc. (under `/api/`).
class ApiUrls {
  /// Same as main Dio base: `.../api/`
  static String get apiRoot => ApiConfig.baseUrlByEnvironment;

  /// Origin without `/api/` for relative image paths (avatars, etc.).
  static String get publicOrigin {
    final root = apiRoot;
    if (root.endsWith('/api/')) {
      return root.substring(0, root.length - 5);
    }
    if (root.endsWith('/api')) {
      return root.substring(0, root.length - 4);
    }
    return root.endsWith('/') ? root.substring(0, root.length - 1) : root;
  }

  /// Alias for code that still references [baseUrl] for non-API concatenation.
  static String get baseUrl => '$publicOrigin/';

  static String get apiVerifyUrl => apiRoot;

  static String get loginUrl => '${apiVerifyUrl}auth/login';
  static String get verifyUrl => '${apiVerifyUrl}auth/verify';
  static String get profileUrl => '${apiVerifyUrl}auth/getProfile';
  /// Bet tiers (GET). If 404, UI falls back to [mergeLudoEntryPackages] defaults.
  static String get betValueUrl => '${apiVerifyUrl}getBetValues';
  static String get updateProfileUrl => '${apiVerifyUrl}auth/selectAvatar';
  static String get createRoomUrl => '${apiVerifyUrl}createLudoRoom';
  static String get joinRoomUrl => '${apiVerifyUrl}joinLudoRoom';
  static String get cancelRoomUrl => '${apiVerifyUrl}joinLudoRoom';
  static String get getCoinsValueUrl => '${apiVerifyUrl}getCoinsValues';
  static String get getTransactionUrl => '${apiVerifyUrl}setting/transactions?';
}

// ─────────────────────────────────────────────────────
// UserProvider — sirf SharedPrefs (token + mobile)
// ─────────────────────────────────────────────────────
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserProvider extends ChangeNotifier {
  static const _keyToken  = 'token';
  static const _keyUserId = 'user_id';

  String? _token;
  // String? _mobile;
  String? _userId;

  String? get token    => _token;
  // String? get mobile   => _mobile;
  String? get userId   => _userId;
  bool get isLoggedIn  => _token != null && _token!.isNotEmpty;

  void setCurrentUserId(String userId) {
    _userId = userId;
    notifyListeners();
  }

  // ── Save (verify ke baad) ──
  Future<void> saveUser({
    required String userId,
    required String token,
    // String? mobile,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyToken,  token);
    await prefs.setString(_keyUserId, userId);
    // if (mobile != null) await prefs.setString(_keyMobile, mobile);

    _token  = token;
    _userId = userId;
    notifyListeners();
  }

  // ── Load (splash pe) ──
  Future<bool> loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    _token  = prefs.getString(_keyToken);
    _userId = prefs.getString(_keyUserId);
    notifyListeners();
    return isLoggedIn;
  }

  // ── Logout ──
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    _token  = null;
    _userId = null;
    notifyListeners();
  }
}
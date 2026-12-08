// import 'package:flutter/foundation.dart';
//
//
// import 'package:flutter/foundation.dart';
// import 'package:grandMastii/features/game/ludo_game/ui/provider/profile_provider.dart';
// import 'package:grandMastii/features/game/ludo_game/ui/provider/user_provider.dart';
//
//
// import '../../../../auth/repository/auth_repository.dart';
//
// enum AuthState { idle, loading, otpSent, verified, error }
//
// // ─────────────────────────────────────────────────────
// //  AuthProvider — SIRF Login / OTP / Logout logic
// //  Profile ka kuch bhi nahi hai yahan
// // ─────────────────────────────────────────────────────
// class AuthProvider extends ChangeNotifier {
//   final AuthRepository _repo = AuthRepository();
//
//   AuthState _state      = AuthState.idle;
//   String    _errorMsg   = '';
//   String    _phone      = '';
//   int       _resendSeconds = 0;
//
//   // ── Getters ──────────────────────────────
//   AuthState get state          => _state;
//   String    get errorMsg       => _errorMsg;
//   String    get phone          => _phone;
//   int       get resendSeconds  => _resendSeconds;
//   bool      get isLoading      => _state == AuthState.loading;
//
//   void _setState(AuthState s) {
//     _state = s;
//     notifyListeners();
//   }
//
//   // ── Step 1: Send OTP ─────────────────────
//   Future<void> sendOtp(String phoneNumber) async {
//     if (phoneNumber.length != 10) {
//       _errorMsg = 'Enter valid number';
//       _setState(AuthState.error);
//       return;
//     }
//
//     _phone = phoneNumber;
//     _setState(AuthState.loading);
//
//     try {
//       final response = await _repo.loginApi({'mobile': phoneNumber});
//
//       if (response.isSuccess) {
//         _startResendTimer();
//         _setState(AuthState.otpSent);
//       } else {
//         _errorMsg = response.message;
//         _setState(AuthState.error);
//       }
//     } catch (e) {
//       _errorMsg = e.toString();
//       _setState(AuthState.error);
//     }
//   }
//
//   Future<bool> verifyOtp(
//       String otp,
//       UserProvider userProvider,
//       ProfileProvider profileProvider,
//       ) async {
//     if (otp.length < 4) return false;
//
//     _setState(AuthState.loading);
//
//     try {
//       final response = await _repo.verifyOtpApi(_phone, otp);
//
//       if (response.isSuccess) {
//         final data = response.data;
//
//         final user = data['user'];
//         final token = data['token'].toString();
//         final userId = user['id'].toString();
//
//         await userProvider.saveUser(userId: userId, token: token);
//
//         await profileProvider.fetchProfile();
//
//         _setState(AuthState.verified);
//         return true;
//       } else {
//         _errorMsg = response.message;
//         _setState(AuthState.error);
//         return false;
//       }
//     } catch (e) {
//       _errorMsg = e.toString();
//       _setState(AuthState.error);
//       return false;
//     }
//   }
//
//   void _startResendTimer() {
//     _resendSeconds = 30;
//     notifyListeners();
//     Future.doWhile(() async {
//       await Future.delayed(const Duration(seconds: 1));
//       if (_resendSeconds <= 0) return false;
//       _resendSeconds--;
//       notifyListeners();
//       return _resendSeconds > 0;
//     });
//   }
//
//   // ── Reset (logout ya back) ────────────────
//   void reset() {
//     _state    = AuthState.idle;
//     _errorMsg = '';
//     _phone    = '';
//     notifyListeners();
//   }
// }
//
//
// // ─────────────────────────────────────────────────────
// //  Transaction model (wallet history ke liye)
// // ─────────────────────────────────────────────────────
// class Transaction {
//   final String type;
//   final int    amount;
//   final String desc;
//   final String time;
//
//   const Transaction({
//     required this.type,
//     required this.amount,
//     required this.desc,
//     required this.time,
//   });
// }
//

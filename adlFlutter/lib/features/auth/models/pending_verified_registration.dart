/// Holds the short-lived, server-signed registration token returned by
/// `/auth/whatsapp/verify-otp` or `/auth/google` for a new user, so the
/// existing registration request can prove the phone number / Google email
/// was verified. Memory only (never
/// persisted); the backend token itself expires after 15 minutes.
class PendingVerifiedRegistration {
  PendingVerifiedRegistration._();

  static String? _token;
  static String? _phone;
  static String? _email;

  static String? get token => _token;
  static String? get phone => _phone;
  static String? get email => _email;

  static void set({required String token, String? phone, String? email}) {
    _token = token;
    _phone = phone;
    _email = email;
  }

  static void clear() {
    _token = null;
    _phone = null;
    _email = null;
  }
}

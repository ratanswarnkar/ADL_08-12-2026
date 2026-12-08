import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/assets_const.dart';
import 'package:grandMastii/features/auth/models/country.dart';
import 'package:grandMastii/features/auth/models/pending_verified_registration.dart';
import 'package:grandMastii/features/auth/providers/auth_provider.dart';
import 'package:grandMastii/features/auth/repository/auth_repository.dart';
import 'package:grandMastii/features/auth/widgets/auth_brand_widgets.dart';

/// WhatsApp OTP sign-in: mobile number -> 6-digit code -> signed in (or the
/// existing registration screen for new users). The backend generates the code
/// and sends it through the configured WhatsApp provider; the code never
/// reaches the app except through the user's WhatsApp.
class WhatsAppLoginScreen extends ConsumerStatefulWidget {
  const WhatsAppLoginScreen({super.key});

  @override
  ConsumerState<WhatsAppLoginScreen> createState() =>
      _WhatsAppLoginScreenState();
}

enum _Step { phone, otp }

class _WhatsAppLoginScreenState extends ConsumerState<WhatsAppLoginScreen> {
  static const Country _india = Country(
    name: 'India',
    dialCode: '+91',
    iso: 'IN',
    phoneLength: 10,
  );
  static const int _otpLength = 6;

  final _repo = AuthRepository();
  final _phoneCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  final _phoneFocus = FocusNode();
  final _otpFocus = FocusNode();

  Country _country = _india;
  _Step _step = _Step.phone;
  bool _busy = false;
  String? _error;
  String? _info;
  String? _requestId;
  String? _maskedMobile;
  int _resendIn = 0;
  Timer? _resendTimer;
  DateTime? _expiresAt;

  @override
  void initState() {
    super.initState();
    _otpFocus.addListener(_refocus);
    _phoneFocus.addListener(_refocus);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(authControllerProvider.notifier).setContext(context);
    });
  }

  void _refocus() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    _phoneFocus.dispose();
    _otpFocus.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------- helpers

  String get _digits => _phoneCtrl.text.replaceAll(RegExp(r'[^0-9]'), '');

  bool get _isIndia => _country.dialCode == '+91';

  int get _maxLen {
    final len = _country.phoneLength;
    return (len != null && len > 0) ? len : 14;
  }

  bool get _phoneValid {
    if (_isIndia) return RegExp(r'^[6-9]\d{9}$').hasMatch(_digits);
    final len = _country.phoneLength;
    if (len != null && len > 0) return _digits.length == len;
    return _digits.length >= 6 && _digits.length <= 14;
  }

  /// Shown under the field once the user has typed enough to judge.
  String? get _phoneHint {
    if (_digits.isEmpty) return null;
    if (_isIndia) {
      if (_digits.length == 10 && !_phoneValid) {
        return 'Indian mobile numbers start with 6, 7, 8 or 9.';
      }
      return null;
    }
    final len = _country.phoneLength;
    if (len != null && len > 0 && _digits.length >= len && !_phoneValid) {
      return 'Please enter a valid $len-digit number.';
    }
    return null;
  }

  String get _localMask {
    final d = _digits;
    if (d.length < 4) return '${_country.dialCode} $d';
    return '${_country.dialCode} ${d.substring(0, 2)}${'*' * (d.length - 4)}${d.substring(d.length - 2)}';
  }

  String _clock(int s) => '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';

  void _startResendCountdown(int seconds) {
    _resendTimer?.cancel();
    setState(() => _resendIn = seconds);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      if (_resendIn <= 1) {
        t.cancel();
        setState(() => _resendIn = 0);
      } else {
        setState(() => _resendIn--);
      }
    });
  }

  String _friendly(Map<String, dynamic> json, String fallback) {
    if (json['code'] == 'NETWORK_ERROR') {
      return 'Network error. Please check your internet connection and try again.';
    }
    final msg = json['message']?.toString();
    var text = (msg != null && msg.isNotEmpty) ? msg : fallback;
    final left = json['attempts_left'];
    if (json['code'] == 'INVALID_OTP' && left is num) {
      text = 'Incorrect code. ${left.toInt()} attempt${left == 1 ? '' : 's'} left.';
    }
    return text;
  }

  // ---------------------------------------------------------------- actions

  Future<void> _sendCode() async {
    if (!_phoneValid || _busy) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    try {
      final json = await _repo.postVerifiedAuth(ApiConfig.authWhatsappRequestOtp, {
        'country_code': _country.dialCode,
        'mobile': _digits,
      });
      if (!mounted) return;
      if (json['status'] == true) {
        _requestId = json['request_id']?.toString();
        _maskedMobile = json['masked_mobile']?.toString();
        final ttl = (json['expires_in'] as num?)?.toInt() ?? 300;
        _expiresAt = DateTime.now().add(Duration(seconds: ttl));
        _otpCtrl.clear();
        setState(() {
          _step = _Step.otp;
          if (json['delivery_confirmed'] == false) {
            _info = json['message']?.toString();
          }
        });
        _startResendCountdown((json['resend_in'] as num?)?.toInt() ?? 60);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _otpFocus.requestFocus();
        });
      } else {
        if (json['code'] == 'RESEND_COOLDOWN') {
          _startResendCountdown((json['retry_after'] as num?)?.toInt() ?? 60);
        }
        setState(() => _error = _friendly(json, 'Could not send the code. Please try again.'));
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Network error. Please check your internet connection and try again.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _verify() async {
    final code = _otpCtrl.text.trim();
    if (code.length != _otpLength || _busy) return;
    if (_expiresAt != null && DateTime.now().isAfter(_expiresAt!)) {
      setState(() => _error = 'This code has expired. Please tap Resend to get a new one.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final json = await _repo.postVerifiedAuth(ApiConfig.authWhatsappVerifyOtp, {
        'country_code': _country.dialCode,
        'mobile': _digits,
        'request_id': _requestId,
        'otp': code,
      });
      if (!mounted) return;
      if (json['status'] == true) {
        final profile = (json['profile'] is Map)
            ? Map<String, dynamic>.from(json['profile'] as Map)
            : const <String, dynamic>{};
        final isExisting = json['register'] == true;
        final regToken = json['registration_token']?.toString();
        final verifiedPhone = profile['phone']?.toString() ?? _digits;
        if (isExisting) {
          PendingVerifiedRegistration.clear();
        } else if (regToken != null && regToken.isNotEmpty) {
          PendingVerifiedRegistration.set(token: regToken, phone: verifiedPhone);
        }
        await ref.read(authControllerProvider.notifier).completeVerifiedLogin(
          json,
          registerExtra: {
            'phoneNumber': verifiedPhone,
            'countryId': _country.id,
          },
        );
        if (mounted && isExisting) {
          context.go(RoutePath.home);
        }
      } else {
        final codeStr = json['code']?.toString();
        if (codeStr == 'OTP_EXPIRED' || codeStr == 'TOO_MANY_ATTEMPTS' || codeStr == 'INVALID_OTP') {
          _otpCtrl.clear();
        }
        setState(() => _error = _friendly(json, 'Verification failed. Please try again.'));
        if (codeStr == 'INVALID_OTP') _otpFocus.requestFocus();
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Network error. Please check your internet connection and try again.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pasteCode() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;
    final match = RegExp(r'\d{6}').firstMatch(data?.text ?? '');
    if (match == null) {
      setState(() => _error = 'No 6-digit code found in the clipboard.');
      return;
    }
    _otpCtrl.text = match.group(0)!;
    _otpCtrl.selection = const TextSelection.collapsed(offset: _otpLength);
    setState(() => _error = null);
    _verify();
  }

  Future<void> _pickCountry() async {
    final picked = await context.push<Country>(RoutePath.selectCountry);
    if (picked != null && mounted) {
      setState(() {
        _country = picked;
        _error = null;
        if (_phoneCtrl.text.length > _maxLen) {
          _phoneCtrl.text = _phoneCtrl.text.substring(0, _maxLen);
        }
      });
    }
  }

  void _changeNumber() {
    _resendTimer?.cancel();
    setState(() {
      _step = _Step.phone;
      _otpCtrl.clear();
      _requestId = null;
      _maskedMobile = null;
      _error = null;
      _info = null;
      _resendIn = 0;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _phoneFocus.requestFocus();
    });
  }

  // ---------------------------------------------------------------- UI

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _step == _Step.phone,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _step == _Step.otp && !_busy) _changeNumber();
      },
      child: Scaffold(
        backgroundColor: AuthBrand.deepPurple,
        resizeToAvoidBottomInset: true,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: Colors.white,
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
            onPressed: _busy
                ? null
                : () {
                    if (_step == _Step.otp) {
                      _changeNumber();
                    } else {
                      context.pop();
                    }
                  },
          ),
        ),
        body: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, -0.75),
                radius: 1.3,
                colors: [Color(0xFF4B1470), AuthBrand.plum, AuthBrand.deepPurple, Color(0xFF07020C)],
                stops: [0, 0.35, 0.7, 1],
              ),
            ),
            child: SafeArea(
              child: LayoutBuilder(
                builder: (context, c) => SingleChildScrollView(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: c.maxHeight - 32),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 460),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _brandHeader(),
                            const SizedBox(height: 22),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 280),
                              switchInCurve: Curves.easeOutCubic,
                              switchOutCurve: Curves.easeInCubic,
                              transitionBuilder: (child, anim) => FadeTransition(
                                opacity: anim,
                                child: SlideTransition(
                                  position: Tween<Offset>(
                                    begin: const Offset(0.06, 0),
                                    end: Offset.zero,
                                  ).animate(anim),
                                  child: child,
                                ),
                              ),
                              child: _step == _Step.phone ? _phoneStep() : _otpStep(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _brandHeader() {
    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Image.asset(
        Graphics.appLogo,
        height: 92,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        errorBuilder: (context, error, stack) => const SizedBox(height: 92),
      ),
    );
  }

  Widget _card({required Key key, required List<Widget> children}) {
    return Container(
      key: key,
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AuthBrand.gold.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }

  Widget _title(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const WhatsAppGlyph(size: 34),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(subtitle, style: const TextStyle(color: Colors.white70, fontSize: 14, height: 1.45)),
      ],
    );
  }

  Widget _message() {
    final err = _error;
    final info = _info;
    Widget child = const SizedBox(width: double.infinity);
    if (err != null || info != null) {
      final isErr = err != null;
      final color = isErr ? const Color(0xFFFF8A80) : AuthBrand.gold;
      child = Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Semantics(
          liveRegion: true,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(isErr ? Icons.error_outline_rounded : Icons.info_outline_rounded, color: color, size: 18),
              const SizedBox(width: 8),
              Expanded(child: Text(err ?? info!, style: TextStyle(color: color, fontSize: 13.5, height: 1.35))),
            ],
          ),
        ),
      );
    }
    return AnimatedSize(duration: const Duration(milliseconds: 180), child: child);
  }

  Widget _primaryButton({required String label, required VoidCallback? onPressed, bool whatsappIcon = false}) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: FilledButton(
        onPressed: _busy ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AuthBrand.whatsappGreen,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AuthBrand.whatsappGreen.withValues(alpha: 0.32),
          disabledForegroundColor: Colors.white70,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        child: _busy
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (whatsappIcon) ...[
                    const WhatsAppGlyph(size: 22),
                    const SizedBox(width: 10),
                  ],
                  Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
                ],
              ),
      ),
    );
  }

  Widget _phoneStep() {
    final hint = _phoneHint;
    return _card(
      key: const ValueKey('phone'),
      children: [
        _title(
          'Continue with WhatsApp',
          'Enter your mobile number. We will send a secure 6-digit code to your WhatsApp.',
        ),
        const SizedBox(height: 22),
        Container(
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              width: _phoneFocus.hasFocus ? 1.5 : 1,
              color: _phoneFocus.hasFocus
                  ? AuthBrand.whatsappGreen
                  : Colors.white.withValues(alpha: 0.16),
            ),
          ),
          child: Row(
            children: [
              Semantics(
                button: true,
                label: 'Country code ${_country.name} ${_country.dialCode}',
                child: InkWell(
                  onTap: _busy ? null : _pickCountry,
                  borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                    child: Row(
                      children: [
                        if (_country.iso != null) ...[
                          Text(
                            _country.iso!.toUpperCase(),
                            style: const TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(width: 6),
                        ],
                        Text(
                          _country.dialCode,
                          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                        const Icon(Icons.arrow_drop_down_rounded, color: Colors.white70),
                      ],
                    ),
                  ),
                ),
              ),
              Container(width: 1, height: 28, color: Colors.white24),
              Expanded(
                child: TextField(
                  controller: _phoneCtrl,
                  focusNode: _phoneFocus,
                  enabled: !_busy,
                  autofocus: true,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.telephoneNumberNational],
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(_maxLen),
                  ],
                  style: const TextStyle(color: Colors.white, fontSize: 18, letterSpacing: 1.2),
                  cursorColor: AuthBrand.whatsappGreen,
                  decoration: const InputDecoration(
                    hintText: 'Mobile number',
                    hintStyle: TextStyle(color: Colors.white38, letterSpacing: 0),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                  ),
                  onChanged: (_) => setState(() => _error = null),
                  onSubmitted: (_) => _sendCode(),
                ),
              ),
            ],
          ),
        ),
        if (hint != null)
          Padding(
            padding: const EdgeInsets.only(top: 8, left: 4),
            child: Text(hint, style: const TextStyle(color: Colors.white60, fontSize: 12.5)),
          ),
        _message(),
        const SizedBox(height: 24),
        _primaryButton(
          label: _resendIn > 0 ? 'Send OTP in ${_clock(_resendIn)}' : 'Send OTP on WhatsApp',
          onPressed: _phoneValid && _resendIn == 0 ? _sendCode : null,
          whatsappIcon: true,
        ),
        const SizedBox(height: 14),
        const Row(
          children: [
            Icon(Icons.lock_outline_rounded, size: 14, color: Colors.white38),
            SizedBox(width: 6),
            Expanded(
              child: Text(
                'Your number is only used to sign you in. We never share it.',
                style: TextStyle(color: Colors.white38, fontSize: 12),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _otpStep() {
    final code = _otpCtrl.text;
    return _card(
      key: const ValueKey('otp'),
      children: [
        _title('Enter verification code', 'We sent a 6-digit code on WhatsApp to'),
        const SizedBox(height: 4),
        Text(
          _maskedMobile ?? _localMask,
          style: const TextStyle(color: AuthBrand.gold, fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: 0.6),
        ),
        const SizedBox(height: 20),
        // Six boxes backed by one transparent field on top: typing moves the
        // highlight box to box, backspace moves back, and long-press paste or
        // keyboard one-time-code autofill fills all six at once.
        SizedBox(
          height: 60,
          child: Stack(
            children: [
              Row(
                children: List.generate(_otpLength, (i) {
                  final filled = i < code.length;
                  final active = _otpFocus.hasFocus &&
                      !_busy &&
                      (i == code.length || (i == _otpLength - 1 && code.length == _otpLength));
                  return Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 140),
                      margin: EdgeInsets.only(right: i == _otpLength - 1 ? 0 : 8),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: filled ? 0.35 : 0.22),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          width: active ? 2 : 1,
                          color: _error != null
                              ? const Color(0xFFFF8A80)
                              : active
                                  ? AuthBrand.whatsappGreen
                                  : filled
                                      ? AuthBrand.gold.withValues(alpha: 0.7)
                                      : Colors.white.withValues(alpha: 0.16),
                        ),
                      ),
                      child: Text(
                        filled ? code[i] : '',
                        style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800),
                      ),
                    ),
                  );
                }),
              ),
              Positioned.fill(
                child: Semantics(
                  label: 'Verification code, 6 digits',
                  child: TextField(
                    controller: _otpCtrl,
                    focusNode: _otpFocus,
                    enabled: !_busy,
                    keyboardType: TextInputType.number,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    showCursor: false,
                    style: const TextStyle(color: Colors.transparent, fontSize: 1),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(_otpLength),
                    ],
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      counterText: '',
                      contentPadding: EdgeInsets.zero,
                    ),
                    onChanged: (v) {
                      setState(() => _error = null);
                      if (v.length == _otpLength) _verify();
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: _busy ? null : _pasteCode,
            icon: const Icon(Icons.content_paste_rounded, size: 16, color: Colors.white60),
            label: const Text('Paste code', style: TextStyle(color: Colors.white60, fontSize: 13)),
          ),
        ),
        _message(),
        const SizedBox(height: 16),
        _primaryButton(
          label: 'Verify & continue',
          onPressed: code.length == _otpLength ? _verify : null,
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton.icon(
              onPressed: _busy ? null : _changeNumber,
              icon: const Icon(Icons.edit_rounded, size: 16, color: Colors.white70),
              label: const Text('Change number', style: TextStyle(color: Colors.white70)),
            ),
            TextButton(
              onPressed: (_busy || _resendIn > 0) ? null : _sendCode,
              child: Text(
                _resendIn > 0 ? 'Resend in ${_clock(_resendIn)}' : 'Resend code',
                style: TextStyle(
                  color: _resendIn > 0 ? Colors.white38 : AuthBrand.whatsappGreen,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

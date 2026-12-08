import 'dart:async';

import 'package:grandMastii/core/localization/localization.dart';
import 'package:grandMastii/core/routes/route_config.dart';
import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/theme/back_ground_theme.dart';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/app_validations.dart';
import 'package:grandMastii/features/auth/providers/session_cache.dart';
import 'package:grandMastii/features/auth/providers/auth_provider.dart';
import 'package:grandMastii/features/auth/repository/auth_repository.dart';
import 'package:grandMastii/features/auth/widgets/otp_input_field.dart';
import 'package:grandMastii/shared/widgets/app_bar_back_button.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/loading_interaction_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/assets_const.dart';
import '../../../core/utils/color_const.dart';
import '../../start_up/widgets/social_login_button.dart';

class OtpVerificationScreen extends ConsumerStatefulWidget {
  const OtpVerificationScreen({
    super.key,
    required this.phoneNumber,
    this.countryId,
  });

  final String phoneNumber;
  final int? countryId;

  @override
  ConsumerState<OtpVerificationScreen> createState() =>
      _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends ConsumerState<OtpVerificationScreen> {
  static const int _initialTimer = 60;

  late final TextEditingController _otpController;
  late final FocusNode _otpFocusNode;
  final AuthRepository _authRepository = AuthRepository();
  Timer? _timer;
  int _secondsRemaining = _initialTimer;
  bool _isVerifying = false;
  bool _isResending = false;

  @override
  void initState() {
    super.initState();
    _otpController = TextEditingController()
      ..addListener(() => setState(() {}));
    _otpFocusNode = FocusNode();
    _startTimer();

    // Set context in auth controller
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _otpFocusNode.requestFocus();
        ref.read(authControllerProvider.notifier).setContext(context);
      }
    });

    // Listen to auth state changes and navigate when authenticated
    ref.listenManual(authControllerProvider, (previous, next) {
      if (next.isAuthenticated) {
        // Navigate to home when successfully authenticated
        final router = ref.read(appRouterProvider);
        router.go(RoutePath.home);
      } else if (next.hasError) {}
    });
  }

  @override
  void dispose() {
    _otpController.dispose();
    _otpFocusNode.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _secondsRemaining = _initialTimer;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining == 0) {
        timer.cancel();
      } else {
        setState(() => _secondsRemaining--);
      }
    });
  }

  Future<void> _handleResendOtp() async {
    // Extract mobile number from phoneNumber (format: "+1 1234567890")
    final phoneParts = widget.phoneNumber.split(' ');
    if (phoneParts.length < 2) {
      showErrorMessage(context, TranslationKeys.authInvalidPhoneFormat.tr(ref));
      return;
    }

    // API expects just the mobile number (10 digits), not country code
    final mobile = phoneParts
        .sublist(1)
        .join('')
        .replaceAll(RegExp(r'[^0-9]'), '');

    // setState(() {
    //   _isResending = true;
    // });

    try {
      final response = await _authRepository.sendOtp(mobile);

      if (response.isSuccess) {
        showSuccessMessage(
          context,
          TranslationKeys.authOtpResentSuccessfully.tr(ref),
        );
        _startTimer(); // Reset timer
      } else {
        showErrorMessage(
          context,
          response.error?.message ??
              TranslationKeys.authFailedToResendOtp.tr(ref),
        );
      }
    } catch (e) {
      showErrorMessage(
        context,
        TranslationKeys.authErrorOccurred
            .tr(ref)
            .replaceAll('{0}', e.toString()),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isResending = false;
        });
      }
    }
  }

  bool get _canSubmit =>
      AppValidations.validateOtp(_otpController.text) == null &&
      _otpController.text.trim().isNotEmpty &&
      !_isVerifying;

  String get _timerLabel {
    final minutes = (_secondsRemaining ~/ 60).toString().padLeft(2, '0');
    final seconds = (_secondsRemaining % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    ScreenSize.init(context);
    final theme = Theme.of(context);
    final isBlocking = _isVerifying || _isResending;
    return LoadingInteractionOverlay(
      isBlocking: isBlocking,
      showIndicator: true,
      showGlassBarrier: isBlocking,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        extendBodyBehindAppBar: true,
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: const AppBarBackButton(),
        ),
        body: SizedBox(
          height: ScreenSize.height,
          width: ScreenSize.width,
          child: AppImageBackground(
            child: SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                        vertical: AppSpacing.lg,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppGradientText(
                            TranslationKeys.authPhoneConfirmation.tr(ref),
                            gradientType: AppGradientType.gold,
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                          ),

                          AppSpacing.sizedBoxSm,
                          AppText(
                            TranslationKeys.authVerificationCodeSent
                                .tr(ref)
                                .replaceAll('{0}', widget.phoneNumber),
                            maxLines: 2,
                            style: TextStyles.body(
                              context,
                            ).copyWith(color: AppColor.white),
                          ),
                          SizedBox(height: AppSpacing.xl * 1.5),
                          OtpInputField(
                            controller: _otpController,
                            focusNode: _otpFocusNode,
                            onCompleted: _handleOtpFilled,
                          ),
                          SizedBox(height: AppSpacing.lg),
                          _secondsRemaining > 0
                              ? AppText(
                                  TranslationKeys.authResendAfter
                                      .tr(ref)
                                      .replaceAll('{0}', _timerLabel),
                                  style: TextStyles.body1(
                                    context,
                                  ).copyWith(color: AppColor.white),
                                )
                              : TextButton(
                                  onPressed: _isResending
                                      ? null
                                      : _handleResendOtp,
                                  child: _isResending
                                      ? SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                  theme.hintColor,
                                                ),
                                          ),
                                        )
                                      : AppText(
                                          TranslationKeys.authResendCode.tr(
                                            ref,
                                          ),
                                          style: TextStyles.body(context)
                                              .copyWith(
                                                color: AppColor.white,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                ),
                          const Spacer(),
                          AppButton(
                            text: _isVerifying
                                ? TranslationKeys.authVerifying.tr(ref)
                                : TranslationKeys.authVerify.tr(ref),
                            isEnabled: _canSubmit,
                            disableColor: theme.primaryColor.withValues(
                              alpha: .3,
                            ),
                            onPressed: _canSubmit
                                ? () => _handleOtpFilled(_otpController.text)
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    width: ScreenSize.width,
                    padding: EdgeInsets.only(
                      left: AppSpacing.lg,
                      right: AppSpacing.lg,
                      bottom: AppSpacing.bottomPad(context),
                      top: AppSpacing.md,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        AppText(
                          TranslationKeys.authOtherLoginWays.tr(ref),
                          style: TextStyles.body1(context).copyWith(
                            color: theme.hintColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        AppSpacing.sizedBoxMd,
                        SocialLoginButton(
                          width: 1,
                          label: TranslationKeys.authSignInWithGoogle.tr(ref),
                          icon: Graphics.google,
                          // color: const Color.fromRGBO(66, 134, 245, 1),
                        ),
                        AppSpacing.sizedBoxMd,
                        AppText(
                          TranslationKeys.authAccountInfoOnlyLogin.tr(ref),
                          style: TextStyles.caption(
                            context,
                          ).copyWith(color: theme.hintColor),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleOtpFilled(String code) async {
    final trimmed = code.trim();
    if (AppValidations.validateOtp(trimmed) != null || trimmed.isEmpty) {
      return;
    }

    FocusScope.of(context).unfocus();

    // Extract mobile number from phoneNumber (format: "+1 1234567890")
    final phoneParts = widget.phoneNumber.split(' ');
    if (phoneParts.length < 2) {
      showErrorMessage(context, TranslationKeys.authInvalidPhoneFormat.tr(ref));
      return;
    }

    // API expects just the mobile number (10 digits), not country code
    final mobile = phoneParts
        .sublist(1)
        .join('')
        .replaceAll(RegExp(r'[^0-9]'), '');

    setState(() {
      _isVerifying = true;
    });

    try {
      // Call repository to verify OTP and handle registration if needed
      final response = await _authRepository.handlePhoneSignIn(
        mobile: mobile,
        otp: trimmed,
      );

      if (response.isSuccess && response.data != null) {
        final registerResponse = response.requiredData;

        // Check if user exists or needs to register
        if (registerResponse.data != null) {
          // User exists - update auth state and navigate to home
          final userData = registerResponse.data!;

          final authController = ref.read(authControllerProvider.notifier);
          authController.updateAuthState(
            uid: userData.id.toString(),
            email: userData.email,
            displayName: userData.name,
            photoUrl: userData.avatarUrl,
            phoneNumber: userData.phone,
          );

          invalidateUserSessionCaches(ref);

          showSuccessMessage(context, registerResponse.message);
        } else {
          // User not found - navigate to register screen to collect additional info
          if (mounted) {
            final registerData = {
              'phoneNumber': widget.phoneNumber,
              'countryId': widget.countryId,
            };
            context.push(RoutePath.register, extra: registerData);
          }
        }
      } else {
        final errorMessage =
            response.error?.message ??
            TranslationKeys.authVerificationFailed.tr(ref);
        showErrorMessage(context, errorMessage);
        Future.delayed(Duration(milliseconds: 800), () {
          _otpController.clear();
          _otpFocusNode.requestFocus();
        });
      }
    } catch (e) {
      showErrorMessage(
        context,
        TranslationKeys.authErrorOccurred
            .tr(ref)
            .replaceAll('{0}', e.toString()),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isVerifying = false;
        });
      }
    }
  }
}

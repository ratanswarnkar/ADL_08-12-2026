import 'package:grandMastii/core/localization/localization.dart';
import 'package:grandMastii/core/routes/route_config.dart';
import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/assets_const.dart';
import 'package:grandMastii/features/auth/providers/auth_provider.dart';
import 'package:grandMastii/features/settings/providers/config_provider.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:grandMastii/features/auth/state/auth_state.dart';
import 'package:grandMastii/features/auth/widgets/auth_brand_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class IntroScreenContent extends ConsumerStatefulWidget {
  const IntroScreenContent({super.key});

  @override
  ConsumerState<IntroScreenContent> createState() => _IntroScreenContentState();
}

class _IntroScreenContentState extends ConsumerState<IntroScreenContent>
    with SingleTickerProviderStateMixin {
  bool isAgreed = false;
  late final AnimationController _introCtrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );
  late final Animation<double> _intro = CurvedAnimation(
    parent: _introCtrl,
    curve: Curves.easeOutCubic,
  );
  late final TapGestureRecognizer _termsTap = TapGestureRecognizer()
    ..onTap = () {
      HapticFeedback.selectionClick();
      _navigateToTerms();
    };
  late final TapGestureRecognizer _privacyTap = TapGestureRecognizer()
    ..onTap = () {
      HapticFeedback.selectionClick();
      _navigateToPrivacyPolicy();
    };

  @override
  void dispose() {
    _introCtrl.dispose();
    _termsTap.dispose();
    _privacyTap.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _introCtrl.forward();
    // Set context in auth controller
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(authControllerProvider.notifier).setContext(context);
      }
    });

    // Listen to auth state changes and navigate when authenticated
    ref.listenManual(authControllerProvider, (previous, next) {
      if (next.isAuthenticated) {
        // Navigate to home when successfully authenticated
        final router = ref.read(appRouterProvider);
        router.go(RoutePath.home);
      } else if (next.hasError) {
        if (kDebugMode) {
          print('[IntroScreenContent] Auth error: ${next.errorMessage}');
        }
      }
    });
  }

  void _navigateToTerms() {
    final appConfig = ref.read(appConfigProvider);
    if (appConfig != null && appConfig.terms.isNotEmpty) {
      context.push(
        RoutePath.htmlContentView,
        extra: {
          'title': TranslationKeys.settingsTermsConditions.tr(ref),
          'content': appConfig.terms,
        },
      );
    } else {
      showErrorMessage(context, 'Terms of Use content is not available');
    }
  }

  void _navigateToPrivacyPolicy() {
    final appConfig = ref.read(appConfigProvider);
    if (appConfig != null && appConfig.privacyPolicy.isNotEmpty) {
      context.push(
        RoutePath.htmlContentView,
        extra: {
          'title': TranslationKeys.settingsPrivacyPolicy.tr(ref),
          'content': appConfig.privacyPolicy,
        },
      );
    } else {
      showErrorMessage(context, 'Privacy Policy content is not available');
    }
  }

  bool _requireAgreement() {
    if (isAgreed) return true;
    HapticFeedback.lightImpact();
    showErrorMessage(context, TranslationKeys.startUpPleaseAgreeToTerms.tr(ref));
    return false;
  }

  Future<void> _onGoogle() async {
    if (!_requireAgreement()) return;
    try {
      await ref.read(authControllerProvider.notifier).signInWithGoogle();
    } catch (e) {
      if (mounted) showErrorMessage(context, 'Google sign-in failed. Please try again.');
    }
  }

  void _onFacebook() {
    if (!_requireAgreement()) return;
    // The Facebook SDK and Meta app credentials are not configured in this
    // build yet; the backend endpoint (/api/auth/facebook) is ready.
    showErrorMessage(context, 'Facebook login is coming soon. Please use Google or WhatsApp.');
  }

  void _onWhatsApp() {
    if (!_requireAgreement()) return;
    context.push(RoutePath.whatsappLogin);
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final googleLoading = authState.status == AuthStatus.loading;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Stack(
      children: [
        // Readability scrim over the animated photo background.
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.35, 0.62, 1.0],
                  colors: [
                    Colors.black.withValues(alpha: 0.10),
                    Colors.black.withValues(alpha: 0.05),
                    const Color(0xFF1A0624).withValues(alpha: 0.88),
                    const Color(0xFF12041A),
                  ],
                ),
              ),
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Semantics(
                      button: true,
                      label: 'Change language',
                      child: GestureDetector(
                        onTap: () => context.push(RoutePath.systemLanguageScreen),
                        child: Container(
                          padding: EdgeInsets.all(AppSpacing.xs),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: .45),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.language, color: Colors.white70),
                        ),
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                FadeTransition(
                  opacity: _intro,
                  child: SlideTransition(
                    position: Tween(begin: const Offset(0, 0.06), end: Offset.zero)
                        .animate(_intro),
                    child: Column(
                      children: [
                        SizedBox(
                          height: ScreenSize.height * 0.12,
                          child: Image.asset(Graphics.appLogo, fit: BoxFit.contain),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Talk. Play. Connect.',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                            shadows: [Shadow(color: Colors.black54, blurRadius: 12)],
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Live voice rooms, friends and games',
                          style: TextStyle(color: Colors.white70, fontSize: 14),
                        ),
                        const SizedBox(height: 28),
                        Container(
                          padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(26),
                            border: Border.all(
                              color: const Color(0xFFFFD36E).withValues(alpha: 0.35),
                            ),
                          ),
                          child: Column(
                            children: [
                              AuthOptionButton(
                                label: 'Continue with Google',
                                leading: Image.asset(Graphics.google, width: 22, height: 22),
                                background: Colors.white,
                                foreground: const Color(0xFF1F1F1F),
                                loading: googleLoading,
                                onPressed: _onGoogle,
                              ),
                              const SizedBox(height: 12),
                              AuthOptionButton(
                                label: 'Continue with Facebook',
                                leading: const Icon(Icons.facebook, color: Colors.white, size: 26),
                                background: AuthBrand.facebookBlue,
                                foreground: Colors.white,
                                onPressed: _onFacebook,
                              ),
                              const SizedBox(height: 12),
                              AuthOptionButton(
                                label: 'Continue with WhatsApp',
                                leading: const WhatsAppGlyph(size: 26),
                                background: const Color(0xFF0E3B2E),
                                foreground: Colors.white,
                                borderColor: AuthBrand.whatsappGreen,
                                onPressed: _onWhatsApp,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                _agreementRow(),
                // Debug builds only: kDebugMode is a compile-time constant, so this
                // entry point is tree-shaken out of release/profile builds.
                if (kDebugMode) _developerTestLogin(),
                SizedBox(height: 12 + (bottomInset > 0 ? 0 : 8)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Developer-only shortcut to the existing phone + password login screen
  /// (backend `POST /api/login`, bcrypt-verified). No credentials are bundled.
  Widget _developerTestLogin() {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: TextButton.icon(
        onPressed: () => context.push(RoutePath.login),
        icon: const Icon(Icons.bug_report_outlined, size: 16, color: Colors.white54),
        label: const Text(
          'Developer Test Login (debug build only)',
          style: TextStyle(color: Colors.white54, fontSize: 12),
        ),
      ),
    );
  }

  Widget _agreementRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Semantics(
          checked: isAgreed,
          label: 'I agree to the Terms and Privacy Policy',
          child: GestureDetector(
            onTap: () => setState(() => isAgreed = !isAgreed),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFFFD36E), width: 2),
                color: isAgreed ? const Color(0xFFFFD36E) : Colors.transparent,
              ),
              child: isAgreed
                  ? const Icon(Icons.check, color: Color(0xFF1A0624), size: 15)
                  : null,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(color: Colors.white70, fontSize: 12.5, height: 1.4),
              children: [
                TextSpan(text: TranslationKeys.startUpAgreeTo.tr(ref)),
                TextSpan(
                  text: TranslationKeys.startUpTermsOfUse.tr(ref),
                  style: const TextStyle(
                    color: Color(0xFFFFD36E),
                    fontWeight: FontWeight.w700,
                    decoration: TextDecoration.underline,
                    decorationColor: Color(0xFFFFD36E),
                  ),
                  recognizer: _termsTap,
                ),
                TextSpan(text: TranslationKeys.startUpAnd.tr(ref)),
                TextSpan(
                  text: TranslationKeys.startUpPrivacyPolicy.tr(ref),
                  style: const TextStyle(
                    color: Color(0xFFFFD36E),
                    fontWeight: FontWeight.w700,
                    decoration: TextDecoration.underline,
                    decorationColor: Color(0xFFFFD36E),
                  ),
                  recognizer: _privacyTap,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget moreWayToLogin(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: Container(
            height: 1,
            // width: ScreenSize.width / 6,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFFF2D9A), Color(0xFF9B00CC)],
              ),
            ),
          ),
        ),
        AppSpacing.sizedBoxMd,
        AppText(
          TranslationKeys.startUpMoreWayToLogin.tr(ref),
          style: TextStyles.body1(context).copyWith(color: Colors.white),
        ),
        AppSpacing.sizedBoxMd,
        Expanded(
          child: Container(
            height: 1,
            // width: ScreenSize.width / 6,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFFF2D9A), Color(0xFF9B00CC)],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

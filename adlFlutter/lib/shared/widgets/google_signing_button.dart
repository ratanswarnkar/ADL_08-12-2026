import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/core/localization/extensions/translation_extension.dart';
import '../../core/localization/models/translation_keys.dart';
import '../../core/utils/app_messaging.dart';
import '../../core/utils/assets_const.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/start_up/widgets/social_login_button.dart';

class GoogleSigningButton extends ConsumerWidget {
  final bool isAgreed;
  const GoogleSigningButton(this.isAgreed, {super.key});
  //
  // static const String webClientId =
  //     '447395821575-9t2olsukf4pkopaif3ampeln0b2b6sn6.apps.googleusercontent.com';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SocialLoginButton(
      onTap: () => _handleGoogleSignIn(context, ref),
      label: "Sign in with Google",
      icon: Graphics.google,
      // color: const Color.fromRGBO(66, 134, 245, 1),
    );
  }

  Future<void> _handleGoogleSignIn(BuildContext context, WidgetRef ref) async {
    if (!isAgreed) {
      // Show error if user hasn't agreed to terms
      showErrorMessage(
        context,
        TranslationKeys.startUpPleaseAgreeToTerms.tr(ref),
      );
      return;
    }
    try {
      await ref.read(authControllerProvider.notifier).signInWithGoogle();
    } catch (e) {
      showErrorMessage(
        context,
        TranslationKeys.startUpSignInFailed
            .tr(ref)
            .replaceAll('{0}', e.toString()),
      );
    }
  }
}

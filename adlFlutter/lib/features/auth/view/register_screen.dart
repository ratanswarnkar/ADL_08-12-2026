import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/back_ground_theme.dart';
import '../../../core/utils/app_messaging.dart';
import '../../../core/utils/app_sizing.dart' show ScreenSize;
import '../../../core/utils/app_spacing.dart';
import '../../../shared/widgets/app_bar_back_button.dart';
import '../providers/auth_provider.dart';
import '../providers/session_cache.dart';
import '../providers/register_provider.dart';
import '../providers/register_state.dart';
import '../widgets/onboarding_progress_bar.dart';
import '../widgets/register_avatar_step.dart';
import '../widgets/register_dob_step.dart';
import '../widgets/register_gender_step.dart';
import '../widgets/register_nickname_step.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({
    super.key,
    this.phoneNumber,
    this.countryId,
    this.googleEmail,
    this.googleName,
    this.googlePhotoUrl,
  });

  final String? phoneNumber;
  final int? countryId;
  final String? googleEmail;
  final String? googleName;
  final String? googlePhotoUrl;

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  bool _dialogVisible = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final controller = ref.read(registerControllerProvider.notifier);
      controller.reset();

      // Set Google data if available (for Google sign-in flow)
      if (widget.googleEmail != null && widget.googleEmail!.isNotEmpty) {
        controller.setGoogleData(
          email: widget.googleEmail!,
          name: widget.googleName,
          photoUrl: widget.googlePhotoUrl,
        );
      } else {
        // Set phone number and country ID from OTP verification (legacy flow)
        // if (widget.phoneNumber != null && widget.phoneNumber!.isNotEmpty) {
        //   // Extract mobile number (format: "+1 1234567890")
        //   final phoneParts = widget.phoneNumber!.split(' ');
        //   if (phoneParts.length >= 2) {
        //     final mobile = phoneParts
        //         .sublist(1)
        //         .join('')
        //         .replaceAll(RegExp(r'[^0-9]'), '');
        //     controller.setPhoneNumber(mobile);
        //   }
        // }
        if (widget.phoneNumber != null && widget.phoneNumber!.isNotEmpty) {
          final mobile = widget.phoneNumber!.replaceAll(RegExp(r'[^0-9]'), '');
          controller.setPhoneNumber(mobile);

          print("REGISTER SET PHONE: $mobile"); // debug
        }
        // Set country ID if available
        if (widget.countryId != null) {
          controller.setCountryId(widget.countryId);
        }
      }
    });

    // Listen to auth state changes and navigate when authenticated
    ref.listenManual(authControllerProvider, (previous, next) {
      if (next.isAuthenticated) {
        print('[RegisterScreen] User authenticated - navigating to home');
        // final router = ref.read(appRouterProvider);
        // router.go(RoutePath.home);
      }
    });
    print("PHONE FROM PREVIOUS SCREEN: ${widget.phoneNumber}");
  }

  void _onStateChanged(RegisterState? previous, RegisterState next) {
    final pending = next.pendingGender;
    final previousPending = previous?.pendingGender;
    if (!mounted ||
        pending == null ||
        pending == previousPending ||
        _dialogVisible) {
      return;
    }

    _dialogVisible = true;
    Future<void>(() async {
      final confirmed = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (context) => RegisterGenderConfirmationDialog(
          gender: pending,
          onCancel: () => Navigator.of(context).pop(false),
          onConfirm: () => Navigator.of(context).pop(true),
        ),
      );

      if (!mounted) return;
      final controller = ref.read(registerControllerProvider.notifier);
      if (confirmed == true) {
        controller.confirmPendingGender();
      } else {
        controller.cancelPendingGender();
      }
      _dialogVisible = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<RegisterState>(registerControllerProvider, _onStateChanged);
    final state = ref.watch(registerControllerProvider);
    final controller = ref.read(registerControllerProvider.notifier);
    final theme = Theme.of(context);
    final int stepIndex;
    switch (state.step) {
      case RegisterStep.gender:
        stepIndex = 1;
        break;
      case RegisterStep.dob:
        stepIndex = 2;
        break;
      case RegisterStep.avatar:
        stepIndex = 3;
        break;
      case RegisterStep.nickname:
        stepIndex = 4;
        break;
      case RegisterStep.contentLanguage:
        // Commented out - will be implemented later
        stepIndex = 4; // Keep as last step for now
        break;
    }

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: SizedBox(
        height: ScreenSize.height,
        width: ScreenSize.width,
        child: AppImageBackground(
          child: SafeArea(
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                        vertical: AppSpacing.md,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          OnboardingProgressBar(
                            currentStep: stepIndex,
                            totalSteps: 4,
                          ),
                          SizedBox(height: AppSpacing.lg),
                          Row(
                            children: [
                              AppBackButton(
                                onTap: state.isSubmitting
                                    ? null
                                    : () {
                                        if (!state.canGoBack) {
                                          context.pop();
                                        } else {
                                          controller.goBack();
                                        }
                                      },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        switchInCurve: Curves.easeInOut,
                        switchOutCurve: Curves.easeInOut,
                        child: _buildStep(state, controller),
                      ),
                    ),
                  ],
                ),
                if (state.isSubmitting)
                  AbsorbPointer(
                    child: Container(
                      color: Colors.black.withValues(alpha: 0.3),
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStep(RegisterState state, RegisterController controller) {
    final isPhoneRegistration =
        widget.phoneNumber != null && widget.phoneNumber!.isNotEmpty;

    switch (state.step) {
      case RegisterStep.gender:
        return RegisterGenderStep(
          key: const ValueKey('register-gender-step'),
          selectedGender: state.selectedGender,
          onGenderTap: controller.requestGenderSelection,
        );
      case RegisterStep.dob:
        return RegisterDobStep(
          key: const ValueKey('register-dob-step'),
          initialDate: state.selectedDob,
          onNext: controller.setDob,
        );
      case RegisterStep.avatar:
        return RegisterAvatarStep(
          key: const ValueKey('register-avatar-step'),
          selectedAvatar: state.selectedAvatar,
          selectedInterests: state.selectedInterests,
          onAvatarSelected: controller.selectAvatar,
          onInterestToggle: controller.toggleInterest,
          onShuffleAvatar: () {
            // TODO: Hook to API-sourced avatar suggestions.
          },
          onNext: controller.completeAvatarStep,
        );
      case RegisterStep.nickname:
        return RegisterNicknameStep(
          key: const ValueKey('register-nickname-step'),
          avatarUrl: state.selectedAvatar,
          nickname: state.nickname,
          onNicknameChanged: controller.setNickname,
          onNext: () => _handleSubmitRegistration(context, controller),
          isSubmitEnabled: state.hasNickname && !state.isSubmitting,
          isLoading: state.isSubmitting,
          isPhoneRegistration: isPhoneRegistration,
        );
      case RegisterStep.contentLanguage:
        // Commented out - will be implemented later
        // For now, return nickname step as fallback
        return RegisterNicknameStep(
          key: const ValueKey('register-nickname-step-fallback'),
          avatarUrl: state.selectedAvatar,
          nickname: state.nickname,
          onNicknameChanged: controller.setNickname,
          onNext: () => _handleSubmitRegistration(context, controller),
          isSubmitEnabled: state.hasNickname && !state.isSubmitting,
          isLoading: state.isSubmitting,
          isPhoneRegistration: isPhoneRegistration,
        );
      // case RegisterStep.contentLanguage:
      //   return RegisterLanguageStep(
      //     key: const ValueKey('register-language-step'),
      //     selectedLanguage: state.selectedLanguage,
      //     onLanguageSelected: controller.setLanguage,
      //     onNext: () => _handleSubmitRegistration(context, controller),
      //     onSkip: () => _handleSubmitRegistration(context, controller),
      //     isNextEnabled: state.hasLanguage,
      //   );
    }
  }

  Future<void> _handleSubmitRegistration(
    BuildContext context,
    RegisterController controller,
  ) async {
    print('[RegisterScreen] _handleSubmitRegistration() called');

    try {
      await controller.submitRegistration();

      // Get the registered user data and update auth state
      final registerResponse = controller.getLastRegistrationResponse();
      if (registerResponse != null &&
          registerResponse.isSuccess &&
          registerResponse.data != null) {
        final userData = registerResponse.data!.data;
        if (userData != null) {
          final authController = ref.read(authControllerProvider.notifier);
          authController.updateAuthState(
            uid: userData.id.toString(),
            email: userData.email,
            displayName: userData.name,
            photoUrl: userData.avatarUrl,
            phoneNumber: userData.phone,
          );
          invalidateUserSessionCaches(ref);
          showSuccessMessage(context, registerResponse.data!.message);
        }
      }
    } catch (e) {
      print('[RegisterScreen] Registration error: $e');
      showErrorMessage(context, e.toString().replaceFirst('Exception: ', ''));
    }
  }
}

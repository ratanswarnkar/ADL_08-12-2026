import 'dart:async';
import 'dart:ui';
import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/auth/constants/avatar_presets.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/voice_call/providers/voice_call_provider.dart';
import 'package:grandMastii/features/voice_call/view/call_match_filter_screen.dart';
import 'package:grandMastii/features/voice_call/view/calling_screen.dart';
import 'package:grandMastii/features/voice_call/widgets/bg_galaxy_look.dart';
import 'package:grandMastii/features/voice_call/models/voice_call_models.dart';
import 'package:grandMastii/features/voice_call/widgets/connectiing_call.dart';
import 'package:grandMastii/features/voice_call/widgets/request_call.dart';
import 'package:grandMastii/shared/widgets/app_bar_back_button.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/app_spacing.dart';
import '../widgets/rules_sheet.dart';

class VoiceCallScreen extends ConsumerStatefulWidget {
  const VoiceCallScreen({super.key});

  @override
  ConsumerState<VoiceCallScreen> createState() => _VoiceCallScreenState();
}

class _VoiceCallScreenState extends ConsumerState<VoiceCallScreen> {
  @override
  Widget build(BuildContext context) {
    final voiceCallState = ref.watch(voiceCallProvider);

    return PopScope(
      canPop:
          voiceCallState.status == VoiceCallStateStatus.idle ||
          voiceCallState.status == VoiceCallStateStatus.ended ||
          voiceCallState.status == VoiceCallStateStatus.timeout ||
          voiceCallState.status == VoiceCallStateStatus.error,
      onPopInvokedWithResult: (didPop, res) {
        if (didPop) {
          // Handle back navigation for all states
          ref.read(voiceCallProvider.notifier).handleBackNavigation();
        }
      },
      child: Scaffold(
        backgroundColor: AppColor.bottomNavDarkBg,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          leading: AppBarBackButton(
            btnBgColor: AppColor.white.withValues(alpha:.04),
            btnColor: AppColor.white,
            onTap: (){
             final shouldGoBack= ref.read(voiceCallProvider.notifier).handleBackNavigation();
             if(shouldGoBack){
               context.pop();
             }
            },
          ),
          title: AppText(
            'Call match',
            style: TextStyles.heading3(context).copyWith(color: AppColor.white),
          ),
          backgroundColor: Colors.transparent,
          actions: [
            GestureDetector(
              onTap: () {
                context.push(RoutePath.feedback);
              },
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.white.withValues(alpha:.05),
                ),
                padding: EdgeInsets.all(AppSpacing.sm),
                child: Icon(Icons.error_outline, color: Colors.white),
              ),
            ),
            AppSpacing.sizedBoxMd,
            GestureDetector(
              onTap: () {
                showModalBottomSheet(
                  backgroundColor: AppColor.bottomNavDarkBg,
                  context: context,
                  builder: (_) {
                    return RulesSheet();
                  },
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.white.withValues(alpha:.05),
                ),
                padding: EdgeInsets.all(AppSpacing.sm),
                child: Icon(Icons.help_outline, color: Colors.white),
              ),
            ),
            AppSpacing.sizedBoxMd,
          ],
        ),
        body: BgGalaxyLook(
          child: SafeArea(child: _buildBody(context, voiceCallState)),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, VoiceCallState state) {
    switch (state.status) {
      case VoiceCallStateStatus.idle:
        return CallMatchScreen();
      case VoiceCallStateStatus.requesting:
        return RequestCall();
      case VoiceCallStateStatus.waiting:
        return _buildWaitingScreen(context);
      case VoiceCallStateStatus.matched || VoiceCallStateStatus.connecting:
        // Skip matched screen, go directly to connecting
        return ConnectingCall(state);
      case VoiceCallStateStatus.connected:
        return _buildConnectedScreen(context, state);
      case VoiceCallStateStatus.ended:
        return _buildEndedScreen(context, state);
      case VoiceCallStateStatus.timeout:
        return _buildTimeoutScreen(context);
      case VoiceCallStateStatus.error:
        return _buildErrorScreen(context, state);
    }
  }

  Widget _buildWaitingScreen(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: ScreenSize.width / 2,
          height: ScreenSize.width / 2,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.orange.withValues(alpha:0.3),
            border: Border.all(color: Colors.orange, width: 3),
          ),
          child: Icon(CupertinoIcons.clock, color: AppColor.white, size: 50),
        ),
        AppSpacing.sizedBoxXl,
        AppText(
          'Waiting for match...',
          style: TextStyles.heading2(context).copyWith(color: AppColor.white),
        ),
        AppSpacing.sizedBoxMd,
        AppText(
          'Someone will be with you shortly',
          style: TextStyles.body(
            context,
          ).copyWith(color: AppColor.white.withValues(alpha:.7)),
        ),
        AppSpacing.sizedBoxXl,
        AppButton(text: 'Cancel'),
        ElevatedButton(
          onPressed: () =>
              ref.read(voiceCallProvider.notifier).cancelMatching(),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red.withValues(alpha:0.2),
            foregroundColor: Colors.red,
          ),
          child: const AppText('Cancel'),
        ),
      ],
    );
  }

  Widget _buildConnectedScreen(BuildContext context, VoiceCallState state) {
    final duration = ref.watch(voiceCallDurationProvider);
    final remainingTime = ref.watch(voiceCallRemainingTimeProvider);
    final match = state.currentMatch;

    // Get current user and other user from match
    final localProvider = ref.read(localUserProvider);
    final currentUserId =
        localProvider.value!.id; // Replace with actual current user ID
    final currentUser = match!.getOtherUserProfile(
      currentUserId == match.user1Id ? match.user2Id : match.user1Id,
    );
    final otherUser = match.getOtherUserProfile(currentUserId);

    return CallingScreen(
      duration: duration,
      remainingTime: remainingTime,
      currentUse: currentUser,
      otherUser: otherUser,
      state: state,
    );
  }

  Widget _buildEndedScreen(BuildContext context, VoiceCallState state) {
    // Auto-navigate back to match screen after 3 seconds
    // _autoNavigateTimer?.cancel(); // Cancel any existing timer
    // _autoNavigateTimer = Timer(const Duration(seconds: 3), () {
    //   if (mounted && state.status == VoiceCallStateStatus.ended) {
    //     context.go(RoutePath.callMatchScreen);
    //   }
    // });

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.grey.withValues(alpha:0.3),
            border: Border.all(color: Colors.grey, width: 3),
          ),
          child: Icon(
            CupertinoIcons.phone_down_fill,
            color: AppColor.white,
            size: 50,
          ),
        ),
        AppSpacing.sizedBoxXl,
        AppText(
          'Call Ended',
          style: TextStyles.heading2(context).copyWith(color: AppColor.white),
        ),
        AppSpacing.sizedBoxMd,
        AppText(
          'Returning to match screen...',
          style: TextStyles.body(
            context,
          ).copyWith(color: AppColor.white.withValues(alpha:.7)),
        ),
        AppSpacing.sizedBoxXl,
        ElevatedButton(
          onPressed: () => context.go(RoutePath.callMatchScreen),
          child: const Text('Back to Match'),
        ),
      ],
    );
  }

  Widget _buildTimeoutScreen(BuildContext context) {
    // Auto-navigate back to match screen after 3 seconds
    // _autoNavigateTimer?.cancel(); // Cancel any existing timer
    // _autoNavigateTimer = Timer(const Duration(seconds: 3), () {
    //   if (mounted) {
    //     context.go(RoutePath.callMatchScreen);
    //   }
    // });

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.orange.withValues(alpha:0.3),
            border: Border.all(color: Colors.orange, width: 3),
          ),
          child: Icon(CupertinoIcons.clock, color: AppColor.white, size: 50),
        ),
        AppSpacing.sizedBoxXl,
        AppText(
          'No Match Found',
          style: TextStyles.heading2(context).copyWith(color: AppColor.white),
        ),
        AppSpacing.sizedBoxMd,
        AppText(
          'Returning to match screen...',
          style: TextStyles.body(
            context,
          ).copyWith(color: AppColor.white.withValues(alpha:.7)),
        ),
        AppSpacing.sizedBoxXl,
        ElevatedButton(
          onPressed: () => context.go(RoutePath.callMatchScreen),
          child: const Text('Back to Match'),
        ),
      ],
    );
  }

  Widget _buildErrorScreen(BuildContext context, VoiceCallState state) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.red.withValues(alpha:0.3),
            border: Border.all(color: Colors.red, width: 3),
          ),
          child: Icon(
            CupertinoIcons.exclamationmark_triangle,
            color: Colors.red,
            size: 50,
          ),
        ),
        AppSpacing.sizedBoxXl,
        AppText(
          'Connection Error',
          style: TextStyles.heading2(context).copyWith(color: AppColor.white),
        ),
        AppSpacing.sizedBoxMd,
        AppText(
          state.error ?? 'Something went wrong',
          style: TextStyles.body(
            context,
          ).copyWith(color: AppColor.white.withValues(alpha:.7)),
          textAlign: TextAlign.center,
        ),
        AppSpacing.sizedBoxXl,
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () => ref.read(voiceCallProvider.notifier).reset(),
              child: const Text('Retry'),
            ),
            AppSpacing.sizedBoxMd,
            ElevatedButton(
              onPressed: () => context.pop(),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.grey),
              child: const Text('Back'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFilterButton(
    BuildContext context,
    String title,
    String subtitle,
    VoidCallback onPressed,
  ) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white.withValues(alpha:0.1),
        foregroundColor: AppColor.white,
        padding: EdgeInsets.all(AppSpacing.lg),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  title,
                  style: TextStyles.heading4(context).copyWith(
                    color: AppColor.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                AppSpacing.sizedBoxXs,
                AppText(
                  subtitle,
                  style: TextStyles.body(context).copyWith(
                    color: AppColor.white.withValues(alpha:0.7),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            CupertinoIcons.arrow_right,
            color: AppColor.white.withValues(alpha:0.5),
          ),
        ],
      ),
    );
  }

  Widget _buildCallUserProfile(String name, String avatarUrl) {
    return Column(
      children: [
        CircleAvatar(radius: 40, backgroundImage: NetworkImage(avatarUrl)),
        AppSpacing.sizedBoxMd,
        AppText(
          name,
          style: TextStyles.body1(context).copyWith(color: AppColor.white),
        ),
      ],
    );
  }

  Widget _buildCallControlButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    Color? backgroundColor,
    Color? iconColor,
    bool isActive = true,
  }) {
    return Column(
      children: [
        ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: backgroundColor ?? Colors.white.withValues(alpha:0.2),
            shape: const CircleBorder(),
            padding: EdgeInsets.all(AppSpacing.lg),
          ),
          child: Icon(
            icon,
            color: iconColor ?? (isActive ? AppColor.white : Colors.grey),
            size: 24,
          ),
        ),
        AppSpacing.sizedBoxSm,
        AppText(
          label,
          style: TextStyles.caption(
            context,
          ).copyWith(color: AppColor.white.withValues(alpha:0.8), fontSize: 10),
        ),
      ],
    );
  }

  void _startMatching(String filterType) {
    ref.read(voiceCallProvider.notifier).startMatching(filterType: filterType);
  }
}

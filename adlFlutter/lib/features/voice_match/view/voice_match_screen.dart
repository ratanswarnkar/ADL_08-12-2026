import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/voice_match/providers/audio_player_controller.dart';
import 'package:grandMastii/features/voice_match/providers/voice_match_provider.dart';
import 'package:grandMastii/shared/widgets/app_app_bar.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../widgets/todays_swipe_limit_reached.dart';
import '../widgets/swipeable_card_stack.dart';

class VoiceMatchScreen extends ConsumerStatefulWidget {
  const VoiceMatchScreen({super.key});

  @override
  ConsumerState<VoiceMatchScreen> createState() => _VoiceMatchScreenState();
}

class _VoiceMatchScreenState extends ConsumerState<VoiceMatchScreen>
    with WidgetsBindingObserver {
  int _swipeCount = 0;
  int _matchCount = 0;
  final int _maxSwipes = 10;
  AudioPlayerController? _audioController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Don't auto-play audio - only play when user clicks play button
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Store the controller reference when dependencies change
    _audioController = ref.read(audioPlayerProvider.notifier);

    // Always refresh data when visiting the screen (if data is older than 1 minute)
    // This ensures fresh data on every screen visit, not just when provider is created
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final voiceMatchState = ref.read(voiceMatchProvider);
      final lastUpdated = voiceMatchState.lastUpdated;
      final shouldRefresh =
          lastUpdated == null ||
          DateTime.now().difference(lastUpdated).inMinutes >
              1; // Refresh if data is older than 1 minute

      if (shouldRefresh &&
          !voiceMatchState.isLoading &&
          !voiceMatchState.isRefreshing) {
        if (kDebugMode) {
          print('VoiceMatchScreen: Refreshing data on screen visit');
        }
        ref.read(voiceMatchProvider.notifier).refresh();
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // Stop audio when leaving the screen - use stored controller reference
    _audioController?.stop();
    super.dispose();
  }

  @override
  void deactivate() {
    // Stop audio when screen is deactivated (navigating away)
    _audioController?.stop();
    super.deactivate();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    // Stop audio when app goes to background - no background audio support
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      // Stop audio completely when app is minimized/backgrounded
      _audioController?.stop();
    }
  }

  void _onSwipe(String direction, WidgetRef ref) {
    if (_swipeCount >= _maxSwipes) return;

    // Stop audio when swiping to a new card
    _audioController?.stop();

    // Get current user and perform swipe action
    final currentUser = ref.read(currentVoiceMatchUserProvider);
    if (currentUser != null) {
      ref
          .read(voiceMatchProvider.notifier)
          .swipeUser(currentUser.id, direction);
    }

    setState(() {
      _swipeCount++;
      if (direction == 'right' || direction == 'super') {
        _matchCount++;
      }
    });
  }

  void _onCardShown() {
    // Don't auto-play audio - user must click play button
    // Audio will be stopped when card is shown (handled in _onSwipe)
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        final voiceMatchState = ref.watch(voiceMatchProvider);
        final isLoading = voiceMatchState.isLoading;
        final isRefreshing = voiceMatchState.isRefreshing;
        final error = voiceMatchState.error;
        final users = voiceMatchState.availableUsers;
        final hasDataLoaded =
            voiceMatchState.lastUpdated != null; // Have we loaded cached data?
        final hasReachedLimit = _swipeCount >= _maxSwipes;
        final noMoreProfiles =
            hasDataLoaded && users.isEmpty && !isLoading && !isRefreshing;

        // Stop audio when limit is reached
        if (hasReachedLimit) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _audioController?.stop();
          });
        }

        return PopScope(
          canPop: true,
          onPopInvoked: (didPop) {
            if (didPop) {
              // Stop audio when back button is pressed
              _audioController?.stop();
            }
          },
          child: Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            appBar: AppAppBar(
              title: 'Match ($_matchCount/$_maxSwipes)',
              actions: [
                GestureDetector(
                  onTap: () {
                    // Navigate to voice verification screen
                    context.push(RoutePath.voiceVerification);
                  },
                  child: Container(
                    padding: EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: AppColor.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      CupertinoIcons.mic,
                      color: AppColor.white,
                      size: AspectSize.scale(context, 16),
                    ),
                  ),
                ),
                AppSpacing.sizedBoxMd,
              ],
            ),
            body: Container(
              alignment: Alignment.center,
              padding: EdgeInsetsGeometry.only(
                left: AppSpacing.md,
                top: AppSpacing.lg,
                right: AppSpacing.md,
                bottom: AppSpacing.bottomPad(context) + AppSpacing.md,
              ),
              child: isLoading && !hasDataLoaded
                  ? const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : error != null && users.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppText('Error: $error'),
                          AppSpacing.sizedBoxMd,
                          ElevatedButton(
                            onPressed: () =>
                                ref.read(voiceMatchProvider.notifier).refresh(),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    )
                  : noMoreProfiles
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            CupertinoIcons.person_2_fill,
                            size: 64,
                            color: AppColor.primary.withValues(alpha:0.5),
                          ),
                          AppSpacing.sizedBoxLg,
                          AppText(
                            'No more profiles to show',
                            style: TextStyles.heading2(
                              context,
                            ).copyWith(color: AppColor.primary),
                          ),
                          AppSpacing.sizedBoxMd,
                          AppText(
                            'Check back later for new matches!',
                            style: TextStyles.body(
                              context,
                            ).copyWith(color: Colors.grey[600]),
                            textAlign: TextAlign.center,
                          ),
                          AppSpacing.sizedBoxLg,
                          ElevatedButton(
                            onPressed: () =>
                                ref.read(voiceMatchProvider.notifier).refresh(),
                            child: const Text('Refresh'),
                          ),
                        ],
                      ),
                    )
                  : hasReachedLimit
                  ? const TodaySwipeLimitReached()
                  : (isRefreshing)
                  ? const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColor.primary,
                        ),
                      ),
                    )
                  : SwipeableCardStack(
                      users: users,
                      onSwipe: (direction) => _onSwipe(direction, ref),
                      onCardShown: _onCardShown,
                    ),
            ),
          ),
        );
      },
    );
  }
}

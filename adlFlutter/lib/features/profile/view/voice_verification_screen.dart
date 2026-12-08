import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/core/utils/audio_playback_coordinator.dart';
import 'package:grandMastii/features/social_media/providers/audio_recorder_provider.dart';
import 'package:grandMastii/features/social_media/repository/social_media_repository.dart';
import 'package:grandMastii/features/profile/repository/profile_repository.dart';
import 'package:grandMastii/features/profile/models/profile_update_request.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:just_audio/just_audio.dart';
import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:grandMastii/shared/widgets/app_bar_back_button.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class VoiceVerificationScreen extends ConsumerStatefulWidget {
  const VoiceVerificationScreen({super.key});

  @override
  ConsumerState<VoiceVerificationScreen> createState() =>
      _VoiceVerificationScreenState();
}

class _VoiceVerificationScreenState
    extends ConsumerState<VoiceVerificationScreen> {
  bool _isVerifying = false;
  bool _verificationComplete = false;
  bool _verificationPassed = false;
  String _verificationMessage = '';

  @override
  void initState() {
    super.initState();
    // Reset any existing recording state when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(audioRecorderProvider.notifier).reset();
    });
  }

  Future<void> _verifyVoice() async {
    final recorderState = ref.read(audioRecorderProvider);
    final recorder = ref.read(audioRecorderProvider.notifier);

    if (recorderState.filePath == null) {
      showErrorMessage(context, 'Please record your voice first');
      return;
    }

    if (recorderState.duration < const Duration(seconds: 5)) {
      showErrorMessage(context, 'Recording must be at least 5 seconds long');
      return;
    }

    if (recorderState.duration > const Duration(seconds: 20)) {
      showErrorMessage(context, 'Recording must be no longer than 20 seconds');
      return;
    }

    setState(() {
      _isVerifying = true;
      _verificationComplete = false;
    });

    // Simulate voice verification process
    await Future.delayed(const Duration(seconds: 2));

    // For demo purposes, we'll use a simple validation
    // In a real app, this would involve speech-to-text comparison
    final passed = _validateRecording(recorderState);

    if (passed) {
      // Upload audio to Cloudinary and update profile
      try {
        final audioUrl = await _uploadVoiceAndUpdateProfile(
          recorderState.filePath!,
        );
        setState(() {
          _isVerifying = false;
          _verificationComplete = true;
          _verificationPassed = true;
          _verificationMessage =
              'Voice recorded successfully! Your voice has been added to your profile.';
        });
        debugPrint('Voice uploaded successfully: $audioUrl');
      } catch (e) {
        setState(() {
          _isVerifying = false;
          _verificationComplete = true;
          _verificationPassed = false;
          _verificationMessage = 'Voice recording failed. Please try again.';
        });
        await recorder.reset();
      }
    } else {
      setState(() {
        _isVerifying = false;
        _verificationComplete = true;
        _verificationPassed = false;
        _verificationMessage =
            'Recording duration is not valid. Please record between 5-20 seconds.';
      });
      // Reset recording for retry if failed
      await recorder.reset();
    }
  }

  Future<String> _uploadVoiceAndUpdateProfile(String audioPath) async {
    try {
      // Get current user
      final user = ref.read(localUserProvider).value;
      if (user == null) {
        throw Exception('User not found');
      }

      // Upload audio to Cloudinary
      final repository = SocialMediaRepository();
      final audioUrls = await repository.uploadAudios(
        audioPaths: [audioPath],
        userId: user.id,
      );
      if (audioUrls.isEmpty) {
        throw Exception('Failed to upload audio');
      }

      final audioUrl = audioUrls.first;

      // Update profile with verify_audio
      final profileRepository = ProfileRepository();
      final updateRequest = ProfileUpdateRequest(
        userId: user.id,
        verifyAudio: audioUrl,
      );

      await profileRepository.updateProfile(updateRequest);

      // Refresh local user data
      await profileRepository.fetchAndSaveProfile(user.id, user.id);
      ref.invalidate(localUserProvider);

      debugPrint('Voice verification successful, audio uploaded: $audioUrl');
      return audioUrl;
    } catch (e) {
      debugPrint('Error uploading voice and updating profile: $e');
      throw e;
    }
  }

  bool _validateRecording(AudioRecorderState recorderState) {
    // Simple duration validation: recording must be between 5-20 seconds
    final duration = recorderState.duration.inSeconds;
    return duration >= 5 && duration <= 20;
  }

  @override
  Widget build(BuildContext context) {
    final recorderState = ref.watch(audioRecorderProvider);
    final recorder = ref.read(audioRecorderProvider.notifier);

    return Scaffold(
      backgroundColor: AppColor.bottomNavDarkBg,
      appBar: AppBar(
        backgroundColor: AppColor.bottomNavDarkBg,
        elevation: 0,
        leading: AppBarBackButton(
          btnColor: AppColor.white,
          btnBgColor: AppColor.white.withValues(alpha: .07),
        ),
        title: AppText(
          'Voice Verification',
          style: TextStyles.heading4(context),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              AppSpacing.sizedBoxLg,

              // Instruction text
              AppText(
                'Please record your voice for 5-20 seconds:',
                style: TextStyles.heading4(
                  context,
                ).copyWith(color: AppColor.white),
                textAlign: TextAlign.center,
              ),

              AppSpacing.sizedBoxMd,

              // Recording info
              Container(
                padding: EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColor.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColor.primary.withValues(alpha: 0.3),
                    width: 2,
                  ),
                ),
                child: Column(
                  children: [
                    AppText(
                      'Record any content you want - introduce yourself, share your interests, or say anything that represents you!',
                      style: TextStyles.body(context).copyWith(
                        color: AppColor.white,
                        height: 1.6,
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    AppSpacing.sizedBoxSm,
                    AppText(
                      'Recording must be 5-20 seconds long',
                      style: TextStyles.caption(
                        context,
                      ).copyWith(color: Colors.white70, fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              AppSpacing.sizedBoxXl,

              // Recording section
              if (!_verificationComplete) ...[
                AppText(
                  recorderState.isRecording
                      ? 'Recording... Keep talking!'
                      : 'Tap the microphone to start recording',
                  style: TextStyles.body(
                    context,
                  ).copyWith(color: Colors.white70),
                  textAlign: TextAlign.center,
                ),

                AppSpacing.sizedBoxLg,

                // Recording duration
                if (recorderState.duration > Duration.zero)
                  AppText(
                    _formatDuration(recorderState.duration),
                    style: TextStyles.heading2(
                      context,
                    ).copyWith(color: AppColor.white, letterSpacing: 2),
                  ),

                AppSpacing.sizedBoxLg,

                // Record button
                GestureDetector(
                  onTap: () async {
                    if (recorderState.isRecording) {
                      await recorder.stopRecording();
                    } else {
                      await recorder.startRecording();
                    }
                  },
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: recorderState.isRecording
                            ? [Colors.redAccent, Colors.red]
                            : [AppColor.primary, AppColor.activeBlue],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color:
                              (recorderState.isRecording
                                      ? Colors.red
                                      : AppColor.primary)
                                  .withValues(alpha: 0.3),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Icon(
                      recorderState.isRecording
                          ? Icons.stop
                          : CupertinoIcons.mic,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                ),

                AppSpacing.sizedBoxXl,

                // Playback and action buttons
                if (recorderState.hasRecording &&
                    recorderState.filePath != null) ...[
                  AppSpacing.sizedBoxMd,
                  // Playback section
                  Container(
                    padding: EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColor.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColor.primary.withValues(alpha: 0.3),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          'Listen to your recording:',
                          style: TextStyles.body(context).copyWith(
                            color: AppColor.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        AppSpacing.sizedBoxSm,
                        _RecordingPlaybackPlayer(
                          filePath: recorderState.filePath!,
                          duration: recorderState.duration,
                        ),
                      ],
                    ),
                  ),
                  AppSpacing.sizedBoxMd,
                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          isEnabled: !_isVerifying,
                          text: 'Verify Voice',
                          onPressed: _verifyVoice,
                          isLoading: _isVerifying,
                        ),
                      ),
                      AppSpacing.sizedBoxMd,
                      TextButton(
                        onPressed: () async => recorder.reset(),
                        child: AppText(
                          'Retry',
                          style: TextStyles.body(
                            context,
                          ).copyWith(color: AppColor.primary),
                        ),
                      ),
                    ],
                  ),
                ],
              ] else ...[
                // Verification result
                Container(
                  padding: EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: _verificationPassed
                        ? Colors.green.withValues(alpha: 0.2)
                        : Colors.red.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _verificationPassed ? Colors.green : Colors.red,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        _verificationPassed ? Icons.check_circle : Icons.error,
                        color: _verificationPassed ? Colors.green : Colors.red,
                        size: 64,
                      ),
                      AppSpacing.sizedBoxMd,
                      AppText(
                        _verificationPassed ? 'Success!' : 'Failed',
                        style: TextStyles.heading3(context).copyWith(
                          color: _verificationPassed
                              ? Colors.green
                              : Colors.red,
                        ),
                      ),
                      AppSpacing.sizedBoxSm,
                      AppText(
                        _verificationMessage,
                        style: TextStyles.body(
                          context,
                        ).copyWith(color: AppColor.white),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),

                AppSpacing.sizedBoxXl,

                // Action buttons for result
                Row(
                  children: [
                    if (!_verificationPassed)
                      Expanded(
                        child: AppButton(
                          isEnabled: true,
                          text: 'Try Again',
                          onPressed: () {
                            setState(() {
                              _verificationComplete = false;
                              _verificationPassed = false;
                              _verificationMessage = '';
                            });
                          },
                        ),
                      ),
                    if (_verificationPassed)
                      Expanded(
                        child: AppButton(
                          isEnabled: true,
                          text: 'Continue',
                          onPressed: () {
                            context.pop(); // Go back to profile
                          },
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}

class _RecordingPlaybackPlayer extends StatefulWidget {
  const _RecordingPlaybackPlayer({
    required this.filePath,
    required this.duration,
  });

  final String filePath;
  final Duration duration;

  @override
  State<_RecordingPlaybackPlayer> createState() =>
      _RecordingPlaybackPlayerState();
}

class _RecordingPlaybackPlayerState extends State<_RecordingPlaybackPlayer> {
  late final AudioPlayer _player;
  bool _isPlaying = false;
  Duration _position = Duration.zero;
  StreamSubscription<PlayerState>? _playerStateSub;
  StreamSubscription<Duration>? _positionSub;
  final AudioPlaybackCoordinator _playbackCoordinator =
      AudioPlaybackCoordinator.instance;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    await _player.setFilePath(widget.filePath);
    _playerStateSub = _player.playerStateStream.listen((playerState) {
      if (!mounted) return;

      // Check if playback has completed
      final isCompleted =
          playerState.processingState == ProcessingState.completed;
      final isPlaying = playerState.playing && !isCompleted;

      setState(() => _isPlaying = isPlaying);

      // Don't auto-seek when completed - just stop
    });
    _positionSub = _player.positionStream.listen((position) {
      if (!mounted) return;
      setState(() => _position = position);
    });
  }

  Future<void> _togglePlayback() async {
    if (_player.playerState.playing) {
      await _player.pause();
      _playbackCoordinator.release(_player);
    } else {
      await _playbackCoordinator.activate(_player);
      // If playback completed (position at end), restart from beginning
      if (_position >= widget.duration - Duration(milliseconds: 100)) {
        await _player.seek(Duration.zero);
      }
      await _player.play();
    }
  }

  @override
  void dispose() {
    _playerStateSub?.cancel();
    _positionSub?.cancel();
    _playbackCoordinator.release(_player);
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: _togglePlayback,
            icon: Icon(
              _isPlaying ? Icons.pause_circle : Icons.play_circle_fill,
              color: AppColor.white,
              size: 32,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SimpleFrequencyVisualizer(isActive: _isPlaying),
                AppSpacing.sizedBoxXs,
                AppText(
                  '${_formatDuration(_position)} / ${_formatDuration(widget.duration)}',
                  style: TextStyles.caption(
                    context,
                  ).copyWith(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}

class _SimpleFrequencyVisualizer extends StatefulWidget {
  const _SimpleFrequencyVisualizer({required this.isActive});

  final bool isActive;

  @override
  State<_SimpleFrequencyVisualizer> createState() =>
      _SimpleFrequencyVisualizerState();
}

class _SimpleFrequencyVisualizerState extends State<_SimpleFrequencyVisualizer>
    with SingleTickerProviderStateMixin {
  static const _barCount = 12;
  late final AnimationController _controller;
  late List<double> _phaseOffsets;
  final math.Random _random = math.Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..addListener(() => setState(() {}));
    _phaseOffsets = List<double>.generate(
      _barCount,
      (_) => _random.nextDouble() * math.pi * 2,
    );
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant _SimpleFrequencyVisualizer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isActive != widget.isActive) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    if (widget.isActive) {
      if (!_controller.isAnimating) {
        _controller.repeat();
      }
    } else {
      if (_controller.isAnimating) {
        _controller.stop();
        _controller.value = 0;
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 8,
      width: double.infinity,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(_barCount, (index) {
          final phase = _phaseOffsets[index];
          final baseWave = math.sin((_controller.value * math.pi * 2) + phase);
          final normalizedWave = (baseWave + 1) / 2;
          final activeWave = widget.isActive ? normalizedWave : 0.1;
          final height = lerpDouble(2, 8, activeWave.clamp(0.1, 1.0))!;
          return Expanded(
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 1),
              height: height,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    AppColor.primary.withValues(alpha: 0.8),
                    AppColor.activeBlue,
                  ],
                ),
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          );
        }),
      ),
    );
  }
}

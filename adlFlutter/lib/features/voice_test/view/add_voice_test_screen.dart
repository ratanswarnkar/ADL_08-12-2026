import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:grandMastii/core/api/services/media_service.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/settings/models/voice_test_question.dart';
import 'package:grandMastii/features/settings/providers/config_provider.dart';
import 'package:grandMastii/shared/widgets/app_bar_back_button.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AddVoiceTestScreen extends ConsumerStatefulWidget {
  const AddVoiceTestScreen({
    super.key,
    required this.question,
    required this.onComplete,
  });

  final VoiceTestQuestion question;
  final Function(String selectedOption, String? audioUrl) onComplete;

  @override
  ConsumerState<AddVoiceTestScreen> createState() => _AddVoiceTestScreenState();
}

class _AddVoiceTestScreenState extends ConsumerState<AddVoiceTestScreen> {
  bool _isRecording = false;
  bool _recordingCompleted = false;
  String? _audioFilePath;
  String? _selectedOption;
  Duration _recordingDuration = Duration.zero;
  Timer? _recordingTimer;
  String? bgImage;

  @override
  void initState() {
    super.initState();
    _loadBackgroundImage();
    _resetState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Ensure background image is loaded
    if (bgImage == null) {
      _loadBackgroundImage();
    }
  }

  @override
  void activate() {
    super.activate();
    // Reset state when screen becomes active again
    // This handles cases where user navigates back without completing
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_isRecording && !_recordingCompleted) {
        _resetState();
      }
    });
  }

  @override
  void didUpdateWidget(covariant AddVoiceTestScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reset state if the question changed
    if (oldWidget.question.id != widget.question.id) {
      _resetState();
    }
  }

  void _loadBackgroundImage() {
    try {
      final image = ref.read(getRandomBgProvider)();
      if (image != null && image.isNotEmpty && mounted) {
        setState(() {
          bgImage = image;
        });
      }
    } catch (e) {
      debugPrint('Error loading background image: $e');
      // Keep bgImage as null, will use gradient fallback
    }
  }

  void _resetState() {
    _isRecording = false;
    _recordingCompleted = false;
    _audioFilePath = null;
    _selectedOption = null;
    _recordingDuration = Duration.zero;
    _recordingTimer?.cancel();
    _recordingTimer = null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Container(
        decoration: BoxDecoration(
          image: bgImage != null
              ? DecorationImage(
                  image: NetworkImage(bgImage!),
                  fit: BoxFit.cover,
                )
              : null,
          gradient: bgImage == null
              ? LinearGradient(
                  colors: [
                    Colors.black,
                    Colors.grey.shade900,
                    Colors.black,
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                )
              : null,
        ),
        child: SafeArea(
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(
                child: ImageFiltered(
                  imageFilter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: Material(color: Colors.black.withValues(alpha: .2)),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Column(
                  children: [
                    // Header
                    Row(
                      children: [
                        AppBarBackButton(
                          btnBgColor: Colors.white.withValues(alpha:0.12),
                          btnColor: AppColor.white,
                          marginAllowed: false,
                          onTap: () => Navigator.of(context).pop(),
                        ),
                        Expanded(
                          child: Center(
                            child: AppText(
                              'Voice Test',
                              style: TextStyles.heading2(
                                context,
                              ).copyWith(color: Colors.white, fontSize: 20),
                            ),
                          ),
                        ),
                        SizedBox(width: 48), // Balance back button
                      ],
                    ),

                    SizedBox(height: ScreenSize.height / 12),

                    // Question Card
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(AppSpacing.md),
                      alignment: AlignmentGeometry.centerLeft,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha:0.45),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.white.withValues(alpha:0.3),
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha:0.35),
                            offset: const Offset(0, 24),
                            blurRadius: 48,
                          ),
                        ],
                      ),
                      child: Column(
                        // crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha:0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.graphic_eq_rounded,
                                  color: Colors.white,
                                  size: AspectSize.scale(context, 16),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: AppText(
                                  widget.question.question,
                                  style: TextStyles.body(context).copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          if (_recordingCompleted) ...[
                            SizedBox(height: AppSpacing.md),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: AppSpacing.xs,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.green.withValues(alpha:0.2),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.green.withValues(alpha:0.5),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.check_circle,
                                    color: Colors.green,
                                    size: 16,
                                  ),
                                  SizedBox(width: AppSpacing.xs),
                                  AppText(
                                    'Recording completed',
                                    style: TextStyles.caption(context).copyWith(
                                      color: Colors.green,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    Spacer(),

                    // Content based on state
                    if (!_isRecording && !_recordingCompleted)
                      _buildInitialView()
                    else if (_isRecording)
                      _buildRecordingView()
                    else if (_recordingCompleted)...[
                        _buildOptionsView(),
                        const Spacer(),
                      ],


                    // Action buttons
                    if (_recordingCompleted && _selectedOption != null) ...[
                      const Spacer(),
                      Padding(
                        padding: EdgeInsets.only(
                          bottom: AppSpacing.bottomPad(context),
                        ),
                        child: AppButton(
                          text: 'Continue',
                          onPressed: _handleContinue,
                          isEnabled: true,
                          height: 50,
                          color: AppColor.primary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      // bottomSheet: BottomSheet(
      //   backgroundColor: Colors.transparent,
      //   builder: (_){
      //   if (!_showRecorder && !_recordingCompleted) {
      //     return _buildRecorderView();
      //   } else if (_showRecorder) {
      //     return _buildRecorderView();
      //   }
      //   // else  (_recordingCompleted) {
      //       return _buildOptionsView();
      //     // }
      // }, onClosing: () {  },),
    );
  }

  Widget _buildInitialView() {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(AppSpacing.xl),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha:0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.mic_none,
            color: Colors.white,
            size: AspectSize.scale(context, 60),
          ),
        ),
        SizedBox(height: AppSpacing.lg),
        AppText(
          'Record your voice for this question',
          style: TextStyles.heading3(
            context,
          ).copyWith(color: Colors.white, fontWeight: FontWeight.w500),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: AppSpacing.sm),
        AppText(
          'Speak naturally and express your true preference',
          style: TextStyles.body(
            context,
          ).copyWith(color: Colors.white.withValues(alpha:0.8)),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: AppSpacing.xl),

        AppButton(
          width: ScreenSize.width / 1.5,
          text: 'Start Recording',
          onPressed: _startRecording,
          isEnabled: true,
          height: 50,
          color: AppColor.primary,
        ),
        AppSpacing.sizedBoxLg,
      ],
    );
  }

  Widget _buildRecordingView() {
    return Column(
      children: [
        // Animated Recording Indicator
        SizedBox(
          width: ScreenSize.width / 2,
          height: ScreenSize.width / 2,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Pulsing outer circles
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0.8, end: 1.2),
                duration: const Duration(milliseconds: 1000),
                curve: Curves.easeInOut,
                builder: (context, scale, child) {
                  return Transform.scale(
                    scale: scale,
                    child: Container(
                      width: ScreenSize.width / 3,
                      height: ScreenSize.width / 3,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.red.withValues(alpha:0.3),
                      ),
                    ),
                  );
                },
              ),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0.6, end: 1.0),
                duration: const Duration(milliseconds: 1500),
                curve: Curves.easeInOut,
                builder: (context, scale, child) {
                  return Transform.scale(
                    scale: scale,
                    child: Container(
                      width: ScreenSize.width / 4,
                      height: ScreenSize.width / 4,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.red.withValues(alpha:0.5),
                      ),
                    ),
                  );
                },
              ),

              // Inner microphone icon
              Container(
                width: ScreenSize.width / 6,
                height: ScreenSize.width / 6,
                decoration: BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.red.withValues(alpha:0.6),
                      blurRadius: 15,
                      spreadRadius: 3,
                    ),
                  ],
                ),
                child: Icon(
                  Icons.mic,
                  color: Colors.white,
                  size: AspectSize.scale(context, 40),
                ),
              ),

              // Recording indicator dots
              Positioned(
                top: 10,
                right: 10,
                child: AnimatedBuilder(
                  animation: AlwaysStoppedAnimation(_recordingDuration.inSeconds),
                  builder: (context, child) {
                    return Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: (_recordingDuration.inSeconds % 2 == 0)
                            ? Colors.white
                            : Colors.red,
                        shape: BoxShape.circle,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: AppSpacing.lg),

        // Recording Status
        AppText(
          'Recording...',
          style: TextStyles.heading2(context).copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),

        SizedBox(height: AppSpacing.sm),

        // Duration Display
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha:0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: AppText(
            _formatDuration(_recordingDuration),
            style: TextStyles.body(context).copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w500,
              fontSize: 18,
            ),
          ),
        ),

        SizedBox(height: AppSpacing.xl),

        // Stop Recording Button
        AppButton(
          text: 'Stop Recording',
          onPressed: _stopRecording,
          isEnabled: true,
          height: 50,
          color: Colors.red,
          width: ScreenSize.width / 2,
        ),
      ],
    );
  }

  Future<void> _startRecording() async {
    try {
      final path = await ChatMediaService.instance.startVoiceRecording();
      if (path != null) {
        setState(() {
          _isRecording = true;
          _audioFilePath = path;
          _recordingDuration = Duration.zero;
        });

        // Start timer to track duration
        _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
          if (mounted) {
            setState(() {
              _recordingDuration = Duration(seconds: _recordingDuration.inSeconds + 1);
            });
          }
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: AppText('Failed to start recording')),
      );
    }
  }

  Future<void> _stopRecording() async {
    try {
      _recordingTimer?.cancel();
      final path = await ChatMediaService.instance.stopVoiceRecording();

      if (path != null) {
        setState(() {
          _isRecording = false;
          _recordingCompleted = true;
          _audioFilePath = path;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: AppText('Failed to save recording')),
        );
        setState(() {
          _isRecording = false;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: AppText('Failed to stop recording')),
      );
      setState(() {
        _isRecording = false;
      });
    }
  }

  Widget _buildOptionsView() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          'Choose your preferred option:',
          style: TextStyles.heading3(
            context,
          ).copyWith(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        SizedBox(height: AppSpacing.lg),
        ...widget.question.options.map(
          (option) => Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.md),
            child: _OptionButton(
              option: option.option,
              isSelected: _selectedOption == option.option,
              onTap: () => setState(() => _selectedOption = option.option),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _handleContinue() async {
    if (_selectedOption != null && _audioFilePath != null) {
      // Show loading
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => Center(child: CircularProgressIndicator()),
      );

      try {
        // Upload audio to cloudinary
        final audioUrl = await ChatMediaService.instance.uploadVoiceRecording(
          _audioFilePath!,
          0, // Placeholder user ID
        );

        // Hide loading
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        }

        if (audioUrl != null) {
          // Clean up local file after successful upload
          _cleanupLocalFile();
          widget.onComplete(_selectedOption!, audioUrl);
          Navigator.of(context).pop();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: AppText('Failed to upload voice recording')),
          );
        }
      } catch (e) {
        // Hide loading
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: AppText('Failed to process voice recording')),
        );
      }
    }
  }

  void _cleanupLocalFile() {
    if (_audioFilePath != null) {
      try {
        final file = File(_audioFilePath!);
        if (file.existsSync()) {
          file.deleteSync();
        }
      } catch (e) {
        debugPrint('Error deleting local audio file: $e');
      }
    }
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _resetState();
    if (_isRecording) {
      ChatMediaService.instance.cancelRecording();
    }
    super.dispose();
  }
}

class _OptionButton extends StatelessWidget {
  const _OptionButton({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  final String option;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColor.primary.withValues(alpha:0.2)
              : Colors.black.withValues(alpha:0.4),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? AppColor.primary
                : Colors.white.withValues(alpha:0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: AppText(
                option,
                style: TextStyles.body(context).copyWith(
                  color: Colors.white,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle, color: AppColor.primary, size: 24),
          ],
        ),
      ),
    );
  }
}

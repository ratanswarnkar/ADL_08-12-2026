import 'dart:async';
import 'dart:io';
import 'package:grandMastii/core/api/services/media_service.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/audio_player_widget.dart';
import 'package:flutter/material.dart';

import '../../core/utils/cloudinary_service.dart';

enum VoiceRecorderMode {
  recording,
  playback,
}

class VoiceRecorderWidget extends StatefulWidget {
  const VoiceRecorderWidget({
    super.key,
    required this.onRecordingComplete,
    required this.onCancel,
    this.mode = VoiceRecorderMode.recording,
    this.title,
    this.maxDuration = const Duration(seconds: 30),
    this.showDuration = true,
    this.customRecordingUI,
    this.customPlaybackUI,
  });

  final Function(String audioUrl, Duration duration) onRecordingComplete;
  final VoidCallback onCancel;
  final VoiceRecorderMode mode;
  final String? title;
  final Duration maxDuration;
  final bool showDuration;
  final Widget? customRecordingUI;
  final Widget? customPlaybackUI;

  @override
  State<VoiceRecorderWidget> createState() => _VoiceRecorderWidgetState();
}

class _VoiceRecorderWidgetState extends State<VoiceRecorderWidget> {
  bool _isRecording = false;
  bool _isRecorded = false;
  String? _audioPath;
  int _recordingDuration = 0;
  Timer? _recordingTimer;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        // color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        bottom: AppSpacing.bottomPad(context),
        left: AppSpacing.md,
        right: AppSpacing.md,
        top: AppSpacing.sm,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Row(
            children: [
              IconButton(icon: Icon(Icons.close), onPressed: widget.onCancel),
              Expanded(
                child: Center(
                  child: AppText(
                    widget.title ?? (_isRecorded ? 'Voice Recorded' : 'Voice Recording'),
                    style: TextStyles.heading2(context).copyWith(fontSize: 18),
                  ),
                ),
              ),
              SizedBox(width: 48), // Balance the close button
            ],
          ),
          SizedBox(height: AppSpacing.lg),

          // Content based on mode
          if (widget.mode == VoiceRecorderMode.recording && !_isRecorded)
            _buildRecordingUI()
          else if (_isRecorded)
            _buildPlaybackUI(),

          SizedBox(height: AppSpacing.lg),

          // Control buttons
          if (!_isRecorded)
            _buildRecordingControls()
          else
            _buildPlaybackControls(),

          SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }

  Widget _buildRecordingUI() {
    if (widget.customRecordingUI != null) {
      return widget.customRecordingUI!;
    }

    return Container(
      height: ScreenSize.height / 6,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              child: Icon(
                _isRecording ? Icons.mic : Icons.mic_off,
                size: _isRecording ? AspectSize.scale(context, 70) : AspectSize.scale(context, 60),
                color: _isRecording ? Colors.red : Colors.grey,
              ),
            ),
            SizedBox(height: AppSpacing.sm),
            if (_isRecording && widget.showDuration)
              AppText(
                _formatDuration(_recordingDuration),
                style: TextStyles.body(context).copyWith(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              )
            else
              AppText(
                _isRecording ? 'Recording...' : 'Tap to start recording',
                style: TextStyles.body(context).copyWith(
                  color: _isRecording ? Colors.red : Colors.grey,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaybackUI() {
    if (widget.customPlaybackUI != null) {
      return widget.customPlaybackUI!;
    }

    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              AppText(
                'Listen to your recording:',
                style: TextStyles.body(context).copyWith(fontWeight: FontWeight.w500),
              ),
              SizedBox(height: AppSpacing.sm),
              AudioPlayerWidget(
                filePath: _audioPath!,
                duration: Duration(seconds: _recordingDuration),
                backgroundColor: Colors.white.withValues(alpha:0.5),
                textColor: Colors.black87,
                accentColor: AppColor.primary,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRecordingControls() {
    return AppButton(
      onPressed: _isRecording ? _stopRecording : _startRecording,
      width: ScreenSize.width / 2,
      text: _isRecording ? 'Stop' : 'Record',
      isEnabled: true,
      height: 45,
      color: _isRecording ? Colors.red : AppColor.primary,
    );
  }

  Widget _buildPlaybackControls() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _discardRecording,
                icon: Icon(Icons.delete),
                label: AppText('Discard'),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: Colors.red),
                  foregroundColor: Colors.red,
                ),
              ),
            ),
            Expanded(child: SizedBox(width: AppSpacing.md)),
            Expanded(
              child: AppButton(
                text: 'Use Recording',
                borderRadius: 10,
                height: 45,
                iconAlign: 'right',
                icon: Icons.check,
                onPressed: _useRecording,
                isEnabled: true,
              ),
            ),
          ],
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
          _audioPath = path;
          _recordingDuration = 0;
        });

        // Start timer to track duration
        _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
          if (mounted) {
            setState(() {
              _recordingDuration++;
            });
            // Auto-stop if max duration reached
            if (_recordingDuration >= widget.maxDuration.inSeconds) {
              _stopRecording();
            }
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
          _isRecorded = true;
          _audioPath = path;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: AppText('Failed to save recording')),
        );
        _resetRecording();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: AppText('Failed to stop recording')),
      );
      _resetRecording();
    }
  }

  Future<void> _useRecording() async {
    if (_audioPath == null) return;

    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(child: CircularProgressIndicator()),
    );

    try {
      // Validate file size before upload
      final validationError = await CloudinaryService.validateFileSize(_audioPath!, 'video');
      if (validationError != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: AppText(validationError)),
        );
        // Hide loading
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        }
        return;
      }

      // Upload to Cloudinary (or wherever the app stores voice recordings)
      final audioUrl = await ChatMediaService.instance.uploadVoiceRecording(
        _audioPath!,
        0, // Placeholder user ID
      );

      // Hide loading
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }

      if (audioUrl != null) {
        widget.onRecordingComplete(audioUrl, Duration(seconds: _recordingDuration));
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

  void _discardRecording() {
    // Clean up local file if it exists
    if (_audioPath != null) {
      try {
        final file = File(_audioPath!);
        if (file.existsSync()) {
          file.deleteSync();
        }
      } catch (e) {
        debugPrint('Error deleting local audio file: $e');
      }
    }
    _resetRecording();
  }

  void _resetRecording() {
    setState(() {
      _isRecording = false;
      _isRecorded = false;
      _audioPath = null;
      _recordingDuration = 0;
    });
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _recordingTimer?.cancel();
    if (_isRecording) {
      ChatMediaService.instance.cancelRecording();
    }
    // Clean up local audio file if it exists and wasn't used
    if (_audioPath != null && !_audioPath!.contains('cloudinary')) {
      try {
        final file = File(_audioPath!);
        if (file.existsSync()) {
          file.deleteSync();
        }
      } catch (e) {
        debugPrint('Error deleting local audio file on dispose: $e');
      }
    }
    super.dispose();
  }
}

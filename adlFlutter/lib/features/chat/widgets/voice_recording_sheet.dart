import 'dart:async';
import 'dart:io';
import 'package:grandMastii/core/api/services/media_service.dart';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/core/utils/cloudinary_service.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/audio_player_widget.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Voice recording modal sheet widget
class VoiceRecordingSheet extends StatefulWidget {
  const VoiceRecordingSheet({
    super.key,
    required this.onSend,
    required this.onCancel,
  });

  final Function(String audioUrl) onSend;
  final VoidCallback onCancel;

  @override
  State<VoiceRecordingSheet> createState() => _VoiceRecordingSheetState();
}

class _VoiceRecordingSheetState extends State<VoiceRecordingSheet> {
  bool _isRecording = false;
  bool _isRecorded = false;
  String? _audioPath;
  int _recordingDuration = 0;
  Timer? _recordingTimer;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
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
                    _isRecorded ? 'Voice Message' : 'Voice Recording',
                    style: TextStyles.heading2(context).copyWith(fontSize: 18),
                  ),
                ),
              ),
              SizedBox(width: 48), // Balance the close button
            ],
          ),
          SizedBox(height: AppSpacing.lg),

          // Recording visualization / Playback
          if (!_isRecorded)
            Container(
              height: ScreenSize.height / 8,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _isRecording ? Icons.mic : Icons.mic_off,
                      size: AspectSize.scale(context, 60),
                      color: _isRecording ? Colors.red : Colors.grey,
                    ),
                    SizedBox(height: AppSpacing.sm),
                    if (_isRecording)
                      AppText(
                        _formatDuration(_recordingDuration),
                        style: TextStyles.body(context).copyWith(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    else
                      AppText(
                        'Tap to start recording',
                        style: TextStyles.body(
                          context,
                        ).copyWith(color: Colors.grey),
                      ),
                  ],
                ),
              ),
            )
          else
            // Playback section
            Column(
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
                        style: TextStyles.body(
                          context,
                        ).copyWith(fontWeight: FontWeight.w500),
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
            ),

          SizedBox(height: AppSpacing.lg),

          // Control buttons
          if (!_isRecorded)
            AppButton(
              onPressed: _isRecording ? _stopRecording : _startRecording,
              width: ScreenSize.width / 2,
              text: _isRecording ? 'Stop' : 'Record',
              isEnabled: true,
              height: 45,
            )
          else
            Column(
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
                        text: 'Send',
                        borderRadius: 10,
                        height: 45,
                        iconAlign: 'right',
                        icon: Icons.send,
                        onPressed: _sendRecording,
                        isEnabled: true,
                      ),
                    ),
                  ],
                ),
              ],
            ),

          SizedBox(height: AppSpacing.sm),
        ],
      ),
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
          }
        });
      }
    } catch (e) {
      showErrorMessage(context, 'Failed to start recording');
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
          _audioPath = path; // Store local file path for playback
        });
      } else {
        showErrorMessage(context, 'Failed to save recording');
        _resetRecording();
      }
    } catch (e) {
      showErrorMessage(context, 'Failed to stop recording');
      _resetRecording();
    }
  }

  Future<void> _sendRecording() async {
    if (_audioPath == null) return;

    // Validate file size before upload
    final validationError = await CloudinaryService.validateFileSize(_audioPath!, 'video');
    if (validationError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: AppText(validationError)),
      );
      return;
    }

    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(child: CircularProgressIndicator()),
    );

    try {
      // Upload to Cloudinary
      final audioUrl = await ChatMediaService.instance.uploadVoiceRecording(
        _audioPath!,
        12, // Using a placeholder user ID - should be dynamic
      );

      // Hide loading
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }

      if (audioUrl != null) {
        widget.onSend(audioUrl);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: AppText('Failed to upload voice message')),
        );
      }
    } catch (e) {
      // Hide loading
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: AppText('Failed to send voice message')),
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
    // Clean up local audio file if it exists and wasn't sent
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

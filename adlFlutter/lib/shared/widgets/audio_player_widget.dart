import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/audio_playback_coordinator.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

/// Reusable audio player widget with playback controls and frequency visualizer
class AudioPlayerWidget extends StatefulWidget {
  const AudioPlayerWidget({
    super.key,
    this.filePath,
    this.audioUrl,
    required this.duration,
    this.backgroundColor,
    this.textColor,
    this.accentColor,
  }) : assert(filePath != null || audioUrl != null, 'Either filePath or audioUrl must be provided');

  final String? filePath;
  final String? audioUrl;
  final Duration duration;
  final Color? backgroundColor;
  final Color? textColor;
  final Color? accentColor;

  @override
  State<AudioPlayerWidget> createState() => _AudioPlayerWidgetState();
}

class _AudioPlayerWidgetState extends State<AudioPlayerWidget> {
  late final AudioPlayer _player;
  bool _isPlaying = false;
  bool _isLoading = false;
  bool _hasCompleted = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  StreamSubscription<PlayerState>? _playerStateSub;
  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<Duration?>? _durationSub;
  final AudioPlaybackCoordinator _playbackCoordinator =
      AudioPlaybackCoordinator.instance;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    setState(() => _isLoading = true);

    try {
      if (widget.filePath != null) {
        await _player.setFilePath(widget.filePath!);
      } else if (widget.audioUrl != null) {
        await _player.setUrl(widget.audioUrl!);
      }
    } catch (e) {
      debugPrint('Error initializing audio player: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }

    _playerStateSub = _player.playerStateStream.listen((playerState) {
      if (!mounted) return;

      // Check loading states
      final isLoading = playerState.processingState == ProcessingState.loading ||
                       playerState.processingState == ProcessingState.buffering;

      // Check if playback has completed
      final isCompleted =
          playerState.processingState == ProcessingState.completed;
      final isPlaying = playerState.playing && !isCompleted && !isLoading;

      setState(() {
        _isLoading = isLoading;
        _isPlaying = isPlaying;
        _hasCompleted = isCompleted;
      });

      // Reset completion state when playback starts
      if (isPlaying && !_isLoading) {
        setState(() => _hasCompleted = false);
      }

      // Don't auto-seek when completed - just stop
    });
    _positionSub = _player.positionStream.listen((position) {
      if (!mounted) return;
      setState(() => _position = position);
    });

    _durationSub = _player.durationStream.listen((duration) {
      if (!mounted || duration == null) return;
      setState(() => _duration = duration);
    });
  }

  Future<void> _togglePlayback() async {
    if (_isLoading) return; // Prevent interaction while loading

    if (_player.playerState.playing) {
      await _player.pause();
      _playbackCoordinator.release(_player);
    } else {
      await _playbackCoordinator.activate(_player);

      // Always seek to beginning if audio has completed or is at/near the end
      final isAtEnd = _position >= _duration - Duration(milliseconds: 500);

      if (_hasCompleted || isAtEnd) {
        await _player.seek(Duration.zero);
        setState(() => _hasCompleted = false); // Reset completion state
      }

      await _player.play();
    }
  }

  @override
  void dispose() {
    _playerStateSub?.cancel();
    _positionSub?.cancel();
    _durationSub?.cancel();
    _playbackCoordinator.release(_player);
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final backgroundColor = widget.backgroundColor ?? Colors.grey.shade100;
    final textColor = widget.textColor ?? Colors.black87;
    final accentColor = widget.accentColor ?? AppColor.primary;

    return Container(
      padding: EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            height: 32,
            child:  IconButton(
                    padding: EdgeInsets.zero,
                    onPressed: _togglePlayback,
                    icon: Icon(
                      _isPlaying ? Icons.pause_circle : Icons.play_circle_fill,
                      color: accentColor,
                      size: 32,
                    ),
                  ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FrequencyVisualizer(isActive: _isPlaying && !_isLoading, accentColor: accentColor),
                AppSpacing.sizedBoxXs,
                AppText(
                  '${_formatDuration(_position)} / ${_formatDuration(_duration > Duration.zero ? _duration : widget.duration)}',
                  style: TextStyles.caption(context).copyWith(
                    color: textColor.withValues(alpha:0.7),
                    fontSize: 12,
                  ),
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

/// Frequency visualizer widget for audio playback
class FrequencyVisualizer extends StatefulWidget {
  const FrequencyVisualizer({
    super.key,
    required this.isActive,
    this.accentColor,
  });

  final bool isActive;
  final Color? accentColor;

  @override
  State<FrequencyVisualizer> createState() => _FrequencyVisualizerState();
}

class _FrequencyVisualizerState extends State<FrequencyVisualizer>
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
  void didUpdateWidget(covariant FrequencyVisualizer oldWidget) {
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
    final accentColor = widget.accentColor ?? AppColor.primary;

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
                    accentColor.withValues(alpha:0.8),
                    accentColor,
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

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../../../core/utils/app_sizing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/audio_playback_coordinator.dart';

class VoicePlayButton extends StatefulWidget {
  const VoicePlayButton({required this.voiceUrl, required this.questionId});

  final String voiceUrl;
  final int questionId;

  @override
  State<VoicePlayButton> createState() => VoicePlayButtonState();
}

class VoicePlayButtonState extends State<VoicePlayButton>
    with TickerProviderStateMixin {
  late final AudioPlayer _player;
  late final AudioPlaybackCoordinator _playbackCoordinator;
  bool _isPlaying = false;
  bool _isLoading = false;
  bool _hasCompleted = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  StreamSubscription<PlayerState>? _playerStateSub;
  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<Duration?>? _durationSub;

  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _playbackCoordinator = AudioPlaybackCoordinator.instance;

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _setupAudioPlayer();
  }

  Future<void> _setupAudioPlayer() async {
    try {
      await _player.setUrl(widget.voiceUrl);

      _playerStateSub = _player.playerStateStream.listen((state) {
        if (mounted) {
          setState(() {
            _isPlaying = state.playing;
            _hasCompleted = state.processingState == ProcessingState.completed;
            if (_hasCompleted) {
              _animationController.stop();
              _animationController.reset();
            }
            // Stop animation if paused (either by user or by coordinator)
            if (!state.playing &&
                state.processingState != ProcessingState.completed) {
              _animationController.stop();
              _animationController.reset();
            }
          });
        }
      });

      _positionSub = _player.positionStream.listen((position) {
        if (mounted) {
          setState(() => _position = position);
        }
      });

      _durationSub = _player.durationStream.listen((duration) {
        if (mounted && duration != null) {
          setState(() => _duration = duration);
        }
      });
    } catch (e) {
      debugPrint('Error setting up audio player: $e');
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _playerStateSub?.cancel();
    _positionSub?.cancel();
    _durationSub?.cancel();
    _player.dispose();
    _playbackCoordinator.release(_player);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final iconSize = ScreenSize.width / 15;
    return GestureDetector(
      onTap: _togglePlayback,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _isPlaying ? _scaleAnimation.value : 1.0,
            child: Container(
              width: iconSize,
              height: iconSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _isPlaying
                    ? Colors.red.withValues(alpha: 0.8)
                    : Colors.white.withValues(alpha: 0.2),
                border: Border.all(
                  color: _isPlaying
                      ? Colors.red.withValues(alpha: 0.5)
                      : Colors.white.withValues(alpha: 0.3),
                  width: _isPlaying ? 2 : 1,
                ),
                boxShadow: _isPlaying
                    ? [
                        BoxShadow(
                          color: Colors.red.withValues(alpha: 0.4),
                          blurRadius: 15,
                          spreadRadius: 3,
                        ),
                      ]
                    : null,
              ),
              child: _buildIcon(),
            ),
          );
        },
      ),
    );
  }

  Widget _buildIcon() {
    if (_isLoading) {
      return const CircularProgressIndicator(
        color: Colors.white,
        strokeWidth: 2,
      );
    }

    if (_hasCompleted) {
      return Icon(
        Icons.replay,
        color: Colors.white,
        size: AspectSize.scale(context, 20),
      );
    }

    return Icon(
      _isPlaying ? Icons.pause : Icons.play_arrow,
      color: Colors.white,
      size: AspectSize.scale(context, 20),
    );
  }

  Future<void> _togglePlayback() async {
    try {
      if (_hasCompleted) {
        // Replay from beginning - activate coordinator first
        await _playbackCoordinator.activate(_player);
        await _player.seek(Duration.zero);
        await _player.play();
        setState(() {
          _hasCompleted = false;
          _animationController.repeat(reverse: true);
        });
      } else if (_isPlaying) {
        await _player.pause();
        _animationController.stop();
        _animationController.reset();
      } else {
        // Starting playback - activate coordinator first to pause any other players
        await _playbackCoordinator.activate(_player);
        setState(() => _isLoading = true);
        await _player.play();
        setState(() => _isLoading = false);
        _animationController.repeat(reverse: true);
      }
    } catch (e) {
      debugPrint('Error toggling playback: $e');
      setState(() => _isLoading = false);
    }
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svga/flutter_svga.dart';
import 'package:video_player/video_player.dart';

import '../../../shared/widgets/cached_image.dart';

/// Full-screen entry effect shown when a user joins the room.
/// Plays the joining user's applied entry effect (same lookup as room frames).
///
/// Owns its own lifetime: stays until the media finishes (or fails / times out)
/// and then calls [onDone], so a slow network load is not cut off by the
/// join banner timer.
class EntryEffectVideoOverlay extends StatefulWidget {
  const EntryEffectVideoOverlay({
    super.key,
    required this.effectUrl,
    this.onDone,
  });

  final String effectUrl;
  final VoidCallback? onDone;

  @override
  State<EntryEffectVideoOverlay> createState() =>
      _EntryEffectVideoOverlayState();
}

class _EntryEffectVideoOverlayState extends State<EntryEffectVideoOverlay>
    with SingleTickerProviderStateMixin {
  static const _loadTimeout = Duration(seconds: 12);
  static const _maxPlayDuration = Duration(seconds: 15);
  static const _imageDisplayDuration = Duration(seconds: 6);

  VideoPlayerController? _controller;
  SVGAAnimationController? _svgaController;
  bool _svgaReady = false;
  bool _finished = false;
  Timer? _lifetimeTimer;

  bool get _isSvgaUrl => isSvgaUrl(widget.effectUrl);

  bool get _isImageUrl {
    final url = widget.effectUrl.toLowerCase();
    return url.contains('.png') ||
        url.contains('.jpg') ||
        url.contains('.jpeg') ||
        url.contains('.gif') ||
        url.contains('.webp') ||
        url.contains('.svg');
  }

  bool get _isVideoUrl {
    if (_isSvgaUrl) return false;
    final url = widget.effectUrl.toLowerCase();
    return url.contains('.mp4') ||
        url.contains('.mov') ||
        url.contains('.webm') ||
        url.contains('.m3u8') ||
        !_isImageUrl;
  }

  @override
  void initState() {
    super.initState();
    if (_isSvgaUrl) {
      _startSvga();
    } else if (_isVideoUrl) {
      _startVideo();
    } else {
      _lifetimeTimer = Timer(_imageDisplayDuration, _finish);
    }
  }

  void _startVideo() {
    final controller = VideoPlayerController.networkUrl(
      Uri.parse(widget.effectUrl),
    );
    _controller = controller;
    _lifetimeTimer = Timer(_loadTimeout, () {
      if (!controller.value.isInitialized) _finish();
    });
    controller
        .initialize()
        .then((_) {
          if (!mounted || _finished) return;
          controller.setVolume(0);
          controller.setLooping(false);
          controller.addListener(_onVideoTick);
          controller.play();
          _restartLifetime(_maxPlayDuration);
          setState(() {});
        })
        .catchError((_) {
          _finish();
        });
  }

  void _startSvga() {
    final controller = SVGAAnimationController(vsync: this)..muted = true;
    _svgaController = controller;
    _lifetimeTimer = Timer(_loadTimeout, () {
      if (!_svgaReady) _finish();
    });
    SVGAParser.shared
        .decodeFromURL(widget.effectUrl)
        .then((videoItem) {
          if (!mounted || _finished) {
            videoItem.dispose();
            return;
          }
          controller.videoItem = videoItem;
          controller.addStatusListener((status) {
            if (status == AnimationStatus.completed) _finish();
          });
          controller.forward();
          _restartLifetime(_maxPlayDuration);
          setState(() => _svgaReady = true);
        })
        .catchError((_) {
          _finish();
        });
  }

  void _restartLifetime(Duration duration) {
    _lifetimeTimer?.cancel();
    _lifetimeTimer = Timer(duration, _finish);
  }

  void _onVideoTick() {
    final controller = _controller;
    if (controller == null || _finished || !mounted) return;
    final value = controller.value;
    if (value.hasError) {
      _finish();
      return;
    }
    if (value.isInitialized &&
        value.duration > Duration.zero &&
        value.position >= value.duration) {
      _finish();
    }
  }

  void _finish() {
    if (_finished || !mounted) return;
    _lifetimeTimer?.cancel();
    setState(() => _finished = true);
    widget.onDone?.call();
  }

  @override
  void dispose() {
    _lifetimeTimer?.cancel();
    _controller?.removeListener(_onVideoTick);
    _controller?.dispose();
    _svgaController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) return const SizedBox.shrink();

    if (_isSvgaUrl) {
      final controller = _svgaController;
      if (controller == null || !_svgaReady) return const SizedBox.shrink();
      return Positioned.fill(
        child: IgnorePointer(
          child: SVGAImage(controller, fit: BoxFit.cover),
        ),
      );
    }

    if (!_isVideoUrl) {
      return Positioned.fill(
        child: IgnorePointer(
          child: Image.network(
            widget.effectUrl,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
          ),
        ),
      );
    }

    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return const SizedBox.shrink();
    }
    return Positioned.fill(
      child: IgnorePointer(
        child: FittedBox(
          fit: BoxFit.cover,
          clipBehavior: Clip.hardEdge,
          child: SizedBox(
            width: controller.value.size.width,
            height: controller.value.size.height,
            child: VideoPlayer(controller),
          ),
        ),
      ),
    );
  }
}

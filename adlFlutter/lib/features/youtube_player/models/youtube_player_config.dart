import 'package:flutter/material.dart';

enum YouTubePlayerMode {
  portrait,
  landscape,
  fullscreen,
}

enum YouTubePlayerQuality {
  auto,
  low,
  medium,
  high,
  hd720,
  hd1080,
  hd1440,
  hd2160,
}

class YouTubePlayerConfig {
  final bool autoPlay;
  final bool mute;
  final bool showControls;
  final bool showFullscreenButton;
  final bool enableCaption;
  final YouTubePlayerMode initialMode;
  final YouTubePlayerQuality initialQuality;
  final Color? progressBarColor;
  final bool enableDragSeek;
  final bool showVideoProgressIndicator;
  final Duration? startAt;

  const YouTubePlayerConfig({
    this.autoPlay = true,
    this.mute = false,
    this.showControls = true,
    this.showFullscreenButton = true,
    this.enableCaption = false,
    this.initialMode = YouTubePlayerMode.portrait,
    this.initialQuality = YouTubePlayerQuality.auto,
    this.progressBarColor,
    this.enableDragSeek = true,
    this.showVideoProgressIndicator = true,
    this.startAt,
  });

  YouTubePlayerConfig copyWith({
    bool? autoPlay,
    bool? mute,
    bool? showControls,
    bool? showFullscreenButton,
    bool? enableCaption,
    YouTubePlayerMode? initialMode,
    YouTubePlayerQuality? initialQuality,
    Color? progressBarColor,
    bool? enableDragSeek,
    bool? showVideoProgressIndicator,
    Duration? startAt,
  }) {
    return YouTubePlayerConfig(
      autoPlay: autoPlay ?? this.autoPlay,
      mute: mute ?? this.mute,
      showControls: showControls ?? this.showControls,
      showFullscreenButton: showFullscreenButton ?? this.showFullscreenButton,
      enableCaption: enableCaption ?? this.enableCaption,
      initialMode: initialMode ?? this.initialMode,
      initialQuality: initialQuality ?? this.initialQuality,
      progressBarColor: progressBarColor ?? this.progressBarColor,
      enableDragSeek: enableDragSeek ?? this.enableDragSeek,
      showVideoProgressIndicator: showVideoProgressIndicator ?? this.showVideoProgressIndicator,
      startAt: startAt ?? this.startAt,
    );
  }
}

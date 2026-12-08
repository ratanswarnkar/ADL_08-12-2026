import 'package:flutter/material.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:lottie/lottie.dart';

import 'game_emoji_models.dart';
import 'game_emoji_urls.dart';

/// Renders a game / voice-room emoji asset (Lottie, animated GIF, or raster URL).
class GameEmojiVisual extends StatelessWidget {
  const GameEmojiVisual({
    super.key,
    required this.url,
    this.size = 48,
    this.animate = true,
    this.fit = BoxFit.contain,
    this.mediaType,
  });

  final String url;
  final double size;
  final bool animate;
  final BoxFit fit;
  final GameEmojiMediaType? mediaType;

  @override
  Widget build(BuildContext context) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) {
      return SizedBox(width: size, height: size);
    }

    final type = mediaType ?? GameEmojiUrls.mediaTypeFor(trimmed);

    switch (type) {
      case GameEmojiMediaType.lottie:
        return SizedBox(
          width: size,
          height: size,
          child: Lottie.network(
            trimmed,
            animate: animate,
            fit: fit,
            repeat: animate,
            errorBuilder: (_, __, ___) => _fallbackIcon(),
          ),
        );
      case GameEmojiMediaType.gif:
      case GameEmojiMediaType.raster:
        return CachedImage(
          imageUrl: trimmed,
          width: size,
          height: size,
          fit: fit,
          errorWidget: _fallbackIcon(),
        );
    }
  }

  Widget _fallbackIcon() {
    return Icon(
      Icons.emoji_emotions_outlined,
      size: size * 0.6,
      color: Colors.white70,
    );
  }
}

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svga/flutter_svga.dart';

import 'shimmer_placeholder.dart';

/// Detects whether a network URL points to an SVGA animation.
bool isSvgaUrl(String url) {
  final u = url.trim().toLowerCase();
  if (u.isEmpty) return false;
  return u.endsWith('.svga') ||
      u.contains('.svga?') ||
      u.contains('.svga#') ||
      u.contains('/svga/') ||
      u.contains('format=svga');
}

/// Optimized cached network image widget.
/// Provides automatic caching, placeholder, and error handling.
/// When [imageUrl] is an SVGA resource, plays it with the same [width]/[height]/[fit].
class CachedImage extends StatelessWidget {
  final String imageUrl;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Widget? placeholder;
  final Widget? errorWidget;
  final BorderRadius? borderRadius;
  final Color? placeholderColor;
  final Color? errorColor;
  final Color? color;
  final BlendMode? colorBlendMode;

  const CachedImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.placeholder,
    this.errorWidget,
    this.borderRadius,
    this.placeholderColor,
    this.errorColor,
    this.color,
    this.colorBlendMode,
  });

  @override
  Widget build(BuildContext context) {
    final url = imageUrl.trim();
    if (url.isEmpty) {
      return _wrapBorder(_sized(errorWidget ?? _defaultErrorWidget()));
    }

    if (isSvgaUrl(url)) {
      return _wrapBorder(_buildSvga(url));
    }

    final pixelRatio = MediaQuery.maybeOf(context)?.devicePixelRatio ?? 1.0;
    final memWidth = width != null ? (width! * pixelRatio).round() : null;
    final memHeight = height != null ? (height! * pixelRatio).round() : null;

    Widget image = CachedNetworkImage(
      imageUrl: url,
      width: width,
      height: height,
      fit: fit,
      color: color,
      colorBlendMode: colorBlendMode,
      placeholder: (context, url) => placeholder ?? _defaultPlaceholder(),
      errorWidget: (context, url, error) {
        return errorWidget ?? _defaultErrorWidget();
      },
      memCacheWidth: memWidth,
      memCacheHeight: memHeight,
      maxWidthDiskCache: 1000,
      maxHeightDiskCache: 1000,
      fadeInDuration: const Duration(milliseconds: 200),
      fadeOutDuration: const Duration(milliseconds: 100),
    );

    return _wrapBorder(image);
  }

  Widget _buildSvga(String url) {
    return _sized(
      SVGAEasyPlayer(
        resUrl: url,
        fit: fit,
      ),
    );
  }

  Widget _sized(Widget child) {
    if (width == null && height == null) return child;
    return SizedBox(width: width, height: height, child: child);
  }

  Widget _wrapBorder(Widget child) {
    if (borderRadius == null) return child;
    return ClipRRect(borderRadius: borderRadius!, child: child);
  }

  Widget _defaultPlaceholder() {
    return ShimmerPlaceholder(
      width: width,
      height: height,
      borderRadius: borderRadius,
    );
  }

  Widget _defaultErrorWidget() {
    return ShimmerPlaceholder(
      width: width,
      height: height,
      borderRadius: borderRadius,
    );
  }
}

/// Cached circle avatar for profile pictures.
/// Handles empty URL - shows default icon instead of infinite loading.
/// SVGA URLs are supported via [CachedImage] with the same diameter.
class CachedCircleAvatar extends StatelessWidget {
  final String imageUrl;
  final double radius;
  final Widget? placeholder;
  final Widget? errorWidget;
  final Color? backgroundColor;

  /// Icon when URL is empty (e.g. notice chats) - default: person
  final IconData? emptyIcon;

  const CachedCircleAvatar({
    super.key,
    required this.imageUrl,
    required this.radius,
    this.placeholder,
    this.errorWidget,
    this.backgroundColor,
    this.emptyIcon,
  });

  @override
  Widget build(BuildContext context) {
    final url = imageUrl.trim();
    // Empty or invalid URL - show default icon, avoid infinite loading
    if (url.isEmpty || !url.startsWith('http')) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: backgroundColor ?? Colors.grey[300],
        child: Icon(
          emptyIcon ?? Icons.person,
          color: Colors.grey[600],
          size: radius * 1.2,
        ),
      );
    }

    return CircleAvatar(
      radius: radius,
      backgroundColor: backgroundColor ?? Colors.grey[300],
      child: ClipOval(
        child: CachedImage(
          imageUrl: url,
          width: radius * 2,
          height: radius * 2,
          fit: BoxFit.cover,
          placeholder: placeholder,
          errorWidget: errorWidget,
        ),
      ),
    );
  }
}

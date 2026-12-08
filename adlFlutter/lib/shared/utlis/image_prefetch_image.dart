import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:shimmer/shimmer.dart';

class ImagePrefetchManager {
  static final Set<String> _prefetched = <String>{};

  static ImageProvider? provider(String? url) {
    final value = (url ?? '').trim();
    if (value.isEmpty) return null;
    if (value.startsWith('http://') || value.startsWith('https://')) {
      return CachedNetworkImageProvider(value);
    }
    return null;
  }

  static void prefetch(
    BuildContext context, {
    required List<String?> urls,
    required bool mounted,
  }) {
    if (!mounted) return;

    final clean = urls
        .map((e) => (e ?? '').trim())
        .where(
          (e) =>
              e.isNotEmpty &&
              (e.startsWith('http://') || e.startsWith('https://')) &&
              !isSvgaUrl(e),
        )
        .toSet()
        .toList();

    if (clean.isEmpty) return;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      await Future.wait(
        clean.map((url) async {
          if (_prefetched.contains(url)) return;
          _prefetched.add(url);

          try {
            await precacheImage(
              CachedNetworkImageProvider(url),
              context,
            ).timeout(const Duration(seconds: 5));
          } catch (e) {
            debugPrint('⏱️ Precache timeout/failed for $url');
          }
        }),
        eagerError: false,
      );
    });
  }

  /// Shimmer loading placeholder
  static Widget shimmerPlaceholder({double width = 60, double height = 60}) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6),
        ),
      ),
    );
  }

  /// Error widget fallback
  static Widget errorPlaceholder({double width = 60, double height = 60}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(6),
      ),
      child: const Icon(Icons.image_not_supported, color: Colors.grey),
    );
  }

  /// Optimized cached image widget for grids/lists.
  /// Supports raster and SVGA URLs via [CachedImage] with the same size.
  static Widget cachedImage(
    String? imageUrl, {
    double width = 60,
    double height = 60,
    BoxFit fit = BoxFit.cover,
    BorderRadius? borderRadius,
  }) {
    final url = (imageUrl ?? '').trim();
    if (url.isEmpty) {
      return errorPlaceholder(width: width, height: height);
    }

    return CachedImage(
      imageUrl: url,
      width: width,
      height: height,
      fit: fit,
      borderRadius: borderRadius ?? BorderRadius.circular(6),
      placeholder: shimmerPlaceholder(width: width, height: height),
      errorWidget: errorPlaceholder(width: width, height: height),
    );
  }
}

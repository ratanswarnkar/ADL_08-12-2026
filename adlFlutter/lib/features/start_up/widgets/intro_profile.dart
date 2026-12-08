import 'package:flutter/material.dart';
import '../../../shared/widgets/cached_image.dart';

class IntroProfileCard extends StatelessWidget {
  const IntroProfileCard({super.key,
    required this.imageUrl,
    required this.height,
  });

  final String imageUrl;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: CachedImage(
              imageUrl: imageUrl,
              fit: BoxFit.cover,
              placeholderColor: Theme.of(context).colorScheme.surfaceVariant,
              errorColor: Theme.of(context).colorScheme.surfaceVariant,
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withValues(alpha:0.15),
                    Colors.transparent,
                  ],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
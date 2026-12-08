import 'dart:math' as math;

import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:flutter/material.dart';

class FloatingProfilesModel {
  final String name;
  final String avtar;
  FloatingProfilesModel({required this.name, required this.avtar});
}

class FloatingProfilesOverlay extends StatefulWidget {
  const FloatingProfilesOverlay({
    super.key,
    this.minDuration = const Duration(seconds: 6),
    this.maxDuration = const Duration(seconds: 12),
    required this.avatars,
  }) : assert(avatars.length <= 12);

  final Duration minDuration;
  final Duration maxDuration;
  final List<FloatingProfilesModel> avatars;

  @override
  State<FloatingProfilesOverlay> createState() =>
      _FloatingProfilesOverlayState();
}

class _FloatingProfilesOverlayState extends State<FloatingProfilesOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  List<_FloatingProfile> _profiles = const [];

  @override
  void initState() {
    super.initState();
    _initializeProfiles(widget.avatars);

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 60),
    )..repeat();
  }

  @override
  void didUpdateWidget(covariant FloatingProfilesOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_listEquals(oldWidget.avatars, widget.avatars)) {
      setState(() {
        _initializeProfiles(widget.avatars);
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, constraints) {
          return AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final elapsed = _controller.lastElapsedDuration ?? Duration.zero;
              final width = constraints.maxWidth;
              final height = constraints.maxHeight;

              return Stack(
                children: _profiles.map((profile) {
                  final progress =
                      ((elapsed.inMilliseconds /
                              profile.duration.inMilliseconds) +
                          profile.phase) %
                      1.0;
                  final verticalPosition = height - (height + 120) * progress;
                  final baseHorizontal = profile.horizontalFactor * width;
                  final driftOffset =
                      math.sin((progress + profile.phase) * math.pi * 2) *
                      profile.drift;
                  final left = (baseHorizontal + driftOffset).clamp(
                    0.0,
                    width - profile.size,
                  );
                  final opacity = _fadeOpacity(progress);

                  if (verticalPosition < -profile.size || opacity <= 0) {
                    return const SizedBox.shrink();
                  }

                  return Positioned(
                    left: left,
                    top: verticalPosition,
                    child: Opacity(
                      opacity: opacity,
                      child: Transform.scale(
                        scale: profile.scale,
                        child: _FloatingAvatar(
                          imageUrl: profile.avatarUrl,
                          name: profile.name,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          );
        },
      ),
    );
  }

  double _fadeOpacity(double progress) {
    const fadeSpan = 0.15;
    if (progress < fadeSpan) {
      return progress / fadeSpan;
    }
    if (progress > 1 - fadeSpan) {
      return (1 - progress) / fadeSpan;
    }
    return 1.0;
  }

  void _initializeProfiles(List<FloatingProfilesModel>? avatars) {
    final random = math.Random();
    final sources = avatars ?? const [];
    final count = sources.length;
    _profiles = List.generate(count, (index) {
      final avatar = sources[index];
      final baseFraction = (index + 0.5) / count;
      final jitter = (random.nextDouble() - 0.5) * (0.7 / count);
      final horizontalFactor = (baseFraction + jitter).clamp(0.08, 0.92);
      final scale = 1.05 + random.nextDouble() * 0.45;
      final duration =
          widget.minDuration +
          Duration(
            milliseconds: random.nextInt(
              widget.maxDuration.inMilliseconds -
                  widget.minDuration.inMilliseconds +
                  1,
            ),
          );
      final phase = random.nextDouble();
      final driftAmplitude = AppSpacing.sm * (0.8 + random.nextDouble() * 0.8);
      return _FloatingProfile(
        avatarUrl: avatar.avtar,
        name: avatar.name,
        horizontalFactor: horizontalFactor,
        scale: scale,
        duration: duration,
        phase: phase,
        drift: driftAmplitude,
      );
    });
  }

  bool _listEquals(
    List<FloatingProfilesModel> a,
    List<FloatingProfilesModel> b,
  ) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

class _FloatingProfile {
  _FloatingProfile({
    required this.avatarUrl,
    required this.name,
    required this.horizontalFactor,
    required this.scale,
    required this.duration,
    required this.phase,
    required this.drift,
  });

  final String avatarUrl;
  final String name;
  final double horizontalFactor;
  final double scale;
  final Duration duration;
  final double phase;
  final double drift;

  double get size => 54 * scale;
}

class _FloatingAvatar extends StatelessWidget {
  const _FloatingAvatar({required this.imageUrl, required this.name});

  final String imageUrl;
  final String name;

  @override
  Widget build(BuildContext context) {
    final avtarSize = ScreenSize.width / 9;
    return Column(
      children: [
        Container(
          width: avtarSize,
          height: avtarSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.5),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: CachedCircleAvatar(imageUrl: imageUrl, radius: avtarSize / 2),
        ),
        SizedBox(
          width: avtarSize,
          child: AppText(
            name,
            style: TextStyles.caption2(
              context,
            ).copyWith(fontSize: AspectSize.scale(context, 7)),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            color: Colors.white,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

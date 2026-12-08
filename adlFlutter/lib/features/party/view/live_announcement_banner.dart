import 'package:flutter/material.dart';

import '../../../shared/widgets/app_text.dart' show AppText;

class LiveAnnouncementBanner extends StatefulWidget {
  final String text;
  const LiveAnnouncementBanner({super.key, required this.text});

  @override
  State<LiveAnnouncementBanner> createState() => _LiveAnnouncementBannerState();
}

class _LiveAnnouncementBannerState extends State<LiveAnnouncementBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<Offset> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();

    _anim = Tween<Offset>(
      begin: const Offset(1.0, 0),
      end: const Offset(-1.5, 0),
    ).animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.blue.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(20),
      ),
      child: ClipRect(
        child: SlideTransition(
          position: _anim,
          child: AppText(
            "Welcome to ADL Voice chat",
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w500,
            maxLines: 1,
          ),
        ),
      ),
    );
  }
}

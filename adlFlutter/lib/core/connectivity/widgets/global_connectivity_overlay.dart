import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/widgets/app_text.dart';
import '../connectivity_provider.dart';
import '../connectivity_service.dart';
import 'conversation_update_banner.dart';

/// Global connectivity overlay that shows at the top of the screen
/// when internet is disconnected. Appears on all screens automatically.
class GlobalConnectivityOverlay extends ConsumerStatefulWidget {
  final Widget child;

  const GlobalConnectivityOverlay({super.key, required this.child});

  @override
  ConsumerState<GlobalConnectivityOverlay> createState() =>
      _GlobalConnectivityOverlayState();
}

class _GlobalConnectivityOverlayState
    extends ConsumerState<GlobalConnectivityOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0.0, -1.0), end: Offset.zero).animate(
          CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
        );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final connectivityStatus = ref.watch(connectivityStatusSyncProvider);
    final isDisconnected = connectivityStatus.isDisconnected;

    // Listen to connectivity changes and animate
    ref.listen<ConnectivityStatus>(connectivityStatusSyncProvider, (
        previous,
        next,
        ) {
      if (next.isDisconnected) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });

    // Initial state
    if (isDisconnected && !_animationController.isAnimating) {
      _animationController.value = 1.0;
    } else if (!isDisconnected && !_animationController.isAnimating) {
      _animationController.value = 0.0;
    }

    return Stack(
      alignment: Alignment.topLeft,
      children: [
        widget.child,
        // Connectivity banner (top priority)
        if (isDisconnected || _animationController.value > 0)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SlideTransition(
              position: _slideAnimation,
              child: _ConnectivityBanner(status: connectivityStatus),
            ),
          ),
        // Conversation update banner (below connectivity banner if both are visible)
        const ConversationUpdateBanner(),
      ],
    );
  }
}

class _ConnectivityBanner extends StatelessWidget {
  final ConnectivityStatus status;

  const _ConnectivityBanner({required this.status});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Material(
        elevation: 4,
        color: Colors.red.shade600,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.red.shade600,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              const Icon(Icons.wifi_off_rounded, color: Colors.white, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const AppText(
                      'No Internet Connection',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    AppText(
                      'Please check your network settings',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha:0.9),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.error_outline_rounded,
                color: Colors.white.withValues(alpha:0.8),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

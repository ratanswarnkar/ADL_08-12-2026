import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/services/socket_service.dart';
import '../../../core/routes/route_config.dart';
import '../../../core/routes/route_name.dart';
import '../../voice_party/providers/audio_sharing_provider.dart';
import '../../voice_party/providers/room_minimize_provider.dart';
import '../../voice_party/providers/room_socket_provider.dart';
import '../../voice_party/providers/voice_party_call_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/session_cache.dart';

/// Listens for the server `auth:force_logout` socket event app-wide and signs
/// the user out, then shows the server-provided reason.
class ForceLogoutListener extends ConsumerStatefulWidget {
  const ForceLogoutListener({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ForceLogoutListener> createState() =>
      _ForceLogoutListenerState();
}

class _ForceLogoutListenerState extends ConsumerState<ForceLogoutListener> {
  StreamSubscription<String>? _subscription;
  bool _isLoggingOut = false;

  @override
  void initState() {
    super.initState();
    _subscription = ref
        .read(socketServiceProvider)
        .forceLogoutStream
        .listen(_onForceLogout);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  Future<void> _onForceLogout(String reason) async {
    if (_isLoggingOut || !mounted) return;
    _isLoggingOut = true;
    try {
      await _leaveActiveRoom();

      final controller = ref.read(authControllerProvider.notifier);
      final rootContext = RoutePath.rootNavigatorKey.currentContext;
      if (rootContext != null && rootContext.mounted) {
        controller.setContext(rootContext);
      }
      await controller.signOut();
      if (!mounted) return;
      invalidateUserSessionCaches(ref);

      ref.read(appRouterProvider).go(RoutePath.intro);
      WidgetsBinding.instance.addPostFrameCallback((_) => _showReason(reason));
    } catch (e) {
      debugPrint('[ForceLogoutListener] Force logout failed: $e');
    } finally {
      _isLoggingOut = false;
    }
  }

  /// Best-effort teardown so the room socket / LiveKit / audio don't keep
  /// running for a signed-out user.
  Future<void> _leaveActiveRoom() async {
    try {
      final roomMinimize = ref.read(roomMinimizeProvider.notifier);
      if (!ref.read(roomSocketProvider).isJoined) {
        roomMinimize.exitRoom();
        return;
      }
      final roomSocketNotifier = ref.read(roomSocketProvider.notifier);
      final voiceCallNotifier = ref.read(voicePartyCallProvider.notifier);
      ref.read(audioSharingProvider.notifier).stopAndDisposeAudio();
      roomMinimize.exitRoom();
      await Future.wait([
        roomSocketNotifier.leaveRoom(),
        voiceCallNotifier.leaveRoom(),
      ]).timeout(const Duration(seconds: 3));
    } catch (e) {
      debugPrint('[ForceLogoutListener] Room cleanup failed: $e');
    }
  }

  void _showReason(String reason) {
    final context = RoutePath.rootNavigatorKey.currentContext;
    if (context == null || !context.mounted) return;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Logged out'),
        content: Text(reason),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

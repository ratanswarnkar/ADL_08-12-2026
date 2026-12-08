import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../generated/assets.dart';
import '../../../shared/widgets/app_text.dart';
import '../providers/live_pk_provider.dart';

/// Accept / refuse overlay shown when this user receives a PK invite.
/// Shared by LiveKit and Zego live screens.
class LivePkInviteOverlay extends ConsumerWidget {
  const LivePkInviteOverlay({
    super.key,
    required this.pkState,
    required this.liveUsers,
  });

  final LivePkState pkState;
  final List<Map<String, dynamic>> liveUsers;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userA = _pkUserDisplay(pkState.userA, liveUsers);
    final userB = _pkUserDisplay(pkState.userB, liveUsers);

    return Material(
      type: MaterialType.transparency,
      child: Container(
        color: Colors.black.withValues(alpha: 0.45),
        alignment: Alignment.center,
        child: Container(
          width: MediaQuery.sizeOf(context).width - 26,
          margin: const EdgeInsets.symmetric(horizontal: 8),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage(Assets.assets.images.voiceParty.pkImage.path),
              fit: BoxFit.cover,
            ),
            borderRadius: const BorderRadius.all(Radius.circular(18)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: _InviteUserTile(user: userA)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Image.asset(
                      Assets.assets.images.voiceParty.vsPk.path,
                      scale: 2.4,
                    ),
                  ),
                  Expanded(child: _InviteUserTile(user: userB)),
                ],
              ),
              const SizedBox(height: 10),
              if (pkState.displaySecondsLeft != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppText(
                        pkState.pkCountdownCaption,
                        color: Colors.white70,
                        fontSize: 10,
                      ),
                      const SizedBox(height: 2),
                      AppText(
                        _formatCountdown(pkState.displaySecondsLeft!),
                        color: const Color(0xfff5db95),
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 10),
              AppText(
                pkState.canCurrentUserAccept
                    ? (pkState.userA != null
                          ? '${userA.name} invited you to PK battle'
                          : (pkState.message ?? 'You received a PK invitation'))
                    : pkState.isCurrentUserA
                    ? 'Waiting for ${userB.name} to accept PK...'
                    : 'Waiting for PK to start...',
                textAlign: TextAlign.center,
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              const SizedBox(height: 12),
              if (pkState.canCurrentUserAccept)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () async {
                        final ok =
                            await ref.read(livePkProvider.notifier).rejectPk();
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              ok ? 'PK refused' : 'PK refuse failed',
                            ),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white38,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: const AppText(
                          'Refuse',
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () async {
                        final ok =
                            await ref.read(livePkProvider.notifier).acceptPk();
                        final snap = ref.read(livePkProvider);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              ok
                                  ? 'PK accepted'
                                  : (snap.message ?? 'PK accept failed'),
                            ),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.shade500,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: const AppText(
                          'Accept PK',
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InviteUserTile extends StatelessWidget {
  const _InviteUserTile({required this.user});

  final _PkUserDisplay user;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: Colors.white24,
          backgroundImage: (user.avatarUrl != null && user.avatarUrl!.isNotEmpty)
              ? NetworkImage(user.avatarUrl!)
              : null,
          child: (user.avatarUrl == null || user.avatarUrl!.isEmpty)
              ? const Icon(Icons.person, color: Colors.white, size: 16)
              : null,
        ),
        const SizedBox(height: 4),
        AppText(
          user.name,
          color: Colors.white,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          fontSize: 11,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _PkUserDisplay {
  const _PkUserDisplay({required this.name, required this.avatarUrl});

  final String name;
  final String? avatarUrl;
}

_PkUserDisplay _pkUserDisplay(
  String? userId,
  List<Map<String, dynamic>> liveUsers,
) {
  if (userId == null || userId.isEmpty) {
    return const _PkUserDisplay(name: 'User', avatarUrl: null);
  }

  for (final user in liveUsers) {
    if (!livePkUserIdsMatch(user['userId']?.toString(), userId)) {
      continue;
    }
    final name =
        user['userName']?.toString() ??
        user['name']?.toString() ??
        'User $userId';
    final avatar = user['userImage']?.toString();
    return _PkUserDisplay(name: name, avatarUrl: avatar);
  }

  return _PkUserDisplay(name: 'User $userId', avatarUrl: null);
}

String _formatCountdown(int secondsLeft) {
  final sec = secondsLeft.clamp(0, 864000);
  final m = sec ~/ 60;
  final s = sec % 60;
  return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
}

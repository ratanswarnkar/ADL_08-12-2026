import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:grandMastii/shared/live_kit/config/livekit_config.dart';
import 'package:grandMastii/shared/live_kit/services/livekit/livekit_token_generator.dart';
import 'package:grandMastii/features/home/view/audio_chat_screen.dart';
import 'package:grandMastii/features/home/view/video_chat_screen.dart';

class FriendListScreen extends StatefulWidget {
  final List<Friend>? friends; // optional - pass your list or null
  final bool
  isVideo; // true -> show video call button, false -> show audio call button
  final String serverUrl;
  final String currentUserId;

  const FriendListScreen({
    super.key,
    this.friends,
    required this.isVideo,
    required this.serverUrl,
    required this.currentUserId,
  });

  @override
  State<FriendListScreen> createState() => _FriendListScreenState();
}

class _FriendListScreenState extends State<FriendListScreen> {
  late final List<Friend> _friends;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    // If friends were passed, use them. Otherwise replace with your provider/fetch logic.
    _friends = widget.friends ?? <Friend>[];
  }

  Future<void> _startCall(Friend friend) async {
    setState(() => _loading = true);

    final roomName = _makeRoomName(widget.currentUserId, friend.id);
    final participantName =
        '${widget.currentUserId}_${DateTime.now().millisecondsSinceEpoch}';

    String token;
    try {
      token = LiveKitTokenGenerator.generateToken(
        roomName: roomName,
        participantName: participantName,
        validForHours: 24,
        apiKey: LiveKitConfig.apiKey,
        apiSecret: LiveKitConfig.apiSecret,
      );
    } catch (e) {
      setState(() => _loading = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Token error: $e')));
      }
      return;
    }

    setState(() => _loading = false);

    if (!mounted) return;

    if (widget.isVideo) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => VideoCallScreen(
            serverUrl: widget.serverUrl,
            token: token,
            roomName: roomName,
            participantName: participantName,
          ),
        ),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => VoiceChatScreen(
            roomName: roomName,
            participantName: participantName,
            serverUrl: widget.serverUrl,
            token: token,
          ),
        ),
      );
    }
  }

  String _makeRoomName(String a, String b) {
    final ids = [a, b]..sort();
    return 'one_to_one_${ids[0]}_${ids[1]}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isVideo
              ? 'Select friend for Video'
              : 'Select friend for Audio',
        ),
      ),
      body: Stack(
        children: [
          ListView.separated(
            itemCount: _friends.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final f = _friends[i];
              return ListTile(
                // leading: CircleAvatar(
                //   backgroundImage: f.avatarUrl != null
                //       ? NetworkImage(f.avatarUrl!)
                //       : null,
                //   child: f.avatarUrl == null
                //       ? Text(f.name.isNotEmpty ? f.name[0] : '?')
                //       : null,
                // ),
                title: Text(f.name),
                trailing: ElevatedButton.icon(
                  icon: Icon(widget.isVideo ? Icons.videocam : Icons.call),
                  label: Text(widget.isVideo ? 'Video' : 'Audio'),
                  onPressed: () => _startCall(f),
                ),
              );
            },
          ),
          if (_loading) const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}

// dart

class Friend {
  final String id;
  final String name;
  Friend({required this.id, required this.name});
}

class FriendListSimple extends StatelessWidget {
  final List<Friend> friends;
  final String currentUserId;

  const FriendListSimple({
    super.key,
    required this.friends,
    required this.currentUserId,
  });

  Future<void> _onFriendTap(BuildContext context, Friend friend) async {
    final serverUrl = LiveKitConfig.serverUrl;
    // generate tokens for both participants (dev only)
    late final Map<String, String> result;
    try {
      result = await OneToOneCallHelper.generateTokensForPair(
        userAId: currentUserId,
        userBId: friend.id,
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Token error: $e')));
      return;
    }

    // Navigate local user into video screen using tokenA (participantA)
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VideoCallScreen(
          serverUrl: serverUrl,
          token: result['tokenA']!,
          roomName: result['room']!,
          participantName: result['participantA']!,
        ),
      ),
    );

    // Show a dialog with the other user's token & participant name for quick local testing
    // Copy tokenB to clipboard so developer can paste into second emulator/device.
    if (context.mounted) {
      await showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Dev: Share this with the other device'),
          content: SelectableText(
            'Room: ${result['room']}\n'
            'Participant: ${result['participantB']}\n\n'
            'Token: ${result['tokenB']}',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: result['tokenB']!));
                Navigator.of(ctx).pop();
              },
              child: const Text('Copy token'),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Friends')),
      body: ListView.separated(
        itemCount: friends.length,
        separatorBuilder: (_, __) => const Divider(),
        itemBuilder: (context, i) {
          final f = friends[i];
          return ListTile(
            title: Text(f.name),
            trailing: ElevatedButton(
              child: const Text('Video'),
              onPressed: () => _onFriendTap(context, f),
            ),
          );
        },
      ),
    );
  }
}

class OneToOneCallHelper {
  // deterministic room name (order independent)
  static String makeRoomName(String a, String b) {
    final ids = [a, b]..sort();
    return 'one_to_one_${ids[0]}_${ids[1]}';
  }

  // generate a token for a single participant (wraps your token generator)
  static Future<String> generateToken({
    required String roomName,
    required String participantName,
    int validForHours = 24,
  }) async {
    try {
      return LiveKitTokenGenerator.generateToken(
        roomName: roomName,
        participantName: participantName,
        validForHours: validForHours,
        apiKey: LiveKitConfig.apiKey,
        apiSecret: LiveKitConfig.apiSecret,
      );
    } catch (e) {
      rethrow;
    }
  }

  // For local/dev testing: generate tokens for both users and return participant names + tokens.
  static Future<Map<String, String>> generateTokensForPair({
    required String userAId,
    required String userBId,
  }) async {
    final room = makeRoomName(userAId, userBId);
    final participantA =
        '${userAId}_${DateTime.now().millisecondsSinceEpoch}_A';
    final participantB =
        '${userBId}_${DateTime.now().millisecondsSinceEpoch}_B';

    final tokenA = await generateToken(
      roomName: room,
      participantName: participantA,
    );
    final tokenB = await generateToken(
      roomName: room,
      participantName: participantB,
    );

    return {
      'room': room,
      'participantA': participantA,
      'tokenA': tokenA,
      'participantB': participantB,
      'tokenB': tokenB,
    };
  }
}

class Connect103104Screen extends StatefulWidget {
  const Connect103104Screen({super.key});

  @override
  State<Connect103104Screen> createState() => _Connect103104ScreenState();
}

class _Connect103104ScreenState extends State<Connect103104Screen> {
  bool _loading = false;
  Future<void> _startCall() async {
    const userA = '103';
    const userB = '104';

    setState(() => _loading = true);

    try {
      final result = await OneToOneCallHelper.generateTokensForPair(
        userAId: userA,
        userBId: userB,
      );

      final serverUrl = LiveKitConfig.serverUrl;
      final room = result['room']!;
      final tokenA = result['tokenA']!;
      final tokenB = result['tokenB']!;

      setState(() => _loading = false);

      // 👉 Device 1 join (caller)
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => VideoCallScreen(
            serverUrl: serverUrl,
            token: tokenA,
            roomName: room,
            participantName: userA,
          ),
        ),
      );

      // 👉 TokenB show (for 2nd device)
      await Future.delayed(const Duration(seconds: 1));

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Join from 2nd device"),
          content: SelectableText("Room: $room\n\nToken:\n$tokenB"),
        ),
      );
    } catch (e) {
      setState(() => _loading = false);
      print("Error: $e");
    }
  }
  // Future<void> _startCall() async {
  //   const userA = '103';
  //   const userB = '104';
  //
  //   setState(() => _loading = true);
  //
  //   Map<String, String> result;
  //   try {
  //     result = await OneToOneCallHelper.generateTokensForPair(
  //       userAId: userA,
  //       userBId: userB,
  //     );
  //   } catch (e) {
  //     if (!mounted) return;
  //     setState(() => _loading = false);
  //     ScaffoldMessenger.of(
  //       context,
  //     ).showSnackBar(SnackBar(content: Text('Token generation failed: $e')));
  //     return;
  //   }
  //
  //   if (!mounted) return;
  //   setState(() => _loading = false);
  //
  //   final serverUrl = LiveKitConfig.serverUrl;
  //   final room = result['room']!;
  //   final participantA = result['participantA']!;
  //   final tokenA = result['tokenA']!;
  //   final participantB = result['participantB']!;
  //   final tokenB = result['tokenB']!;
  //
  //   // Navigate local device into the room as user 103 (participantA)
  //   await Navigator.push(
  //     context,
  //     MaterialPageRoute(
  //       builder: (_) => VideoCallScreen(
  //         serverUrl: serverUrl,
  //         token: tokenA,
  //         roomName: room,
  //         participantName: participantA,
  //       ),
  //     ),
  //   );
  //
  //   // After navigating, show other user's credentials (use root navigator so dialog is visible)
  //   if (!mounted) return;
  //   await showDialog(
  //     context: context,
  //     useRootNavigator: true,
  //     builder: (ctx) => AlertDialog(
  //       title: const Text('Other device join info'),
  //       content: SelectableText(
  //         'Room: $room\n'
  //         'Participant: $participantB\n\n'
  //         'Token:\n$tokenB',
  //       ),
  //       actions: [
  //         TextButton(
  //           onPressed: () {
  //             Clipboard.setData(ClipboardData(text: tokenB));
  //             Navigator.of(ctx).pop();
  //           },
  //           child: const Text('Copy token'),
  //         ),
  //         TextButton(
  //           onPressed: () => Navigator.of(ctx).pop(),
  //           child: const Text('Close'),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Connect 103 ↔ 104')),
      body: Stack(
        children: [
          Center(
            child: ElevatedButton(
              onPressed: _startCall,
              child: const Text('Start call: 103 -> 104'),
            ),
          ),
          if (_loading)
            const ModalBarrier(dismissible: false, color: Colors.black38),
          if (_loading) const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}

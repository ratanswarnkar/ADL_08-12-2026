// ignore_for_file: deprecated_member_use

import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../../../core/api/services/token_service.dart';
import '../../../../../../core/routes/route_name.dart';
import '../../../../../auth/data_source/auth_local_data_source.dart';
import '../../../repo/model/buy_coins_list_model.dart';
import '../../../res/const_text.dart';
import '../../../shared_common_widget/common/app_common_bottom_sheet.dart';
import '../../../ui/provider/profile_provider.dart';
import '../../provider/online_game_provider.dart';
import '../../provider/online_lobby_provider.dart';
import 'online_common_widget.dart';
import 'online_lobby_screen.dart';

class OnlineFriendsSheet extends StatefulWidget {
  const OnlineFriendsSheet({super.key});

  @override
  State<OnlineFriendsSheet> createState() => _OnlineFriendsSheetState();
}

class _OnlineFriendsSheetState extends State<OnlineFriendsSheet>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;

  final _codeCtrl = TextEditingController();
  int _selectedAmount = 0;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
    _tab.addListener(() => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _codeCtrl.addListener(_onCodeChanged);
      if (!mounted) return;
      context.read<ProfileProvider>().fetchBetValues();
    });
  }

  void _onCodeChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _tab.dispose();
    _codeCtrl.dispose();
    _codeCtrl.removeListener(_onCodeChanged);
    super.dispose();
  }

  bool get _canProceed {
    if (_tab.index == 0) return true; // create room always enabled
    return _codeCtrl.text.trim().length == 6; // join room: 6 digit chahiye
  }

  /// Same id Postman uses: DB user first, else JWT `user_id` / `userId` / `id` (main app token).
  Future<String?> _resolveMainProfileUserId() async {
    final local = await AuthLocalDataSource().getCurrentUser();
    if (local != null && local.id > 0) {
      return local.id.toString();
    }
    final fromJwt = await _userIdFromAccessToken();
    if (fromJwt != null && fromJwt > 0) {
      return fromJwt.toString();
    }
    return null;
  }

  Future<void> _proceed(BuildContext context) async {
    final game = context.read<OnlineGameProvider>();
    final lobby = context.read<OnlineLobbyProvider>();
    final userId = await _resolveMainProfileUserId();
    if (userId == null || userId.isEmpty) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Could not read your user id. Open the app while logged in, then try again.',
          ),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    void onSuccess() {
      if (!mounted) return;
      Navigator.pop(context); // sheet band
      Navigator.push(
        context,
        CupertinoPageRoute(
          builder: (_) => ChangeNotifierProvider.value(
            value: game,
            child: OnlineLobbyScreen(
              isCreator: _tab.index == 0,
              entryAmount: _selectedAmount,
            ),
          ),
        ),
      );
    }

    if (_tab.index == 0) {
      await lobby.proceed(
        type: 'create',
        gameProvider: game,
        userId: userId,
        amount: _selectedAmount == 0 ? "0" : _selectedAmount.toString(),
        onSuccess: onSuccess,
      );
    } else {
      final code = _codeCtrl.text.trim();
      if (code.length != 6) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Enter valid 6-digit room code'),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
      await lobby.proceed(
        type: 'join',
        gameProvider: game,
        userId: userId,
        roomCode: code,
        onSuccess: onSuccess,
      );
    }

    if (!context.mounted) return;
    final err = lobby.errorMsg;
    if (err != null && err.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(err),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    if (lobby.sessionExpired) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Session expired. Please login again.'),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
      context.go(RoutePath.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lobby = context.watch<OnlineLobbyProvider>();
    final profile = context.watch<ProfileProvider>();
    final entryPackages = mergeLudoEntryPackages(profile.betValueModel);
    return AppCommonBottomSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ConstText(
            text: 'PLAY WITH FRIENDS',
            color: Color(0xFFFFD700),
            fontSize: 20,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
          ),
          const SizedBox(height: 12),

          // ── Tab chips ──
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              OnlineSheetTabBtn(
                label: '➕  Create Room',
                isSelected: _tab.index == 0,
                onTap: () => _tab.animateTo(0),
              ),
              const SizedBox(width: 10),
              OnlineSheetTabBtn(
                label: '🔑  Join Room',
                isSelected: _tab.index == 1,
                onTap: () => _tab.animateTo(1),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // ── Content ──
          Expanded(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: _tab.index == 0
                    ? _CreateRoomContent(
                        key: const ValueKey('create'),
                        selectedAmount: _selectedAmount,
                        onAmountSelect: (v) =>
                            setState(() => _selectedAmount = v),
                        entryPackages: entryPackages,
                      )
                    : _JoinRoomContent(
                        key: const ValueKey('join'),
                        codeCtrl: _codeCtrl,
                        onChanged: () {},
                      ),
              ),
            ),
          ),
          // ── Action Button ──
          OnlineSheetActionBtn(
            label: _tab.index == 0 ? '🏠  CREATE ROOM' : '🚪  JOIN ROOM',
            enabled: _canProceed,
            onTap: () => _proceed(context),
            isLoading: lobby.isLoading,
          ),
          // SizedBox(height: kb > 0 ? 8 : MediaQuery.of(context).padding.bottom ),
        ],
      ),
    );
  }
}

// ── CREATE ROOM content ──────────────────────────────────────
class _CreateRoomContent extends StatelessWidget {
  final int selectedAmount;
  final ValueChanged<int> onAmountSelect;
  final List<BetValueModel> entryPackages;

  const _CreateRoomContent({
    super.key,
    required this.selectedAmount,
    required this.onAmountSelect,
    required this.entryPackages,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const OnlineSheetSectionLabel(label: 'ROOM PACKAGE'),
        const SizedBox(height: 6),
        Text(
          'Choose Free or a paid entry amount',
          style: TextStyle(
            color: Colors.white.withOpacity(0.45),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 10),

        OnlineSheetAmountChips(
          selected: selectedAmount,
          onSelect: onAmountSelect,
          amounts: entryPackages,
        ),

        const SizedBox(height: 16),
        const OnlineSheetInfoCard(
          icon: '🏠',
          title: 'Create a private room',
          subtitle: 'Pick package above, then share the room code with friends',
        ),
      ],
    );
  }
}

// ── JOIN ROOM content ─────────────────────────────────────────
class _JoinRoomContent extends StatelessWidget {
  final TextEditingController codeCtrl;
  final VoidCallback onChanged;

  const _JoinRoomContent({
    super.key,
    required this.codeCtrl,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const OnlineSheetSectionLabel(label: 'ROOM CODE'),
        const SizedBox(height: 8),
        OnlineSheetRoomCodeField(
          controller: codeCtrl,
          // onChanged: (_) => onChanged(),
        ),
        const SizedBox(height: 16),
        const OnlineSheetInfoCard(
          icon: '🔑',
          title: "Join a friend's room",
          subtitle: 'Enter the 6-digit room code shared by your friend',
        ),
        // const SizedBox(height: 8),
      ],
    );
  }
}

Future<int?> _userIdFromAccessToken() async {
  final token = await TokenService().getAccessToken();
  if (token == null || token.isEmpty) return null;
  final parts = token.split('.');
  if (parts.length < 2) return null;
  try {
    var payload = parts[1];
    final mod = payload.length % 4;
    if (mod > 0) payload += '=' * (4 - mod);
    final map = jsonDecode(utf8.decode(base64Url.decode(payload)));
    if (map is! Map<String, dynamic>) return null;
    final v =
        map['user_id'] ??
        map['userId'] ??
        map['id'] ??
        map['sub'] ??
        map['uid'];
    if (v is int) return v;
    if (v is String) return int.tryParse(v.trim());
  } catch (_) {
    return null;
  }
  return null;
}

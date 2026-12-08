// ignore_for_file: deprecated_member_use

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:grandMastii/features/auth/data_source/auth_local_data_source.dart';
import '../../../helper/ludo_wallet_guard.dart';
import '../../../repo/model/buy_coins_list_model.dart';
import '../../../res/const_text.dart';
import '../../../shared_common_widget/common/app_common_bottom_sheet.dart';
import '../../../ui/provider/profile_provider.dart' show ProfileProvider;
import '../../provider/online_game_provider.dart';
import 'ludo_package_chip.dart';
import 'online_common_widget.dart';
import 'online_matching_screen.dart';

// ════════════════════════════════════════════════════════════════
// OnlinePlaySheet — "Play Online" random matchmaking sheet
//
// NOTE: Name field removed — random name generate hoga
// TODO: Baad mein profile API se naam aayega
// ════════════════════════════════════════════════════════════════

class OnlinePlaySheet extends StatefulWidget {
  const OnlinePlaySheet({super.key});

  @override
  State<OnlinePlaySheet> createState() => _OnlinePlaySheetState();
}

class _OnlinePlaySheetState extends State<OnlinePlaySheet> {
  late final String _playerName; // random — profile API aane tak

  int _selectedAmount = 0;
  int _selectedPlayerCount = 4;

  @override
  void initState() {
    super.initState();
    // _playerName = generateRandomName();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ProfileProvider>().fetchBetValues();
    });
  }

  Future<void> _startSearch(BuildContext context) async {
    if (_selectedAmount > 0) {
      final local = await AuthLocalDataSource().getCurrentUser();
      final uid = local?.id;
      if (uid == null) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please log in to play with a paid package.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
      final block = await LudoWalletGuard.blockReasonIfCannotAfford(
        userId: uid,
        betAmount: _selectedAmount,
      );
      if (block != null) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(block),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
    }

    if (!context.mounted) return;
    final game = context.read<OnlineGameProvider>();

    Navigator.pop(context);
    Navigator.push(
      context,
      CupertinoPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: game,
          child: OnlineMatchmakingScreen(
            entryAmount: _selectedAmount,
            playerName: _playerName,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final kb = MediaQuery.of(context).viewInsets.bottom;
    final profile = context.watch<ProfileProvider>();
    final entryPackages = mergeLudoEntryPackages(profile.betValueModel);

    return AppCommonBottomSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Title ──
          const ConstText(
            text: 'PLAY ONLINE',
            color: Color(0xFFFFD700),
            fontSize: 20,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
          ),
          const SizedBox(height: 20),

          // ── Content ──
          Expanded(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Entry amount
                  const OnlineSheetSectionLabel(label: 'ROOM PACKAGE'),
                  const SizedBox(height: 10),
                  OnlineSheetAmountChips(
                    selected: _selectedAmount,
                    onSelect: (v) => setState(() => _selectedAmount = v),
                    amounts: entryPackages,
                  ),
                  const SizedBox(height: 20),

                  // Player count
                  const OnlineSheetSectionLabel(label: 'PLAYERS'),
                  const SizedBox(height: 10),
                  Row(
                    children: [2, 3, 4].map((count) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: OnlineSheetTabBtn(
                          label: '${count}P',
                          isSelected: _selectedPlayerCount == count,
                          onTap: () =>
                              setState(() => _selectedPlayerCount = count),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  // Stats row
                  _buildStatsRow(),
                  const SizedBox(height: 16),

                  // Info card
                  const OnlineSheetInfoCard(
                    icon: '🌐',
                    title: 'Random matchmaking',
                    subtitle:
                        'Get matched with real players from around the world',
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ── Action Button ──
          OnlineSheetActionBtn(
            label: '🎮  PLAY NOW',
            enabled: true,
            onTap: () => _startSearch(context),
          ),

          SizedBox(
            height: kb > 0 ? 8 : MediaQuery.of(context).padding.bottom + 12,
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        _StatChip(icon: '🎮', label: 'Classic', value: 'Mode'),
        const SizedBox(width: 10),
        _StatChip(
          icon: '👥',
          label: '${_selectedPlayerCount}P',
          value: 'Players',
        ),
        const SizedBox(width: 10),
        _StatChip(
          icon: '🪙',
          labelWidget: LudoPackageChipLabel(
            amount: _selectedAmount,
            textColor: const Color(0xFFFFD700),
            fontSize: 13,
          ),
          value: 'Entry',
        ),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  final String icon;
  final String? label;
  final Widget? labelWidget;
  final String value;

  const _StatChip({
    required this.icon,
    this.label,
    this.labelWidget,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Column(
          children: [
            ConstText(text: icon, fontSize: 18),
            const SizedBox(height: 4),
            labelWidget ??
                ConstText(
                  text: label ?? '',
                  color: const Color(0xFFFFD700),
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
            ConstText(
              text: value,
              color: Colors.white38,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ],
        ),
      ),
    );
  }
}

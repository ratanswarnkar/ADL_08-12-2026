import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/assets_const.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/game/ludo_game/online/ui/widget/online_common_widget.dart';
import 'package:grandMastii/features/game/ludo_game/repo/model/buy_coins_list_model.dart';
import 'package:grandMastii/features/game/ludo_game/helper/ludo_wallet_guard.dart';
import 'package:grandMastii/features/settings/providers/wallet_provider.dart';
import 'package:grandMastii/features/voice_party/providers/room_socket_provider.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';

/// Voice-room host: pick Free / paid diamond entry before creating Ludo.
/// Returns selected [bet_amount] (0 = free) or null if cancelled.
Future<int?> showVoicePartyLudoPackagePicker(
  BuildContext context, {
  required WidgetRef ref,
}) {
  return showModalBottomSheet<int>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (ctx) => _VoicePartyLudoPackageSheet(ref: ref),
  );
}

class _VoicePartyLudoPackageSheet extends ConsumerStatefulWidget {
  const _VoicePartyLudoPackageSheet({required this.ref});

  final WidgetRef ref;

  @override
  ConsumerState<_VoicePartyLudoPackageSheet> createState() =>
      _VoicePartyLudoPackageSheetState();
}

class _VoicePartyLudoPackageSheetState
    extends ConsumerState<_VoicePartyLudoPackageSheet> {
  int _selectedAmount = 0;
  bool _submitting = false;

  @override
  Widget build(BuildContext context) {
    final packages = mergeLudoEntryPackages(null);
    final wallet = ref.watch(walletProvider);
    final diamonds = wallet?.diamonds ?? 0;

    return Container(
      height: MediaQuery.of(context).size.height * 0.45,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.paddingOf(context).bottom + 5,
      ),
      child: Scaffold(
        body: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.black12,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            SizedBox(height: AppSpacing.md),
            const AppText(
              'Choose Ludo package',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColor.bottomNavDarkBg,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: AppSpacing.xs),
            const AppText(
              'Host must select entry tier before creating the room',
              fontSize: 12,
              color: Colors.black54,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: AppSpacing.sm),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(Graphics.diamondIcon, width: 20, height: 20),
                const SizedBox(width: 6),
                AppText(
                  'Balance: $diamonds',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColor.bottomNavDarkBg,
                ),
              ],
            ),
            SizedBox(height: AppSpacing.md),
            const AppText(
              'ROOM PACKAGE',
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: Colors.black45,
            ),
            SizedBox(height: AppSpacing.sm),
            OnlineSheetAmountChips(
              selected: _selectedAmount,
              onSelect: (v) => setState(() => _selectedAmount = v),
              amounts: packages,
              lightSurface: true,
            ),
            SizedBox(height: AppSpacing.lg),
            AppButton(
              text: _selectedAmount <= 0
                  ? 'Create free Ludo room'
                  : 'Create room · $_selectedAmount diamonds',
              isEnabled: !_submitting,
              isLoading: _submitting,
              onPressed: _submitting ? null : _confirm,
            ),
          ],
        ),
      ),
    );
  }

  void _confirm() async {
    if (_submitting) return;

    final bet = _selectedAmount;
    final userId = widget.ref.read(roomSocketProvider).currentUserId;
    if (userId != null && userId > 0) {
      final block = await LudoWalletGuard.blockReasonIfCannotAfford(
        userId: userId,
        betAmount: bet,
      );
      if (block != null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(block),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
    }

    setState(() => _submitting = true);
    if (!mounted) return;
    Navigator.pop(context, bet);
  }
}

import 'dart:ui';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/party/view/create_sheet.dart';
import 'package:grandMastii/features/voice_party/providers/gift_effect_preference_provider.dart';
import 'package:grandMastii/features/voice_party/providers/room_socket_provider.dart';
import 'package:grandMastii/features/voice_party/widgets/room_setting_screen.dart';
import 'package:grandMastii/features/voice_party/widgets/theme_selector_sheet.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/confirmation_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../generated/assets.dart';
import '../../../core/theme/back_ground_theme.dart';
import '../providers/speed_mode_preference_provider.dart';
import '../view/gift_history_screen.dart';
import '../view/select_pk_config.dart';
import 'block_effects_sgeet.dart';

/// Entry point for room settings sheet.
/// - [initialViewFromTopBar]: true when opened from top room bar tap → shows Room mode, Theme, Block effect, Lock, Room setting, Room type as main. Basic tools (Sound, Chat clean, Gift counting, Counter, PK) at top as expandable icons.
/// - [initialViewFromTopBar]: false when opened from settings button → shows Sound, Chat clean, Gift counting, Counter, PK as main. Room tools at top as expandable icons.
class NewRoomSettingsSheet extends ConsumerStatefulWidget {
  const NewRoomSettingsSheet({
    super.key,
    required this.roomState,
    this.initialViewFromTopBar = false,
  });

  final dynamic roomState;

  /// true = opened from top bar (room header tap) → main: room settings. false = opened from settings btn → main: basic tools.
  final bool initialViewFromTopBar;

  @override
  ConsumerState<NewRoomSettingsSheet> createState() =>
      _NewRoomSettingsSheetState();
}

class _NewRoomSettingsSheetState extends ConsumerState<NewRoomSettingsSheet> {
  bool _soundEnabled = true;
  int _seatMode = 23; // Default seat mode
  bool _isTogglingLock = false;
  bool _isTogglingCharisma = false;

  @override
  void initState() {
    super.initState();
    _loadSoundPreference();
  }

  Future<void> _loadSoundPreference() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _soundEnabled = prefs.getBool('sound_enabled') ?? true;
    });
  }

  Future<void> _saveSoundPreference(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('sound_enabled', value);
  }

  @override
  Widget build(BuildContext context) {
    final roomSocketState = ref.watch(roomSocketProvider);
    final currentMaxUsers = roomSocketState.roomState.room?.maxUsers ?? 20;
    _seatMode = currentMaxUsers;

    final textChatEnabled =
        roomSocketState.roomState.room?.isGroupChatEnabled ?? true;

    final roomLocked = roomSocketState.roomState.room?.isLocked ?? false;

    final giftEffectEnabled = ref.watch(giftEffectPreferenceProvider);
    final queueModeEnabled =
        roomSocketState.roomState.room?.isQueueMode ?? false;
    final isHostOrAdmin = widget.roomState.isCurrentUserHostOrAdmin();
    // final giftEffectEnabled = ref.watch(giftEffectPreferenceProvider);
    final speedModeEnabled = ref.watch(speedModePreferenceProvider);
    final charismaEnabled = roomSocketState.roomState.room?.isCharisma ?? true;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(0)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: AppImageBackground(
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.7,
            ),
            decoration: BoxDecoration(
              color: AppColor.white,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(0),
              ),
              border: Border.all(
                color: Colors.black.withValues(alpha: 0.1),
                width: 1,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Drag handle
                Container(
                  padding: const EdgeInsets.only(top: 12, bottom: 8),
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                // Header
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      AppText(
                        widget.initialViewFromTopBar
                            ? 'Room Tools'
                            : 'Basic Tools',
                        style: TextStyles.heading4(context).copyWith(
                          color: AppColor.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.close,
                            color: AppColor.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (isHostOrAdmin)
                          _buildMainSection(
                            textChatEnabled,
                            roomLocked,
                            queueModeEnabled,
                            giftEffectEnabled,
                            speedModeEnabled,
                            charismaEnabled,
                          )
                        else
                          _buildQuickSwitchRow(giftEffectEnabled),
                        AppSpacing.sizedBoxLg,
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMainSection(
    bool textChatEnabled,
    bool roomLocked,
    bool queueModeEnabled,
    bool speedModeEnabled,
    bool giftEffectEnabled,
    bool charismaEnabled,
  ) {
    if (widget.initialViewFromTopBar) {
      return _buildRoomToolsGrid(roomLocked, widget.roomState.room, charismaEnabled);
    }
    return _buildBasicToolsGrid(charismaEnabled);
  }

  Widget _buildBasicToolsGrid(bool charismaEnabled) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      childAspectRatio: .9,
      crossAxisCount: 4,
      children: [
        _buildSettingItem(
          imageAsset: _soundEnabled
              ? Assets.assets.icons.basicTools.spekerOn.path
              : Assets.assets.icons.basicTools.spekerOff.path,
          label: 'Sound',
          isToggle: true,
          value: _soundEnabled,
          onTap: () async {
            final newValue = !_soundEnabled;
            setState(() => _soundEnabled = newValue);
            await _saveSoundPreference(newValue);
          },
        ),
        _buildSettingItem(
          imageAsset: Assets.assets.icons.basicTools.roomChatClean.path,
          label: 'Room Chat Clean',
          isToggle: false,
          onTap: () => _handleClearChat(),
        ),
        _buildSettingItem(
          imageAsset: Assets.assets.icons.basicTools.giftCounting.path,
          label: 'Room gift Counting',
          isToggle: false,
          onTap: () {
            showModalBottomSheet(
              context: context,
              backgroundColor: Colors.transparent,
              isScrollControlled: true,
              builder: (_) => const GiftHistoryScreen(),
            );
          },
        ),
        _buildSettingItem(
          imageAsset: Assets.assets.icons.basicTools.counter.path,
          label: 'Charisma',
          isToggle: true,
          value: charismaEnabled,
          isLoading: _isTogglingCharisma,
          onTap: () => _handleToggleCharisma(),
        ),
        _buildSettingItem(
          icon: null,
          label: 'PK',
          isCustom: true,
          customWidget: Container(
            padding: const EdgeInsets.all(4),
            width: AspectSize.scale(context, 50),
            height: AspectSize.scale(context, 50),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.black.withValues(alpha: 0.1),
              border: Border.all(
                color: Colors.black.withValues(alpha: 0.2),
                width: 1,
              ),
            ),
            child: Image.asset(
              Assets.assets.icons.basicTools.roomPk.path,
              width: AspectSize.scale(context, 10),
              height: AspectSize.scale(context, 10),
              fit: BoxFit.contain,
            ),
          ),
          isToggle: false,
          onTap: () {
            final roomSocketState = ref.read(roomSocketProvider);
            if (roomSocketState.pkState.isActive) {
              _showPkAlreadyRunningDialog(context, ref);
              return;
            }
            context.pop();
            showModalBottomSheet(
              constraints: BoxConstraints(maxHeight: ScreenSize.height / 2),
              context: context,
              builder: (_) => SelectPkConfigWidget(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildRoomToolsGrid(bool roomLocked, dynamic room, bool charismaEnabled) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      childAspectRatio: .9,
      crossAxisCount: 4,
      children: [
        _buildSettingItem(
          imageAsset: Assets.assets.icons.basicTools.roomMode.path,
          label: 'Room mode',
          badge: '$_seatMode',
          isToggle: false,
          onTap: () => _showSeatModeSelector(),
        ),
        _buildSettingItem(
          imageAsset: Assets.assets.icons.basicTools.roomTheme.path,
          label: 'Room Theme',
          isToggle: false,
          onTap: () => _showThemeSelector(context),
        ),
        _buildSettingItem(
          imageAsset: Assets.assets.icons.basicTools.blockEffect.path,
          label: 'Block effect',
          isToggle: false,
          onTap: _showBlockEffectsSheet,
        ),
        _buildSettingItem(
          imageAsset: Assets.assets.icons.basicTools.roomTheme.path,
          label: 'Room Lock',
          isToggle: true,
          value: roomLocked,
          isLoading: _isTogglingLock,
          onTap: () => _handleToggleLockStatus(),
        ),
        _buildSettingItem(
          imageAsset: Assets.assets.icons.basicTools.counter.path,
          label: 'Charisma',
          isToggle: true,
          value: charismaEnabled,
          isLoading: _isTogglingCharisma,
          onTap: () => _handleToggleCharisma(),
        ),
        _buildSettingItem(
          imageAsset: Assets.assets.icons.basicTools.roomSetting.path,
          label: 'Room setting',
          isToggle: false,
          onTap: () {
            Navigator.pop(context);
            showModalBottomSheet(
              context: context,
              backgroundColor: Colors.transparent,
              isScrollControlled: true,
              builder: (_) => const RoomSettingScreen(),
            );
          },
        ),
        _buildSettingItem(
          imageAsset: Assets.assets.icons.basicTools.roomType.path,
          label: 'Room Type',
          isToggle: false,
          onTap: () {
            showModalBottomSheet(
              context: context,
              builder: (_) => CreateOptionSheet(currentRoom: room),
            );
          },
        ),
      ],
    );
  }

  Widget _buildQuickSwitchRow(bool giftEffectEnabled) {
    // final roomState = ref.watch(roomSocketProvider);
    // final roomType = roomState.roomState.room?.roomType ?? 1;

    return GridView.count(
      physics: NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      crossAxisCount: 4,
      shrinkWrap: true,
      childAspectRatio: 1,
      // mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildSettingItem(
          imageAsset: _soundEnabled
              ? Assets.assets.icons.basicTools.spekerOn.path
              : Assets.assets.icons.basicTools.spekerOff.path,
          label: 'Sound',
          isToggle: true,
          value: _soundEnabled,
          onTap: () async {
            final newValue = !_soundEnabled;
            setState(() => _soundEnabled = newValue);
            await _saveSoundPreference(newValue);
            Navigator.pop(context);
          },
        ),
        _buildSettingItem(
          imageAsset: Assets.assets.icons.basicTools.blockEffect.path,
          label: ' Block effect',
          isToggle: false,
          onTap: _showBlockEffectsSheet,
        ),

        // _buildSettingItem(
        //   icon: Icons.settings_outlined,
        //   label: 'Report',
        //   isToggle: false,
        //   onTap: () {},
        // ),

        // _buildSettingItem(
        //   icon: Icons.settings_outlined,
        //   label: 'Lucky Number',
        //   isToggle: false,
        //   onTap: () {},
        // ),
      ],
    );
  }

  Widget _buildSettingItem({
    IconData? icon,
    String? imageAsset,
    required String label,
    String? badge,
    bool isToggle = false,
    bool? value,
    bool isCustom = false,
    Widget? customWidget,
    bool isLoading = false,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Opacity(
        opacity: isLoading ? 0.6 : 1.0,
        child: SizedBox(
          width: AspectSize.scale(context, 80),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isCustom && customWidget != null)
                customWidget
              else
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      padding: EdgeInsets.all(8),
                      width: AspectSize.scale(context, 50),
                      height: AspectSize.scale(context, 50),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColor.bottomNavDarkBg.withValues(alpha: 0.1),
                        // borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColor.bottomNavDarkBg.withValues(
                            alpha: 0.2,
                          ),
                          width: 1,
                        ),
                      ),
                      child: imageAsset != null
                          ? Image.asset(
                              imageAsset,
                              width: AspectSize.scale(context, 20),
                              height: AspectSize.scale(context, 20),
                              fit: BoxFit.contain,
                            )
                          : icon != null
                          ? Icon(
                              icon,
                              color: AppColor.bottomNavDarkBg,
                              size: AspectSize.scale(context, 20),
                            )
                          : null,
                    ),
                    // Badge (for seat mode)
                    if (badge != null)
                      Positioned(
                        right: -2,
                        top: -2,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColor.primary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: AppText(
                            badge,
                            color: AppColor.bottomNavDarkBg,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                    // Toggle indicator
                    // if (isToggle && value != null)
                    //   Positioned(
                    //     right: 0,
                    //     bottom: 0,
                    //     child: isLoading
                    //         ? SizedBox(
                    //       width: 16,
                    //       height: 16,
                    //       child: CircularProgressIndicator(
                    //         strokeWidth: 2,
                    //         valueColor: AlwaysStoppedAnimation<Color>(
                    //           AppColor.white,
                    //         ),
                    //       ),
                    //     )
                    //         : Container(
                    //       width: 16,
                    //       height: 16,
                    //       decoration: BoxDecoration(
                    //         color: value ? Colors.green : Colors.grey,
                    //         shape: BoxShape.circle,
                    //         border: Border.all(
                    //           color: AppColor.white,
                    //           width: 2,
                    //         ),
                    //       ),
                    //     ),
                    //   ),
                  ],
                ),
              AppSpacing.sizedBoxSm,
              // Label
              AppText(
                label,
                style: TextStyles.caption2(
                  context,
                ).copyWith(color: AppColor.white, fontSize: 11),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// room chat clean
  void _handleClearChat() {
    final roomSocketState = ref.read(roomSocketProvider);
    if (roomSocketState.roomState.room == null ||
        roomSocketState.currentUserId == null) {
      showErrorMessage(context, 'Room information not available');
      return;
    }
    if (!roomSocketState.roomState.isCurrentUserHostOrAdmin()) {
      showErrorMessage(context, 'Only the host or admin can clear room chat');
      return;
    }

    // Directly clear chat without confirmation popup
    ref.read(roomSocketProvider.notifier).clearRoomChat();
    if (mounted) {
      showInfoMessage(context, 'Room chat cleared');
      // Close the bottom sheet immediately after clearing chat
      Navigator.pop(context);
    }
  }

  /// Toggle room charisma (host only). Emits room:chrishma_update; server broadcasts room:chrishma_lock_unlock.
  Future<void> _handleToggleCharisma() async {
    final roomSocketState = ref.read(roomSocketProvider);
    final room = roomSocketState.roomState.room;

    if (room == null || roomSocketState.currentUserId == null) {
      showErrorMessage(context, 'Room information not available');
      return;
    }

    if (!roomSocketState.roomState.isCurrentUserHostOrAdmin()) {
      showErrorMessage(context, 'Only the host can lock/unlock charisma');
      return;
    }

    setState(() => _isTogglingCharisma = true);

    // try {
    //   final success = await ref
    //       .read(roomSocketProvider.notifier)
    //       .toggleCharisma();
    //
    //   if (!mounted) return;
    //
    //   if (!success) {
    //     final errorMessage = ref.read(roomSocketProvider).errorMessage;
    //     showErrorMessage(context, errorMessage ?? 'Failed to update charisma');
    //   }
    //   // Success - state updates via room:chrishma_lock_unlock listener
    // } catch (e) {
    //   if (!mounted) return;
    //   showErrorMessage(context, 'Error updating charisma: ${e.toString()}');
    // }
    try {
      final success = await ref
          .read(roomSocketProvider.notifier)
          .toggleCharisma();

      if (!mounted) return;

      if (!success) {
        final errorMessage = ref.read(roomSocketProvider).errorMessage;
        showErrorMessage(context, errorMessage ?? 'Failed to update charisma');
      } else {
        Navigator.pop(context); // ✅ close after success
      }
    } catch (e) {
      if (!mounted) return;
      showErrorMessage(context, 'Error updating charisma: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() => _isTogglingCharisma = false);
      }
    }
  }

  /// Handle toggle lock status
  void _handleToggleLockStatus() {
    final roomSocketState = ref.read(roomSocketProvider);
    final currentUserId = roomSocketState.currentUserId;
    final room = roomSocketState.roomState.room;

    // Check if user is host
    if (room == null || currentUserId == null) {
      showErrorMessage(context, 'Room information not available');
      return;
    }

    if (room.hostId != currentUserId) {
      showErrorMessage(context, 'Only the host can lock/unlock the room');
      return;
    }

    // Show lock/unlock dialog
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => _LockRoomDialog(
        isCurrentlyLocked: room.isLocked,
        onSubmit: (shouldLock, pin) async {
          setState(() => _isTogglingLock = true);

          try {
            final success = shouldLock
                ? await ref
                      .read(roomSocketProvider.notifier)
                      .lockRoom(password: pin)
                : await ref
                      .read(roomSocketProvider.notifier)
                      .unlockRoom(password: null);

            if (!mounted) return;

            if (!success) {
              final errorMessage = ref.read(roomSocketProvider).errorMessage;
              showErrorMessage(
                context,
                errorMessage ??
                    'Failed to ${shouldLock ? 'lock' : 'unlock'} room',
              );
            }
            // Success - the state will automatically update via the room:update listener
          } catch (e) {
            if (!mounted) return;
            showErrorMessage(
              context,
              'Error ${room.isLocked ? 'unlocking' : 'locking'} room: ${e.toString()}',
            );
          } finally {
            if (mounted) {
              setState(() => _isTogglingLock = false);
            }
          }
        },
      ),
    );
  }

  void _showSeatModeSelector() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _SeatModeSelector(
        currentMode: _seatMode,
        onModeSelected: (mode) async {
          if (_seatMode == mode) {
            showInfoMessage(context, 'You have already selected the same seat');
            return;
          }
          final success = await ref
              .read(roomSocketProvider.notifier)
              .updateMaxUsers(maxUsers: mode);
          if (success) {
            setState(() => _seatMode = mode);
            context.pop();
            context.pop();
          } else {
            final errorMessage = ref.read(roomSocketProvider).errorMessage;
            showErrorMessage(
              context,
              errorMessage ?? 'Failed to update max users',
            );
          }
        },
      ),
    );
  }

  void _showThemeSelector(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const ThemeSelectorSheet(), // Show all themes
    );
  }

  // void _showGiftCountingScreen(BuildContext context) {
  //   showModalBottomSheet(
  //     context: context,
  //     backgroundColor: Colors.transparent,
  //     isScrollControlled: true,
  //     builder: (_) => const GiftCountingScreen(),
  //   );
  // }

  void _showBlockEffectsSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const BlockEffectsSheet(),
    );
  }

  void _showPkAlreadyRunningDialog(BuildContext context, WidgetRef ref) {
    context.showIOSConfirmationDialog(
      title: 'PK Already Running',
      message:
          'A PK battle is already in progress. Do you want to cancel the current PK?',
      confirmText: 'Proceed',
      cancelText: 'Cancel',
      isDestructive: false,
      onCancel: () {
        context.pop();
      },
      onConfirm: () async {
        final success = await ref.read(roomSocketProvider.notifier).cancelPk();
        if (context.mounted) {
          if (success) {
            showInfoMessage(context, 'PK has been cancelled');
          } else {
            showInfoMessage(context, 'Failed to cancel PK');
          }
          context.pop(); // Close confirmation dialog
          showModalBottomSheet(
            constraints: BoxConstraints(maxHeight: ScreenSize.height / 2),
            context: context,
            builder: (_) {
              return SelectPkConfigWidget();
            },
          );
        }
        ref.read(roomSocketProvider.notifier).clearPkState();
        // if (context.mounted) {
        //   showInfoMessage(context, 'PK has been cancelled');
        //   context.pop();
        // }
      },
    );
  }
}

class _SeatModeSelector extends ConsumerStatefulWidget {
  const _SeatModeSelector({
    required this.currentMode,
    required this.onModeSelected,
  });

  final int currentMode;
  final ValueChanged<int> onModeSelected;

  @override
  ConsumerState<_SeatModeSelector> createState() => _SeatModeSelectorState();
}

class _SeatModeSelectorState extends ConsumerState<_SeatModeSelector> {
  @override
  Widget build(BuildContext context) {
    return AppImageBackground(
      child: Container(
        width: ScreenSize.width,
        padding: EdgeInsets.only(
          left: AppSpacing.md,
          right: AppSpacing.md,
          bottom: AppSpacing.bottomPad(context),
          top: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.4),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppText(
              'Select Seat Mode',
              style: TextStyles.heading4(
                context,
              ).copyWith(color: AppColor.white, fontWeight: FontWeight.bold),
            ),
            AppSpacing.sizedBoxMd,
            GridView.count(
              padding: EdgeInsets.zero,
              crossAxisCount: 3,
              childAspectRatio: 2.5,
              crossAxisSpacing: AppSpacing.md,
              mainAxisSpacing: AppSpacing.md,
              shrinkWrap: true,
              children: [9, 13, 18, 23].map((mode) {
                final isSelected = widget.currentMode == mode;
                return GestureDetector(
                  onTap: () => widget.onModeSelected(mode),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColor.primary
                          : Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected
                            ? AppColor.primary
                            : Colors.white.withValues(alpha: 0.3),
                        width: 1,
                      ),
                    ),
                    alignment: AlignmentGeometry.center,
                    child: AppText(
                      '$mode seats',
                      style: TextStyles.body(context).copyWith(
                        color: AppColor.white,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            AppSpacing.sizedBoxMd,
          ],
        ),
      ),
    );
  }
}

class _LockRoomDialog extends StatefulWidget {
  const _LockRoomDialog({
    required this.isCurrentlyLocked,
    required this.onSubmit,
  });

  final bool isCurrentlyLocked;
  final void Function(bool shouldLock, String? pin) onSubmit;

  @override
  State<_LockRoomDialog> createState() => _LockRoomDialogState();
}

class _LockRoomDialogState extends State<_LockRoomDialog> {
  bool _shouldLock = false;
  final TextEditingController _pinController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _shouldLock = widget.isCurrentlyLocked;
  }

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: AppImageBackground(
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.1),
              width: 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AppText(
                    'Lock Room Settings',
                    style: TextStyles.heading4(context).copyWith(
                      color: AppColor.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close, color: AppColor.white, size: 24),
                  ),
                ],
              ),
              AppSpacing.sizedBoxLg,

              // Lock/Unlock Switch
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AppText(
                    'Lock Room',
                    style: TextStyles.body(context).copyWith(
                      color: AppColor.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Switch(
                    value: _shouldLock,
                    onChanged: (value) {
                      setState(() => _shouldLock = value);
                    },
                    activeColor: AppColor.primary,
                    activeTrackColor: AppColor.primary.withValues(alpha: 0.3),
                    inactiveThumbColor: Colors.grey,
                    inactiveTrackColor: Colors.grey.withValues(alpha: 0.3),
                  ),
                ],
              ),
              AppSpacing.sizedBoxMd,

              // PIN Field (only show when locking)
              if (_shouldLock) ...[
                AppText(
                  '4-Digit PIN',
                  style: TextStyles.caption(
                    context,
                  ).copyWith(color: AppColor.white.withValues(alpha: 0.8)),
                ),
                AppSpacing.sizedBoxSm,
                TextField(
                  controller: _pinController,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  textAlign: TextAlign.center,
                  style: TextStyles.body(context).copyWith(
                    color: AppColor.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 8,
                  ),
                  decoration: InputDecoration(
                    counterText: '',
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.1),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Colors.white.withValues(alpha: 0.3),
                        width: 1,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Colors.white.withValues(alpha: 0.3),
                        width: 1,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppColor.primary, width: 2),
                    ),
                    hintText: '0000',
                    hintStyle: TextStyles.body(context).copyWith(
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 24,
                      letterSpacing: 8,
                    ),
                  ),
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
              ],
              AppSpacing.sizedBoxLg,

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColor.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    disabledBackgroundColor: AppColor.primary.withValues(
                      alpha: 0.6,
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : AppText(
                          _shouldLock ? 'Lock Room' : 'Unlock Room',
                          style: TextStyles.body(context).copyWith(
                            color: AppColor.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleSubmit() {
    if (_shouldLock) {
      final pin = _pinController.text.trim();
      if (pin.length != 4) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enter a 4-digit PIN'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
      widget.onSubmit(true, pin);
    } else {
      widget.onSubmit(false, null);
    }
    Navigator.pop(context);
  }
}

// import 'dart:ui';
//
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:go_router/go_router.dart';
// import 'package:grandMastii/features/voice_party/providers/voice_party_call_provider.dart';
// import 'package:grandMastii/features/voice_party/widgets/room_setting_screen.dart';
// import 'package:grandMastii/features/voice_party/widgets/theme_selector_sheet.dart';
// import 'package:grandMastii/shared/widgets/confirmation_dialog.dart';
//
// import '../../../core/utils/app_messaging.dart';
// import '../../../core/utils/app_sizing.dart';
// import '../../../core/utils/app_spacing.dart';
// import '../../../core/utils/app_text_styles.dart';
// import '../../../core/utils/color_const.dart';
// import '../../../shared/widgets/app_text.dart';
// import '../models/room_member.dart';
// import '../models/pk_state.dart';
// import '../providers/gift_effect_preference_provider.dart';
// import '../providers/room_socket_provider.dart';
// import '../providers/speed_mode_preference_provider.dart';
// import '../view/select_pk_config.dart';
//
// /// New Room Settings Sheet matching screenshot design
// class NewRoomSettingsSheet extends ConsumerStatefulWidget {
//   const NewRoomSettingsSheet({super.key, required this.roomState});
//
//   final dynamic roomState;
//
//   @override
//   ConsumerState<NewRoomSettingsSheet> createState() =>
//       _NewRoomSettingsSheetState();
// }
//
// class _NewRoomSettingsSheetState extends ConsumerState<NewRoomSettingsSheet> {
//   bool _winFloatEnabled = true;
//   int _seatMode = 20; // Default seat mode
//   bool _isTogglingChat = false;
//   bool _isTogglingLock = false;
//   bool _isTogglingQueue = false;
//   bool _isTogglingCharisma = false;
//
//   @override
//   Widget build(BuildContext context) {
//     final roomSocketState = ref.watch(roomSocketProvider);
//     final currentMaxUsers = roomSocketState.roomState.room?.maxUsers ?? 20;
//     _seatMode = currentMaxUsers;
//
//     // Get actual chat status from room state (defaults to true if null)
//     final textChatEnabled =
//         roomSocketState.roomState.room?.isGroupChatEnabled ?? true;
//
//     // Get actual lock status from room state
//     final roomLocked = roomSocketState.roomState.room?.isLocked ?? false;
//
//     // Get gift effect and speed mode preference from local storage
//     final giftEffectEnabled = ref.watch(giftEffectPreferenceProvider);
//     final speedModeEnabled = ref.watch(speedModePreferenceProvider);
//
//     // Get queue mode status from room state
//     final queueModeEnabled =
//         roomSocketState.roomState.room?.isQueueMode ?? false;
//     // Get charisma status from room state (defaults to true if null)
//     final charismaEnabled = roomSocketState.roomState.room?.isCharisma ?? true;
//     final isHostOrAdmin = widget.roomState.isCurrentUserHostOrAdmin();
//     return ClipRRect(
//       borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
//       child: BackdropFilter(
//         filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
//         child: Container(
//           constraints: BoxConstraints(
//             maxHeight: MediaQuery.of(context).size.height * 0.7,
//           ),
//           decoration: BoxDecoration(
//             gradient: LinearGradient(
//               begin: Alignment.topCenter,
//               end: Alignment.bottomCenter,
//               colors: [
//                 AppColor.bottomNavDarkBg.withValues(alpha: 0.95),
//                 AppColor.bottomNavDarkBg.withValues(alpha: 0.98),
//               ],
//             ),
//             borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
//             border: Border.all(
//               color: Colors.white.withValues(alpha: 0.1),
//               width: 1,
//             ),
//           ),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               // Drag handle
//               Container(
//                 padding: const EdgeInsets.only(top: 12, bottom: 8),
//                 child: Container(
//                   width: 40,
//                   height: 4,
//                   decoration: BoxDecoration(
//                     color: Colors.white.withValues(alpha: 0.3),
//                     borderRadius: BorderRadius.circular(2),
//                   ),
//                 ),
//               ),
//               // Header
//               Padding(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: AppSpacing.md,
//                   vertical: AppSpacing.sm,
//                 ),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     AppText(
//                       'Room Settings',
//                       style: TextStyles.heading4(context).copyWith(
//                         color: AppColor.white,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     IconButton(
//                       onPressed: () => Navigator.pop(context),
//                       icon: Container(
//                         padding: const EdgeInsets.all(4),
//                         decoration: BoxDecoration(
//                           color: Colors.white.withValues(alpha: 0.1),
//                           shape: BoxShape.circle,
//                         ),
//                         child: Icon(
//                           Icons.close,
//                           color: AppColor.white,
//                           size: 20,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               Flexible(
//                 child: SingleChildScrollView(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: AppSpacing.md,
//                     vertical: AppSpacing.sm,
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       if (isHostOrAdmin)
//                         _buildRoomSettingRow(
//                           textChatEnabled,
//                           roomLocked,
//                           queueModeEnabled,
//                           charismaEnabled,
//                         ),
//                       _buildSectionHeader('Quick switch'),
//                       AppSpacing.sizedBoxLg,
//                       _buildQuickSwitchRow(giftEffectEnabled, speedModeEnabled),
//                       AppSpacing.sizedBoxLg,
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildSectionHeader(String title) {
//     return AppText(
//       title,
//       style: TextStyles.body(context).copyWith(
//         color: AppColor.white,
//         fontWeight: FontWeight.bold,
//         fontSize: 16,
//       ),
//     );
//   }
//
//   Widget _buildRoomSettingRow(
//       bool textChatEnabled,
//       bool roomLocked,
//       bool queueModeEnabled,
//       bool charismaEnabled,
//       ) {
//     return GridView.count(
//       shrinkWrap: true,
//       physics: NeverScrollableScrollPhysics(),
//       padding: EdgeInsets.zero,
//       childAspectRatio: .8,
//       crossAxisCount: 5,
//       children: [
//         _buildSettingItem(
//           icon: Icons.chat_bubble_outline,
//           label: 'Text Chat',
//           isToggle: true,
//           value: textChatEnabled,
//           isLoading: _isTogglingChat,
//           onTap: () => _handleToggleChatStatus(),
//         ),
//         _buildSettingItem(
//           icon: Icons.delete_sweep_outlined,
//           label: 'Clear chat',
//           isToggle: false,
//           onTap: () => _handleClearChat(),
//         ),
//         _buildSettingItem(
//           icon: Icons.lock_outline,
//           label: 'Lock room',
//           isToggle: true,
//           value: roomLocked,
//           isLoading: _isTogglingLock,
//           onTap: () => _handleToggleLockStatus(),
//         ),
//         _buildSettingItem(
//           icon: Icons.favorite_outline,
//           label: 'Charisma',
//           isToggle: true,
//           value: charismaEnabled,
//           isLoading: _isTogglingCharisma,
//           onTap: () => _handleToggleCharisma(),
//         ),
//         _buildSettingItem(
//           icon: Icons.person_add_outlined,
//           label: 'Queue',
//           isToggle: true,
//           value: queueModeEnabled,
//           isLoading: _isTogglingQueue,
//           onTap: () => _handleToggleQueueMode(),
//         ),
//         _buildSettingItem(
//           icon: Icons.event_seat,
//           label: 'Seat mode',
//           badge: '$_seatMode',
//           isToggle: false,
//           onTap: () {
//             _showSeatModeSelector();
//           },
//         ),
//         _buildSettingItem(
//           icon: Icons.checkroom_outlined,
//           label: 'Theme',
//           isToggle: false,
//           onTap: () {
//             _showThemeSelector(context);
//           },
//         ),
//         _buildSettingItem(
//           icon: Icons.settings_outlined,
//           label: 'Room setting',
//           isToggle: false,
//           onTap: () {
//             Navigator.pop(context);
//             Navigator.push(
//               context,
//               MaterialPageRoute(builder: (_) => const RoomSettingScreen()),
//             );
//           },
//         ),
//         _buildSettingItem(
//           icon: null,
//           label: 'PK',
//           isCustom: true,
//           customWidget: Container(
//             width: AspectSize.scale(context, 45),
//             height: AspectSize.scale(context, 45),
//             decoration: BoxDecoration(
//               // color: Colors.red,
//               gradient: LinearGradient(
//                 colors: [Colors.red, Colors.deepPurpleAccent],
//               ),
//               shape: BoxShape.circle,
//             ),
//             child: Center(
//               child: AppText(
//                 'PK',
//                 style: TextStyles.body(
//                   context,
//                 ).copyWith(color: AppColor.white, fontWeight: FontWeight.bold),
//               ),
//             ),
//           ),
//           isToggle: false,
//           onTap: () {
//             final roomSocketState = ref.read(roomSocketProvider);
//             if (roomSocketState.pkState.isActive) {
//               // context.pop();
//               _showPkAlreadyRunningDialog(context, ref);
//               return;
//             }
//             context.pop();
//             showModalBottomSheet(
//               constraints: BoxConstraints(maxHeight: ScreenSize.height / 2),
//               context: context,
//               builder: (_) {
//                 return SelectPkConfigWidget();
//               },
//             );
//           },
//         ),
//         // Show Cancel PK option only when PK is active
//         // Builder(
//         //   builder: (context) {
//         //     final roomSocketState = ref.watch(roomSocketProvider);
//         //     if (!roomSocketState.pkState.isActive) {
//         //       return const SizedBox.shrink();
//         //     }
//         //     return _buildSettingItem(
//         //       icon: Icons.cancel_outlined,
//         //       label: 'Cancel PK',
//         //       isToggle: false,
//         //       onTap: () {
//         //         _showCancelPkConfirmationDialog(context, ref);
//         //       },
//         //     );
//         //   },
//         // ),
//       ],
//     );
//   }
//
//   Widget _buildQuickSwitchRow(bool giftEffectEnabled, bool speedModeEnabled) {
//     final roomState = ref.watch(roomSocketProvider);
//     final roomType = roomState.roomState.room?.roomType ?? 1;
//
//     // When speed mode is on, effects (gift full screen, entry effects) are disabled locally
//     final effectsDisabledBySpeedMode = speedModeEnabled;
//     final isSpeakerEnabled = ref.watch(
//       voicePartyCallProvider.select((s) => s.isSpeakerEnabled),
//     );
//
//     return GridView.count(
//       physics: NeverScrollableScrollPhysics(),
//       padding: EdgeInsets.zero,
//       crossAxisCount: 4,
//       shrinkWrap: true,
//       childAspectRatio: .9,
//       // mainAxisAlignment: MainAxisAlignment.spaceAround,
//       children: [
//         _buildSettingItem(
//           icon: Icons.volume_up_outlined,
//           label: 'Sound',
//           isToggle: true,
//           value: isSpeakerEnabled,
//           onTap: () {
//             ref.read(voicePartyCallProvider.notifier).toggleSpeaker();
//           },
//         ),
//         _buildSettingItem(
//           icon: Icons.card_giftcard_outlined,
//           label: 'Gift effect',
//           isToggle: true,
//           value: effectsDisabledBySpeedMode ? false : giftEffectEnabled,
//           isDisabled: effectsDisabledBySpeedMode,
//           onTap: () {
//             if (effectsDisabledBySpeedMode) return;
//             ref.read(giftEffectPreferenceProvider.notifier).toggle();
//           },
//         ),
//         _buildSettingItem(
//           icon: Icons.speed_outlined,
//           label: 'Speed mode',
//           isToggle: true,
//           value: speedModeEnabled,
//           onTap: () {
//             ref.read(speedModePreferenceProvider.notifier).toggle();
//           },
//         ),
//         _buildSettingItem(
//           icon: Icons.stars_outlined,
//           label: 'Win Float',
//           isToggle: true,
//           value: effectsDisabledBySpeedMode ? false : _winFloatEnabled,
//           isDisabled: effectsDisabledBySpeedMode,
//           onTap: () {
//             if (effectsDisabledBySpeedMode) return;
//             setState(() => _winFloatEnabled = !_winFloatEnabled);
//             // TODO: Update backend
//           },
//         ),
//         _buildSettingItem(
//           icon: roomType == 3 ? Icons.videocam_outlined : Icons.music_note,
//           label: roomType == 3 ? 'Play video' : 'Play music',
//           isToggle: false,
//           onTap: () {
//             if (roomType == 3) {
//               _openVideoList(context);
//             } else {
//               _openMusicList(context);
//             }
//           },
//         ),
//       ],
//     );
//   }
//
//   Widget _buildSettingItem({
//     IconData? icon,
//     required String label,
//     String? badge,
//     bool isToggle = false,
//     bool? value,
//     bool isCustom = false,
//     Widget? customWidget,
//     bool isLoading = false,
//     bool isDisabled = false,
//     required VoidCallback onTap,
//   }) {
//     final disabled = isLoading || isDisabled;
//     return GestureDetector(
//       onTap: disabled ? null : onTap,
//       child: Opacity(
//         opacity: disabled ? 0.5 : (isLoading ? 0.6 : 1.0),
//         child: SizedBox(
//           width: AspectSize.scale(context, 80),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               // Icon or custom widget
//               if (isCustom && customWidget != null)
//                 customWidget
//               else
//                 Stack(
//                   clipBehavior: Clip.none,
//                   children: [
//                     Container(
//                       width: AspectSize.scale(context, 45),
//                       height: AspectSize.scale(context, 45),
//                       decoration: BoxDecoration(
//                         shape: BoxShape.circle,
//                         color: Colors.white.withValues(alpha: 0.1),
//                         // borderRadius: BorderRadius.circular(12),
//                         border: Border.all(
//                           color: Colors.white.withValues(alpha: 0.2),
//                           width: 1,
//                         ),
//                       ),
//                       child: icon != null
//                           ? Icon(
//                         icon,
//                         color: AppColor.white,
//                         size: AspectSize.scale(context, 24),
//                       )
//                           : null,
//                     ),
//                     // Badge (for seat mode)
//                     if (badge != null)
//                       Positioned(
//                         right: -2,
//                         top: -2,
//                         child: Container(
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 6,
//                             vertical: 2,
//                           ),
//                           decoration: BoxDecoration(
//                             color: AppColor.primary,
//                             borderRadius: BorderRadius.circular(10),
//                           ),
//                           child: AppText(
//                             badge,
//                             style: TextStyles.caption2(context).copyWith(
//                               color: AppColor.white,
//                               fontSize: 10,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ),
//                       ),
//                     // Toggle indicator
//                     if (isToggle && value != null)
//                       Positioned(
//                         right: 0,
//                         bottom: 0,
//                         child: isLoading
//                             ? SizedBox(
//                           width: AspectSize.scale(context, 12),
//                           height: AspectSize.scale(context, 12),
//                           child: CircularProgressIndicator(
//                             strokeWidth: 1,
//                             valueColor: AlwaysStoppedAnimation<Color>(
//                               AppColor.white,
//                             ),
//                           ),
//                         )
//                             : Container(
//                           width: AspectSize.scale(context, 12),
//                           height: AspectSize.scale(context, 12),
//                           decoration: BoxDecoration(
//                             color: value ? Colors.green : Colors.grey,
//                             shape: BoxShape.circle,
//                             border: Border.all(
//                               color: AppColor.white,
//                               width: 2,
//                             ),
//                           ),
//                         ),
//                       ),
//                   ],
//                 ),
//               AppSpacing.sizedBoxSm,
//               // Label
//               AppText(
//                 label,
//                 style: TextStyles.caption2(context).copyWith(
//                   color: AppColor.white,
//                   fontSize: AspectSize.scale(context, 10),
//                 ),
//                 textAlign: TextAlign.center,
//                 maxLines: 2,
//                 overflow: TextOverflow.ellipsis,
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   /// Handle toggle queue mode
//   Future<void> _handleToggleQueueMode() async {
//     final roomSocketState = ref.read(roomSocketProvider);
//     final currentUserId = roomSocketState.currentUserId;
//     final room = roomSocketState.roomState.room;
//
//     // Check if user is host
//     if (room == null || currentUserId == null) {
//       showErrorMessage(context, 'Room information not available');
//       return;
//     }
//
//     if (!roomSocketState.roomState.isCurrentUserHostOrAdmin()) {
//       showErrorMessage(context, 'Only the host or admin can toggle queue mode');
//       return;
//     }
//
//     // setState(() => _isTogglingQueue = true);
//
//     try {
//       final success = await ref
//           .read(roomSocketProvider.notifier)
//           .toggleQueueMode();
//
//       if (!mounted) return;
//
//       if (!success) {
//         final errorMessage = ref.read(roomSocketProvider).errorMessage;
//         showErrorMessage(
//           context,
//           errorMessage ?? 'Failed to toggle queue mode',
//         );
//       }
//       // Success - the state will automatically update via the queue_mode_update listener
//     } catch (e) {
//       if (!mounted) return;
//       showErrorMessage(context, 'Error toggling queue mode: ${e.toString()}');
//     } finally {
//       if (mounted) {
//         setState(() => _isTogglingQueue = false);
//       }
//     }
//   }
//
//   /// Handle toggle lock status
//   void _handleToggleLockStatus() {
//     final roomSocketState = ref.read(roomSocketProvider);
//     final currentUserId = roomSocketState.currentUserId;
//     final room = roomSocketState.roomState.room;
//
//     // Check if user is host
//     if (room == null || currentUserId == null) {
//       showErrorMessage(context, 'Room information not available');
//       return;
//     }
//
//     if (!roomSocketState.roomState.isCurrentUserHostOrAdmin()) {
//       showErrorMessage(
//         context,
//         'Only the host or admin can lock/unlock the room',
//       );
//       return;
//     }
//
//     // Show lock/unlock dialog
//     showDialog(
//       context: context,
//       barrierDismissible: true,
//       builder: (context) => _LockRoomDialog(
//         isCurrentlyLocked: room.isLocked,
//         onSubmit: (shouldLock, pin) async {
//           setState(() => _isTogglingLock = true);
//
//           try {
//             final success = shouldLock
//                 ? await ref
//                 .read(roomSocketProvider.notifier)
//                 .lockRoom(password: pin)
//                 : await ref
//                 .read(roomSocketProvider.notifier)
//                 .unlockRoom(password: null);
//
//             if (!mounted) return;
//
//             if (!success) {
//               final errorMessage = ref.read(roomSocketProvider).errorMessage;
//               showErrorMessage(
//                 context,
//                 errorMessage ??
//                     'Failed to ${shouldLock ? 'lock' : 'unlock'} room',
//               );
//             }
//             // Success - the state will automatically update via the room:update listener
//           } catch (e) {
//             if (!mounted) return;
//             showErrorMessage(
//               context,
//               'Error ${room.isLocked ? 'unlocking' : 'locking'} room: ${e.toString()}',
//             );
//           } finally {
//             if (mounted) {
//               setState(() => _isTogglingLock = false);
//             }
//           }
//         },
//       ),
//     );
//   }
//
//   /// Handle toggle chat status
//   Future<void> _handleToggleChatStatus() async {
//     final roomSocketState = ref.read(roomSocketProvider);
//     final currentUserId = roomSocketState.currentUserId;
//     final room = roomSocketState.roomState.room;
//
//     // Check if user is host
//     if (room == null || currentUserId == null) {
//       showErrorMessage(context, 'Room information not available');
//       return;
//     }
//
//     if (!roomSocketState.roomState.isCurrentUserHostOrAdmin()) {
//       showErrorMessage(
//         context,
//         'Only the host or admin can toggle group chat status',
//       );
//       return;
//     }
//
//     // setState(() => _isTogglingChat = true);
//
//     try {
//       final success = await ref
//           .read(roomSocketProvider.notifier)
//           .toggleChatStatus();
//
//       if (!mounted) return;
//
//       if (!success) {
//         final errorMessage = ref.read(roomSocketProvider).errorMessage;
//         showErrorMessage(
//           context,
//           errorMessage ?? 'Failed to toggle chat status',
//         );
//       }
//       // Success - the state will automatically update via the listener
//     } catch (e) {
//       if (!mounted) return;
//       showErrorMessage(context, 'Error toggling chat status: ${e.toString()}');
//     } finally {
//       if (mounted) {
//         setState(() => _isTogglingChat = false);
//       }
//     }
//   }
//
//   /// Toggle room charisma (host only). Emits room:chrishma_update; server broadcasts room:chrishma_lock_unlock.
//   Future<void> _handleToggleCharisma() async {
//     final roomSocketState = ref.read(roomSocketProvider);
//     final room = roomSocketState.roomState.room;
//
//     if (room == null || roomSocketState.currentUserId == null) {
//       showErrorMessage(context, 'Room information not available');
//       return;
//     }
//
//     if (!roomSocketState.roomState.isCurrentUserHostOrAdmin()) {
//       showErrorMessage(context, 'Only the host can lock/unlock charisma');
//       return;
//     }
//
//     setState(() => _isTogglingCharisma = true);
//
//     try {
//       final success = await ref
//           .read(roomSocketProvider.notifier)
//           .toggleCharisma();
//
//       if (!mounted) return;
//
//       if (!success) {
//         final errorMessage = ref.read(roomSocketProvider).errorMessage;
//         showErrorMessage(context, errorMessage ?? 'Failed to update charisma');
//       }
//       // Success - state updates via room:chrishma_lock_unlock listener
//     } catch (e) {
//       if (!mounted) return;
//       showErrorMessage(context, 'Error updating charisma: ${e.toString()}');
//     } finally {
//       if (mounted) {
//         setState(() => _isTogglingCharisma = false);
//       }
//     }
//   }
//
//   /// Clear room chat (host/admin). Emits groupchat:clear; all users receive groupchat:cleared.
//   void _handleClearChat() {
//     final roomSocketState = ref.read(roomSocketProvider);
//     if (roomSocketState.roomState.room == null ||
//         roomSocketState.currentUserId == null) {
//       showErrorMessage(context, 'Room information not available');
//       return;
//     }
//     if (!roomSocketState.roomState.isCurrentUserHostOrAdmin()) {
//       showErrorMessage(context, 'Only the host or admin can clear room chat');
//       return;
//     }
//     context.showIOSConfirmationDialog(
//       title: 'Clear chat',
//       message:
//       'Clear all messages in this room for everyone? This cannot be undone.',
//       confirmText: 'Clear',
//       cancelText: 'Cancel',
//       isDestructive: true,
//       onCancel: () {
//         context.pop();
//       },
//       onConfirm: () {
//         ref.read(roomSocketProvider.notifier).clearRoomChat();
//         if (mounted) {
//           showInfoMessage(context, 'Room chat cleared');
//           context.pop();
//         }
//       },
//     );
//   }
//
//   void _showPkAlreadyRunningDialog(BuildContext context, WidgetRef ref) {
//     context.showIOSConfirmationDialog(
//       title: 'PK Already Running',
//       message:
//       'A PK battle is already in progress. Do you want to cancel the current PK?',
//       confirmText: 'Proceed',
//       cancelText: 'Cancel',
//       isDestructive: false,
//       onCancel: () {
//         context.pop();
//       },
//       onConfirm: () async {
//         final success = await ref.read(roomSocketProvider.notifier).cancelPk();
//         if (context.mounted) {
//           if (success) {
//             showInfoMessage(context, 'PK has been cancelled');
//           } else {
//             showInfoMessage(context, 'Failed to cancel PK');
//           }
//           context.pop(); // Close confirmation dialog
//           showModalBottomSheet(
//             constraints: BoxConstraints(maxHeight: ScreenSize.height / 2),
//             context: context,
//             builder: (_) {
//               return SelectPkConfigWidget();
//             },
//           );
//         }
//         ref.read(roomSocketProvider.notifier).clearPkState();
//         // if (context.mounted) {
//         //   showInfoMessage(context, 'PK has been cancelled');
//         //   context.pop();
//         // }
//       },
//     );
//   }
//
//   void _showCancelPkConfirmationDialog(BuildContext context, WidgetRef ref) {
//     final roomSocketState = ref.read(roomSocketProvider);
//     final pkStatus = roomSocketState.pkState.status;
//     final isActive = pkStatus == PkStatus.started;
//
//     context.showIOSConfirmationDialog(
//       title: 'Cancel PK Battle',
//       message: isActive
//           ? 'Are you sure you want to end the current PK battle?'
//           : 'Are you sure you want to cancel the PK invitation?',
//       confirmText: 'Yes, Cancel',
//       cancelText: 'No',
//       isDestructive: true,
//       onCancel: () {
//         context.pop();
//       },
//       onConfirm: () async {
//         final success = await ref.read(roomSocketProvider.notifier).cancelPk();
//         if (context.mounted) {
//           if (success) {
//             showInfoMessage(context, 'PK has been cancelled');
//           } else {
//             showInfoMessage(context, 'Failed to cancel PK');
//           }
//           context.pop(); // Close confirmation dialog
//           context.pop(); // Close settings sheet
//         }
//       },
//     );
//   }
//
//   void _showSeatModeSelector() {
//     showModalBottomSheet(
//       context: context,
//       backgroundColor: Colors.transparent,
//       builder: (context) => _SeatModeSelector(
//         currentMode: _seatMode,
//         onModeSelected: (mode) async {
//           if (_seatMode == mode) {
//             showInfoMessage(context, 'You have already selected the same seat');
//             return;
//           }
//           final roomSocketState = ref.read(roomSocketProvider);
//           final members = roomSocketState.roomState.members;
//           final currentUserId = roomSocketState.currentUserId;
//           // Users on a seat with position > new max will be removed from the mic
//           final affected = members
//               .where(
//                 (m) =>
//             m.micPosition != null &&
//                 m.leftAt == null &&
//                 m.micPosition! > mode,
//           )
//               .toList();
//
//           if (affected.isNotEmpty) {
//             final names = affected.map((m) => m.name).join(', ');
//             final message = mode == 1
//                 ? 'Reducing to $mode seat will remove the following user(s) from their seats: $names. They will be removed from the mic. Continue?'
//                 : 'Reducing to $mode seats will remove the following user(s) from their seats: $names. They will be removed from the mic. Continue?';
//             context.showIOSConfirmationDialog(
//               title: 'Seat change affects users',
//               message: message,
//               confirmText: 'Continue',
//               cancelText: 'Cancel',
//               isDestructive: false,
//               onCancel: () => context.pop(),
//               onConfirm: () {
//                 context.pop(); // close dialog
//                 Navigator.of(context).pop(); // close seat selector
//                 _applySeatChangeWithLeaveMic(
//                   newMaxUsers: mode,
//                   affectedMembers: affected,
//                   currentUserId: currentUserId,
//                 );
//               },
//             );
//             return;
//           }
//
//           final success = await ref
//               .read(roomSocketProvider.notifier)
//               .updateMaxUsers(maxUsers: mode);
//           if (!mounted) return;
//           if (success) {
//             setState(() => _seatMode = mode);
//             context.pop();
//             context.pop();
//           } else {
//             final errorMessage = ref.read(roomSocketProvider).errorMessage;
//             showErrorMessage(
//               context,
//               errorMessage ?? 'Failed to update max users',
//             );
//           }
//         },
//       ),
//     );
//   }
//
//   /// Apply seat count change: leave mic for affected users, then update max users.
//   Future<void> _applySeatChangeWithLeaveMic({
//     required int newMaxUsers,
//     required List<RoomMember> affectedMembers,
//     required int? currentUserId,
//   }) async {
//     final notifier = ref.read(roomSocketProvider.notifier);
//     for (final m in affectedMembers) {
//       final userId = m.userId;
//       if (userId == currentUserId) {
//         await notifier.standUp();
//       } else {
//         await notifier.toggleMic(
//           turnOn: false,
//           position: null,
//           targetUserId: userId,
//         );
//       }
//     }
//     final success = await notifier.updateMaxUsers(maxUsers: newMaxUsers);
//     if (!mounted) return;
//     if (success) {
//       setState(() => _seatMode = newMaxUsers);
//       Navigator.of(context).pop(); // close settings sheet
//       showInfoMessage(context, 'Seat mode updated');
//     } else {
//       final errorMessage = ref.read(roomSocketProvider).errorMessage;
//       showErrorMessage(context, errorMessage ?? 'Failed to update seat mode');
//     }
//   }
//
//   void _showThemeSelector(BuildContext context) {
//     showModalBottomSheet(
//       context: context,
//       backgroundColor: Colors.transparent,
//       isScrollControlled: true,
//       builder: (_) => const ThemeSelectorSheet(), // Show all themes
//     );
//   }
//
//   void _openMusicList(BuildContext context) {
//     final roomSocketState = ref.read(roomSocketProvider);
//     final roomId = roomSocketState.currentRoomId;
//
//     if (roomId == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Room information not available'),
//           behavior: SnackBarBehavior.floating,
//         ),
//       );
//       return;
//     }
//
//     // Close the settings sheet first
//     Navigator.pop(context);
//
//     // Navigate to music list screen
//     context.push('/voice-party/music', extra: {'roomId': roomId});
//   }
//
//   void _openVideoList(BuildContext context) {
//     final roomSocketState = ref.read(roomSocketProvider);
//     final roomId = roomSocketState.currentRoomId;
//
//     if (roomId == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Room information not available'),
//           behavior: SnackBarBehavior.floating,
//         ),
//       );
//       return;
//     }
//
//     // Close the settings sheet first
//     Navigator.pop(context);
//
//     // Navigate to video list screen
//     context.push('/voice-party/video', extra: {'roomId': roomId});
//   }
// }
//
// class _SeatModeSelector extends ConsumerStatefulWidget {
//   const _SeatModeSelector({
//     required this.currentMode,
//     required this.onModeSelected,
//   });
//
//   final int currentMode;
//   final ValueChanged<int> onModeSelected;
//
//   @override
//   ConsumerState<_SeatModeSelector> createState() => _SeatModeSelectorState();
// }
//
// class _SeatModeSelectorState extends ConsumerState<_SeatModeSelector> {
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: ScreenSize.width,
//       padding: EdgeInsets.only(
//         left: AppSpacing.md,
//         right: AppSpacing.md,
//         bottom: AppSpacing.bottomPad(context),
//         top: AppSpacing.md,
//       ),
//       decoration: BoxDecoration(
//         color: AppColor.bottomNavDarkBg,
//         borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
//       ),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           AppText(
//             'Select Seat Mode',
//             style: TextStyles.heading4(
//               context,
//             ).copyWith(color: AppColor.white, fontWeight: FontWeight.bold),
//           ),
//           AppSpacing.sizedBoxMd,
//           GridView.count(
//             padding: EdgeInsets.zero,
//             crossAxisCount: 3,
//             childAspectRatio: 2.5,
//             crossAxisSpacing: AppSpacing.md,
//             mainAxisSpacing: AppSpacing.md,
//             shrinkWrap: true,
//             children: [5, 10, 15, 20].map((mode) {
//               final isSelected = widget.currentMode == mode;
//               return GestureDetector(
//                 onTap: () => widget.onModeSelected(mode),
//                 child: Container(
//                   padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm),
//                   decoration: BoxDecoration(
//                     color: isSelected
//                         ? AppColor.primary
//                         : Colors.white.withValues(alpha: 0.1),
//                     borderRadius: BorderRadius.circular(8),
//                     border: Border.all(
//                       color: isSelected
//                           ? AppColor.primary
//                           : Colors.white.withValues(alpha: 0.3),
//                       width: 1,
//                     ),
//                   ),
//                   alignment: AlignmentGeometry.center,
//                   child: AppText(
//                     '$mode seats',
//                     style: TextStyles.body(context).copyWith(
//                       color: AppColor.white,
//                       fontWeight: isSelected
//                           ? FontWeight.bold
//                           : FontWeight.normal,
//                     ),
//                   ),
//                 ),
//               );
//             }).toList(),
//           ),
//           AppSpacing.sizedBoxMd,
//         ],
//       ),
//     );
//   }
// }
//
// class _LockRoomDialog extends StatefulWidget {
//   const _LockRoomDialog({
//     required this.isCurrentlyLocked,
//     required this.onSubmit,
//   });
//
//   final bool isCurrentlyLocked;
//   final void Function(bool shouldLock, String? pin) onSubmit;
//
//   @override
//   State<_LockRoomDialog> createState() => _LockRoomDialogState();
// }
//
// class _LockRoomDialogState extends State<_LockRoomDialog> {
//   bool _shouldLock = false;
//   final TextEditingController _pinController = TextEditingController();
//   bool _isLoading = false;
//
//   @override
//   void initState() {
//     super.initState();
//     _shouldLock = widget.isCurrentlyLocked;
//   }
//
//   @override
//   void dispose() {
//     _pinController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Dialog(
//       backgroundColor: Colors.transparent,
//       child: Container(
//         padding: const EdgeInsets.all(24),
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//             colors: [
//               AppColor.bottomNavDarkBg.withValues(alpha: 0.95),
//               AppColor.bottomNavDarkBg.withValues(alpha: 0.98),
//             ],
//           ),
//           borderRadius: BorderRadius.circular(20),
//           border: Border.all(
//             color: Colors.white.withValues(alpha: 0.1),
//             width: 1,
//           ),
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             // Header
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 AppText(
//                   'Lock Room Settings',
//                   style: TextStyles.heading4(context).copyWith(
//                     color: AppColor.white,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 IconButton(
//                   onPressed: () => Navigator.pop(context),
//                   icon: Icon(Icons.close, color: AppColor.white, size: 24),
//                 ),
//               ],
//             ),
//             AppSpacing.sizedBoxLg,
//
//             // Lock/Unlock Switch
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 AppText(
//                   'Lock Room',
//                   style: TextStyles.body(context).copyWith(
//                     color: AppColor.white,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//                 Switch(
//                   value: _shouldLock,
//                   onChanged: (value) {
//                     setState(() => _shouldLock = value);
//                   },
//                   activeColor: AppColor.primary,
//                   activeTrackColor: AppColor.primary.withValues(alpha: 0.3),
//                   inactiveThumbColor: Colors.grey,
//                   inactiveTrackColor: Colors.grey.withValues(alpha: 0.3),
//                 ),
//               ],
//             ),
//             AppSpacing.sizedBoxMd,
//
//             // PIN Field (only show when locking)
//             if (_shouldLock) ...[
//               AppText(
//                 '4-Digit PIN',
//                 style: TextStyles.caption(
//                   context,
//                 ).copyWith(color: AppColor.white.withValues(alpha: 0.8)),
//               ),
//               AppSpacing.sizedBoxSm,
//               TextField(
//                 controller: _pinController,
//                 keyboardType: TextInputType.number,
//                 maxLength: 4,
//                 textAlign: TextAlign.center,
//                 style: TextStyles.body(context).copyWith(
//                   color: AppColor.white,
//                   fontSize: 24,
//                   fontWeight: FontWeight.bold,
//                   letterSpacing: 8,
//                 ),
//                 decoration: InputDecoration(
//                   counterText: '',
//                   filled: true,
//                   fillColor: Colors.white.withValues(alpha: 0.1),
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                     borderSide: BorderSide(
//                       color: Colors.white.withValues(alpha: 0.3),
//                       width: 1,
//                     ),
//                   ),
//                   enabledBorder: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                     borderSide: BorderSide(
//                       color: Colors.white.withValues(alpha: 0.3),
//                       width: 1,
//                     ),
//                   ),
//                   focusedBorder: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                     borderSide: BorderSide(color: AppColor.primary, width: 2),
//                   ),
//                   hintText: '0000',
//                   hintStyle: TextStyles.body(context).copyWith(
//                     color: Colors.white.withValues(alpha: 0.5),
//                     fontSize: 24,
//                     letterSpacing: 8,
//                   ),
//                 ),
//                 inputFormatters: [FilteringTextInputFormatter.digitsOnly],
//               ),
//             ],
//             AppSpacing.sizedBoxLg,
//
//             // Submit Button
//             SizedBox(
//               width: double.infinity,
//               child: ElevatedButton(
//                 onPressed: _isLoading ? null : _handleSubmit,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: AppColor.primary,
//                   padding: const EdgeInsets.symmetric(vertical: 16),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   disabledBackgroundColor: AppColor.primary.withValues(
//                     alpha: 0.6,
//                   ),
//                 ),
//                 child: _isLoading
//                     ? const SizedBox(
//                   height: 20,
//                   width: 20,
//                   child: CircularProgressIndicator(
//                     strokeWidth: 2,
//                     valueColor: AlwaysStoppedAnimation<Color>(
//                       Colors.white,
//                     ),
//                   ),
//                 )
//                     : AppText(
//                   _shouldLock ? 'Lock Room' : 'Unlock Room',
//                   style: TextStyles.body(context).copyWith(
//                     color: AppColor.white,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   void _handleSubmit() {
//     if (_shouldLock) {
//       final pin = _pinController.text.trim();
//       if (pin.length != 4) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('Please enter a 4-digit PIN'),
//             behavior: SnackBarBehavior.floating,
//           ),
//         );
//         return;
//       }
//       widget.onSubmit(true, pin);
//     } else {
//       widget.onSubmit(false, null);
//     }
//     Navigator.pop(context);
//   }
// }

import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/assets_const.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/settings/models/gift.dart';
import 'package:grandMastii/features/settings/providers/wallet_provider.dart';
import 'package:grandMastii/features/voice_party/models/room_member.dart';
import 'package:grandMastii/features/voice_party/providers/room_socket_provider.dart';
import 'package:grandMastii/shared/widgets/app_bar_back_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

enum GiftSendScope { wholeSeat, allRoom }

class SendGiftSheet extends ConsumerStatefulWidget {
  final Gift gift;

  const SendGiftSheet({super.key, required this.gift});

  @override
  ConsumerState<SendGiftSheet> createState() => _SendGiftSheetState();
}

class _SendGiftSheetState extends ConsumerState<SendGiftSheet> {
  final Map<int, bool> _sendingStates = {}; // Track sending state per user
  int? _selectedReceiverId; // Selected profile for "Whole seat"
  GiftSendScope _sendScope = GiftSendScope.wholeSeat;
  final Set<int> _selectedProfileIds = {}; // Select/deselect multiple profiles

  @override
  Widget build(BuildContext context) {
    final roomSocketState = ref.watch(roomSocketProvider);
    final roomState = roomSocketState.roomState;
    final currentUserId = roomState.currentUserId;
    final hostId = roomState.room?.hostId;

    // Members on mic/seat positions (excluding current user)
    final membersOnSeats = roomState
        .getMembersOnSeats()
        .where((m) => m.userId != currentUserId)
        .toList();

    // Get all active members (excluding current user)
    final activeMembers = roomState.members
        .where(
          (member) => member.leftAt == null && member.userId != currentUserId,
        )
        .toList();

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: AppColor.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: AppBarBackButton(
          btnBgColor: AppColor.white.withValues(alpha: .2),
        ),
      ),
      body: Container(
        padding: EdgeInsetsGeometry.only(
          top: kToolbarHeight,
          bottom: AppSpacing.bottomPad(context),
        ),
        width: ScreenSize.width,
        decoration: BoxDecoration(
          borderRadius: BorderRadiusGeometry.only(
            topRight: Radius.circular(15),
            topLeft: Radius.circular(15),
          ),
          gradient: LinearGradient(
            begin: AlignmentGeometry.topCenter,
            end: AlignmentGeometry.bottomCenter,
            colors: [
              AppColor.primary.withValues(alpha: .05),
              AppColor.white,
              AppColor.white,
            ],
          ),
        ),
        child: Column(
          children: [
            // Top row: mic users avatars + dropdown (Whole seat / All room)
            _buildTopRow(
              context,
              membersOnSeats: membersOnSeats,
              hostId: hostId,
            ),
            // Gift details section
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppSpacing.sizedBoxSm,
                // Gift animation/image
                CachedImage(
                  imageUrl: widget.gift.animation,
                  height: ScreenSize.width / 1.8,
                  fit: BoxFit.fitHeight,
                ),
                AppSpacing.sizedBoxLg,
                // Gift name and price
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: AppText(
                          widget.gift.name,
                          style: TextStyles.heading4(context),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            Graphics.diamondIcon,
                            width: AspectSize.scale(context, 25),
                          ),
                          AppSpacing.sizedBoxXs,
                          const SizedBox(width: 5),
                          AppText(
                            '${widget.gift.coinValue}',
                            style: TextStyles.heading4(context).copyWith(
                              color: const Color(0xFFFFD700),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                AppSpacing.sizedBoxLg,
                // Divider
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  height: 1,
                  color: Colors.grey.shade200,
                ),
                AppSpacing.sizedBoxMd,
                // Title for user list
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      AppText(
                        'Send to:',
                        style: TextStyles.heading4(
                          context,
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_sendScope == GiftSendScope.wholeSeat &&
                              _allSelectedIds.isNotEmpty) ...[
                            _buildSendToSelectedButton(context),
                            const SizedBox(width: 8),
                          ],
                          if (_sendScope == GiftSendScope.allRoom &&
                              hostId != null)
                            _buildSendToAllRoomButton(context),
                        ],
                      ),
                    ],
                  ),
                ),
                AppSpacing.sizedBoxSm,
              ],
            ),
            // User list with select/deselect
            Expanded(
              child: activeMembers.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: AppText(
                          'No other users in the room',
                          style: TextStyles.body(
                            context,
                          ).copyWith(color: Colors.grey),
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                      itemCount: activeMembers.length,
                      itemBuilder: (context, index) {
                        final member = activeMembers[index];
                        final isHost = roomState.room?.hostId == member.userId;
                        final isSending =
                            _sendingStates[member.userId] ?? false;
                        final isSelected =
                            _selectedProfileIds.contains(member.userId) ||
                            _selectedReceiverId == member.userId;
                        return _UserListItem(
                          member: member,
                          isHost: isHost,
                          isSending: isSending,
                          isSelected: isSelected,
                          sendScope: _sendScope,
                          onToggleSelect: () =>
                              _toggleProfileSelection(member.userId),
                          onSend: () =>
                              _sendGiftToUser(context, ref, member.userId),
                        );
                      },
                    ),
            ),
            // Bottom left: coin image + available balance
            _buildBottomBalance(context),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBalance(BuildContext context) {
    final wallet = ref.watch(walletProvider);
    final gold = wallet?.gold ?? 0;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        children: [
          Image.asset(
            Graphics.diamondIcon,
            width: AspectSize.scale(context, 22),
            height: AspectSize.scale(context, 22),
          ),
          const SizedBox(width: 6),
          AppText(
            '$gold',
            style: TextStyles.body1(
              context,
            ).copyWith(fontWeight: FontWeight.w600, color: AppColor.primary),
          ),
          const SizedBox(width: 4),
          AppText(
            'available',
            color: Colors.grey.shade600,
            // style: TextStyles.caption(
            //   context,
            // ).copyWith(color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildTopRow(
    BuildContext context, {
    required List<RoomMember> membersOnSeats,
    required int? hostId,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        children: [
          // Mic users profile images (horizontal scroll)
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final member in membersOnSeats) ...[
                    GestureDetector(
                      onTap: () => _toggleMicUserSelection(member.userId),
                      child: Container(
                        margin: const EdgeInsets.only(right: AppSpacing.sm),
                        child: Stack(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: _selectedReceiverId == member.userId
                                      ? AppColor.primary
                                      : Colors.grey.shade300,
                                  width: _selectedReceiverId == member.userId
                                      ? 3
                                      : 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.08),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: ClipOval(
                                child: CachedImage(
                                  imageUrl: member.avatarUrl ?? '',
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            if (_selectedReceiverId == member.userId)
                              Positioned(
                                right: 0,
                                bottom: 0,
                                child: Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: const BoxDecoration(
                                    color: AppColor.primary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.check,
                                    size: 12,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  if (membersOnSeats.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.xs,
                      ),
                      child: AppText(
                        'No one on mic',
                        style: TextStyles.caption(
                          context,
                        ).copyWith(color: Colors.grey),
                      ),
                    ),
                ],
              ),
            ),
          ),
          // Dropdown: Whole seat / All room
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColor.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<GiftSendScope>(
                value: _sendScope,
                isDense: true,
                icon: Icon(Icons.arrow_drop_down, color: AppColor.primary),
                items: const [
                  DropdownMenuItem(
                    value: GiftSendScope.wholeSeat,
                    child: Text('Whole seat'),
                  ),
                  DropdownMenuItem(
                    value: GiftSendScope.allRoom,
                    child: Text('All room'),
                  ),
                ],
                onChanged: (GiftSendScope? value) {
                  if (value != null) {
                    setState(() => _sendScope = value);
                  }
                },
              ),
            ),
          ),
        
        
        ],
      ),
    );
  }

  Widget _buildSendToAllRoomButton(BuildContext context) {
    final isSending = _sendingStates[-1] ?? false; // -1 = "all room" sent state
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isSending ? null : () => _sendGiftToAllRoom(context),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColor.primary.withValues(alpha: 0.9),
                AppColor.primary.withValues(alpha: 0.8),
              ],
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: isSending
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      CupertinoIcons.gift,
                      size: 14,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 6),
                    AppText(
                      'Send to all room',
                      style: TextStyles.caption(context).copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  void _toggleMicUserSelection(int userId) {
    setState(() {
      if (_selectedReceiverId == userId) {
        _selectedReceiverId = null;
      } else {
        _selectedReceiverId = userId;
      }
    });
  }

  void _toggleProfileSelection(int userId) {
    setState(() {
      if (_selectedProfileIds.contains(userId)) {
        _selectedProfileIds.remove(userId);
        if (_selectedReceiverId == userId) _selectedReceiverId = null;
      } else {
        _selectedProfileIds.add(userId);
        _selectedReceiverId = userId;
      }
    });
  }

  /// All selected user ids (from list + mic row)
  Set<int> get _allSelectedIds {
    final ids = Set<int>.from(_selectedProfileIds);
    if (_selectedReceiverId != null) ids.add(_selectedReceiverId!);
    return ids;
  }

  Widget _buildSendToSelectedButton(BuildContext context) {
    final count = _allSelectedIds.length;
    if (count == 0) return const SizedBox.shrink();
    final totalCost = widget.gift.coinValue * count;
    final isSending = _sendingStates[-2] ?? false; // -2 = "send to selected"
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isSending ? null : () => _sendGiftToSelected(context),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColor.primary.withValues(alpha: 0.9),
                AppColor.primary.withValues(alpha: 0.8),
              ],
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: isSending
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      CupertinoIcons.gift,
                      size: 14,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 6),
                    AppText(
                      'Send to $count (${totalCost} gold)',
                      style: TextStyles.caption(context).copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Future<void> _sendGiftToSelected(BuildContext context) async {
    final receiverIds = _allSelectedIds.toList();
    if (receiverIds.isEmpty) return;

    final user = ref.read(localUserProvider).value;
    if (user == null) {
      showErrorMessage(context, 'Please login to send a gift.');
      return;
    }
    final wallet = ref.read(walletProvider);
    final currentGold = wallet?.gold ?? 0;
    final totalCost = widget.gift.coinValue * receiverIds.length;
    if (currentGold < totalCost) {
      showErrorMessage(
        context,
        'Insufficient gold! You need $totalCost gold (${widget.gift.coinValue} × ${receiverIds.length} users) but you have $currentGold.',
      );
      return;
    }

    setState(() => _sendingStates[-2] = true);
    try {
      final success = await ref
          .read(roomSocketProvider.notifier)
          .sendGift(
            giftId: widget.gift.id,
            receiverIds: receiverIds,
            categoryId: widget.gift.categoryId,
          );
      if (context.mounted) {
        if (success) {
          final ok = await ref
              .read(walletControllerProvider.notifier)
              .deductGold(user.id, totalCost);
          if (!ok) {
            showErrorMessage(context, 'Coins deduct nahi hue. Try again.');
            return;
          }
          context.pop();
          // showSuccessMessage(
          //   context,
          //   receiverIds.length > 1
          //       ? 'Gift sent to ${receiverIds.length} users!'
          //       : 'Gift sent successfully!',
          // );
        } else {
          final errorMessage = ref.read(roomSocketProvider).errorMessage;
          showErrorMessage(
            context,
            errorMessage ?? 'Failed to send gift. Please try again.',
          );
        }
      }
    } finally {
      if (mounted) setState(() => _sendingStates[-2] = false);
    }
  }

  Future<void> _sendGiftToAllRoom(BuildContext context) async {
    final roomState = ref.read(roomSocketProvider).roomState;
    final hostId = roomState.room?.hostId;
    if (hostId == null) return;

    final user = ref.read(localUserProvider).value;
    if (user == null) {
      showErrorMessage(context, 'Please login to send a gift.');
      return;
    }
    final wallet = ref.read(walletProvider);
    final currentGold = wallet?.gold ?? 0;
    if (currentGold < widget.gift.coinValue) {
      showErrorMessage(
        context,
        'Insufficient gold! You need ${widget.gift.coinValue} gold but you have $currentGold. Please purchase gold first.',
      );
      return;
    }

    setState(() => _sendingStates[-1] = true);
    try {
      final success = await ref
          .read(roomSocketProvider.notifier)
          .sendGift(
            giftId: widget.gift.id,
            receiverIds: [hostId], // Send to room (host = room gift)
            categoryId: widget.gift.categoryId,
          );
      if (context.mounted) {
        if (success) {
          final ok = await ref
              .read(walletControllerProvider.notifier)
              .deductGold(user.id, widget.gift.coinValue);
          if (!ok) {
            showErrorMessage(context, 'Coins deduct nahi hue. Try again.');
            return;
          }
          context.pop();
          // showSuccessMessage(context, 'Gift sent to the room!');
        } else {
          final errorMessage = ref.read(roomSocketProvider).errorMessage;
          showErrorMessage(
            context,
            errorMessage ?? 'Failed to send gift. Please try again.',
          );
        }
      }
    } finally {
      if (mounted) setState(() => _sendingStates[-1] = false);
    }
  }

  Future<void> _sendGiftToUser(
    BuildContext context,
    WidgetRef ref,
    int receiverId,
  ) async {
    final user = ref.read(localUserProvider).value;
    if (user == null) {
      showErrorMessage(context, 'Please login to send a gift.');
      return;
    }
    final wallet = ref.read(walletProvider);
    final currentGold = wallet?.gold ?? 0;
    if (currentGold < widget.gift.coinValue) {
      showErrorMessage(
        context,
        'Insufficient gold! You need ${widget.gift.coinValue} gold but you have $currentGold. Please purchase gold first.',
      );
      return;
    }

    setState(() => _sendingStates[receiverId] = true);
    try {
      final roomSocketController = ref.read(roomSocketProvider.notifier);
      final success = await roomSocketController.sendGift(
        giftId: widget.gift.id,
        receiverIds: [receiverId],
        categoryId: widget.gift.categoryId,
      );

      if (context.mounted) {
        if (success) {
          final ok = await ref
              .read(walletControllerProvider.notifier)
              .deductGold(user.id, widget.gift.coinValue);
          if (!ok) {
            showErrorMessage(context, 'Coins deduct nahi hue. Try again.');
            return;
          }
          context.pop(); // Close gift sheet
          // showSuccessMessage(context, 'Gift sent successfully!');
        } else {
          final errorMessage = ref.read(roomSocketProvider).errorMessage;
          showErrorMessage(
            context,
            errorMessage ?? 'Failed to send gift. Please try again.',
          );
        }
      }
    } finally {
      if (mounted) {
        setState(() => _sendingStates[receiverId] = false);
      }
    }
  }
}

class _UserListItem extends StatelessWidget {
  final RoomMember member;
  final bool isHost;
  final bool isSending;
  final bool isSelected;
  final GiftSendScope sendScope;
  final VoidCallback onToggleSelect;
  final VoidCallback onSend;

  const _UserListItem({
    required this.member,
    required this.isHost,
    required this.isSending,
    required this.isSelected,
    required this.sendScope,
    required this.onToggleSelect,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.sm,
        horizontal: AppSpacing.sm,
      ),
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      decoration: BoxDecoration(
        color: isSelected
            ? AppColor.primary.withValues(alpha: 0.08)
            : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected
              ? AppColor.primary.withValues(alpha: 0.5)
              : Colors.grey.shade200,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          // Select / deselect (checkbox)
          GestureDetector(
            onTap: onToggleSelect,
            child: Container(
              width: 28,
              height: 28,
              margin: const EdgeInsets.only(right: AppSpacing.sm),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppColor.primary : Colors.transparent,
                border: Border.all(
                  color: isSelected ? AppColor.primary : Colors.grey.shade400,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check, size: 16, color: Colors.white)
                  : null,
            ),
          ),
          // Avatar
          Stack(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColor.primary.withValues(alpha: 0.3),
                    width: 2,
                  ),
                ),
                child: ClipOval(
                  child: CachedImage(
                    imageUrl: member.avatarUrl ?? '',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              if (isHost)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: AppColor.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: Icon(Icons.star, size: 12, color: Colors.white),
                  ),
                ),
            ],
          ),
          AppSpacing.sizedBoxMd,
          // Name and role
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AppText(
                      member.name,
                      style: TextStyles.body1(
                        context,
                      ).copyWith(fontWeight: FontWeight.w600),
                    ),
                    if (isHost) ...[
                      AppSpacing.sizedBoxXs,
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColor.primary.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: AppText(
                          'Host',
                          style: TextStyles.caption(context).copyWith(
                            color: AppColor.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (member.micPosition != null)
                  AppText(
                    'Seat ${member.micPosition}',
                    style: TextStyles.caption(
                      context,
                    ).copyWith(color: Colors.grey),
                  )
                else
                  AppText(
                    'Listener',
                    style: TextStyles.caption(
                      context,
                    ).copyWith(color: Colors.grey),
                  ),
              ],
            ),
          ),
          // Send button
          Container(
            width: 80,
            height: 36,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColor.activeBlue.withValues(alpha: 0.9),
                  AppColor.activeBlue.withValues(alpha: 0.8),
                ],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: isSending ? null : onSend,
                borderRadius: BorderRadius.circular(18),
                child: Center(
                  child: isSending
                      ? SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              CupertinoIcons.gift,
                              size: 14,
                              color: Colors.white,
                            ),
                            AppSpacing.sizedBoxXs,
                            AppText(
                              'Send',
                              style: TextStyles.caption(context).copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

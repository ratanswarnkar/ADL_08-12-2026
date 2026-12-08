import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/api/api_client.dart';
import '../../../../core/utils/color_const.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text.dart';
import '../../../../shared/widgets/cached_image.dart';
import '../../../generated/assets.dart';
import '../../profile/providers/local_user_provider.dart';
import '../../room_gifts/models/room_gift.dart';
import '../../room_gifts/models/room_gift_category.dart';
import '../../room_gifts/models/room_gift_state.dart';
import '../../room_gifts/providers/room_gift_provider.dart';
import '../../settings/providers/wallet_provider.dart';
import '../../settings/providers/wallet_state.dart';
import '../../voice_party/providers/lucky_gift_animation_provider.dart';
import '../providers/live_chat_provider.dart';
import '../providers/live_stream_provider.dart';

class LiveGiftSheet extends ConsumerStatefulWidget {
  final int liveId;
  final String? hostName; // 🔥 Added
  final String? hostImage; // 🔥 Added

  const LiveGiftSheet({
    super.key,
    required this.liveId,
    this.hostName,
    this.hostImage,
  });

  @override
  ConsumerState<LiveGiftSheet> createState() => _LiveGiftSheetState();
}

class _LiveGiftSheetState extends ConsumerState<LiveGiftSheet> {
  final Set<int> _selectedReceiverIds = {};
  RoomGift? _selectedGift;
  RoomGiftCategory? _selectedCategory;
  bool _hasAutoSelected = false;

  @override
  void initState() {
    super.initState();
    // 🔥 Host ko default select karein
    _selectedReceiverIds.add(widget.liveId);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(roomGiftControllerProvider.notifier).loadRoomGiftData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final liveUsers = ref.watch(liveStreamProvider.notifier).currentLiveUsers;
    final roomGiftState = ref.watch(roomGiftControllerProvider);
    final user = ref.watch(localUserProvider).value;

    if (roomGiftState.status == RoomGiftStatus.loaded &&
        !_hasAutoSelected &&
        roomGiftState.categories.isNotEmpty) {
      _hasAutoSelected = true;
      _selectedCategory = roomGiftState.categories.first;
    }

    if (user != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(walletControllerProvider.notifier).refreshFromLocal(user.id);
      });
    }

    return Container(
      // 🔥 Height Fix for Half Screen
      height: MediaQuery.of(context).size.height * 0.55,
      decoration: const BoxDecoration(
        color: Color(0xFF121212), // Dark theme for gifts
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // ── TOP ROW: TARGET USER (Host) ──
          _buildHostSelectionRow(liveUsers),

          const Divider(color: Colors.white10, height: 1),

          // ── CATEGORIES ──
          _buildCategories(roomGiftState),

          // ── GIFTS GRID ──
          Expanded(child: _buildGiftsGrid(roomGiftState)),

          // ── BOTTOM BAR ──
          _buildBottomBar(user),
        ],
      ),
    );
  }

  Widget _buildHostSelectionRow(List<Map<String, dynamic>> liveUsers) {
    // 🔥 Sirf Host ko dikhane ke liye
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      child: Row(
        children: [
          const AppText("Sent to: ", color: Colors.white70, fontSize: 14),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColor.primary.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColor.primary, width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 12,
                  backgroundImage:
                      (widget.hostImage != null && widget.hostImage!.isNotEmpty)
                      ? NetworkImage(widget.hostImage!)
                      : AssetImage(Assets.assets.icons.gender.male.path)
                            as ImageProvider,
                ),
                const SizedBox(width: 8),
                AppText(
                  widget.hostName ?? "Host",
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.check_circle,
                  color: AppColor.primary,
                  size: 14,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategories(RoomGiftState state) {
    return Container(
      height: 45,
      margin: const EdgeInsets.symmetric(vertical: 5),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: state.categories.length,
        itemBuilder: (context, index) {
          final cat = state.categories[index];
          final isSel = _selectedCategory?.id == cat.id;
          return GestureDetector(
            onTap: () => setState(() => _selectedCategory = cat),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 10),
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                color: isSel ? AppColor.primary : Colors.white10,
                borderRadius: BorderRadius.circular(25),
              ),
              child: Center(
                child: AppText(
                  cat.name,
                  color: isSel ? Colors.black : Colors.white70,
                  fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildGiftsGrid(RoomGiftState state) {
    if (_selectedCategory == null) return const SizedBox.shrink();

    final gifts = state.gifts
        .where((g) => g.categoryId == _selectedCategory!.id)
        .toList();

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemCount: gifts.length,
      itemBuilder: (context, index) {
        final gift = gifts[index];
        final isSel = _selectedGift?.id == gift.id;
        return GestureDetector(
          onTap: () => setState(() => _selectedGift = gift),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              border: Border.all(
                color: isSel ? AppColor.primary : Colors.transparent,
                width: 2,
              ),
              borderRadius: BorderRadius.circular(15),
              color: isSel
                  ? AppColor.primary.withOpacity(0.1)
                  : Colors.white.withOpacity(0.05),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CachedImage(imageUrl: gift.thumbnailImage, height: 45),
                const SizedBox(height: 4),
                AppText(
                  gift.name,
                  fontSize: 10,
                  color: Colors.white,
                  maxLines: 1,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      Assets.assets.icons.profile.goldCoin.path,
                      height: 10,
                    ), // Wallet gold icon
                    const SizedBox(width: 4),
                    AppText(
                      "${gift.coinValue}",
                      fontSize: 10,
                      color: Colors.amber,
                      fontWeight: FontWeight.bold,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ... (Gifts grid ke baad yahan se paste karein)

  Widget _buildBottomBar(dynamic user) {
    // Wallet balance ko watch karein
    final wallet = ref.watch(walletProvider);
    final int currentGold = wallet?.gold ?? 0;

    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        15,
        20,
        MediaQuery.of(context).padding.bottom + 15,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A1A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Image.asset(
                Assets.assets.icons.profile.goldCoin.path,
                height: 20,
              ),
              const SizedBox(width: 8),
              AppText(
                "$currentGold",
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
              const Icon(Icons.chevron_right, color: Colors.white54, size: 18),
            ],
          ),
          AppButton(
            width: 110,
            height: 44,
            text: "Send",
            color: AppColor.primary,
            // 🔥 Ye condition check karti hai ki gift select hua hai ya nahi
            isEnabled: _selectedGift != null && _selectedReceiverIds.isNotEmpty,
            onPressed: _sendGift,
          ),
        ],
      ),
    );
  }

  Future<void> _sendGift() async {
    if (_selectedGift == null || _selectedReceiverIds.isEmpty) return;

    final user = ref.read(localUserProvider).value;
    if (user == null) return;

    final wallet = ref.read(walletProvider);
    final int currentGold = wallet?.gold ?? 0;
    final int totalCost =
        _selectedGift!.coinValue * _selectedReceiverIds.length;

    // Check Balance
    if (currentGold < totalCost) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Insufficient balance! You need $totalCost coins."),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    // Deduct Gold and Emit
    final ok = await ref
        .read(walletControllerProvider.notifier)
        .deductGold(user.id, totalCost);

    if (ok) {
      try {
        await ApiClient.instance.connectSocket();

        for (final _ in _selectedReceiverIds) {
          ApiClient.instance.emitLiveGift(
            liveId: widget.liveId,
            senderId: user.id,
            giftId: _selectedGift!.id,
          );
        }

        // PK scores only via [pk:gift_live] from the in-frame gift button, not this sheet.

        // Live Chat mein message bhejein
        ref
            .read(liveChatProvider.notifier)
            .sendMessage(
              userId: user.id.toString(),
              liveId: widget.liveId.toString(),
              message: "${_selectedGift!.name} Sent",
              userName: user.name ?? 'User',
              userImage: user.avatarUrl,
              type: 'gift',
            );

        // Animation Trigger
        // lib/features/party/widgets/live_gift_seat.dart andar _sendGift method:

        // ... socket emit ke baad ...
        ref
            .read(luckyGiftAnimationProvider.notifier)
            .setAnimation(
              LuckyGiftAnimationData(
                giftImageUrl: _selectedGift!.animation.isNotEmpty
                    ? _selectedGift!.animation
                    : _selectedGift!.thumbnailImage,
                receiverIds: [], // Empty list for room center
                count: 1,
                toRoomCenter: true, // 🔥 Dono side true hona chahiye
              ),
            );
        // ref
        //     .read(luckyGiftAnimationProvider.notifier)
        //     .setAnimation(
        //       LuckyGiftAnimationData(
        //         giftImageUrl: _selectedGift!.animation.isNotEmpty
        //             ? _selectedGift!.animation
        //             : _selectedGift!.thumbnailImage,
        //         receiverIds: _selectedReceiverIds.toList(),
        //         count: 1,
        //         toRoomCenter: !_selectedGift!.isLucky,
        //       ),
        //     );

        if (mounted) Navigator.pop(context);
      } catch (e) {
        debugPrint("❌ Gift Socket Error: $e");
      }
    }
  }
} // Class closing

// Widget _buildBottomBar(dynamic user) {
//   final wallet = ref.watch(walletProvider);
//   final int currentGold = wallet?.gold ?? 0;
//
//   return Container(
//     padding: EdgeInsets.fromLTRB(
//       20,
//       15,
//       20,
//       MediaQuery.of(context).padding.bottom + 15,
//     ),
//     decoration: const BoxDecoration(
//       color: Color(0xFF1A1A1A),
//       borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//     ),
//     child: Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Row(
//           children: [
//             Image.asset(Assets.profileGoldCoin, height: 20),
//             const SizedBox(width: 8),
//             AppText(
//               "$currentGold",
//               color: Colors.white,
//               fontWeight: FontWeight.bold,
//               fontSize: 16,
//             ),
//             const Icon(Icons.chevron_right, color: Colors.white54, size: 18),
//           ],
//         ),
//         AppButton(
//           width: 110,
//           height: 44,
//           text: "Send",
//           color: AppColor.primary,
//           isEnabled: _selectedGift != null && _selectedReceiverIds.isNotEmpty,
//           onPressed: _sendGift,
//         ),
//       ],
//     ),
//   );
// }
//
// Future<void> _sendGift() async {
//   if (_selectedGift == null || _selectedReceiverIds.isEmpty) return;
//
//   final user = ref.read(localUserProvider).value;
//   if (user == null) return;
//
//   final wallet = ref.read(walletProvider);
//   final int currentGold = wallet?.gold ?? 0;
//   final int totalCost =
//       _selectedGift!.coinValue * _selectedReceiverIds.length;
//
//   if (currentGold < totalCost) {
//     if (mounted) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text("Insufficient balance! You need $totalCost coins."),
//           backgroundColor: Colors.red,
//         ),
//       );
//     }
//     return;
//   }
//
//   final ok = await ref
//       .read(walletControllerProvider.notifier)
//       .deductGold(user.id, totalCost);
//
//   if (ok) {
//     try {
//       await ApiClient.instance.connectSocket();
//
//       for (var receiverId in _selectedReceiverIds) {
//         ApiClient.instance.emitLiveGift(
//           liveId: widget.liveId,
//           senderId: user.id,
//           giftId: _selectedGift!.id,
//         );
//       }
//
//       ref
//           .read(liveChatProvider.notifier)
//           .sendMessage(
//             userId: user.id.toString(),
//             liveId: widget.liveId.toString(),
//             message: "${_selectedGift!.name} Sent",
//             userName: user.name ?? 'User',
//             userImage: user.avatarUrl,
//             type: 'gift',
//           );
//
//       ref
//           .read(luckyGiftAnimationProvider.notifier)
//           .setAnimation(
//             LuckyGiftAnimationData(
//               giftImageUrl: _selectedGift!.animation.isNotEmpty
//                   ? _selectedGift!.animation
//                   : _selectedGift!.thumbnailImage,
//               receiverIds: _selectedReceiverIds.toList(),
//               count: 1,
//               toRoomCenter: !_selectedGift!.isLucky,
//             ),
//           );
//
//       if (mounted) Navigator.pop(context);
//     } catch (e) {
//       debugPrint("❌ Gift Error: $e");
//     }
//   }
// }

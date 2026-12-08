import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/voice_party/providers/room_socket_provider.dart';
import 'package:grandMastii/shared/widgets/confirmation_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/app_text_styles.dart';
import '../../chat/view/chat_tab.dart';

class LeftVerticalActions extends ConsumerWidget {
  const LeftVerticalActions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final giftBox =
        'https://cdn3d.iconscout.com/3d/premium/thumb/gift-box-3d-icon-png-download-3286985.png';
    final movieSofa =
        'https://media.istockphoto.com/id/947133550/vector/couch-icon-furniture-icon-vector.jpg?s=612x612&w=0&k=20&c=EZMI4k3fLnxUU6r0kV2C4PqBf03PFshDGGk8ABr6HyE=';
    final messageIcon =
        'https://thumbs.dreamstime.com/b/d-chat-bubble-typing-icon-modern-render-blue-speech-isolated-white-background-soft-shadow-inside-smaller-contains-393900330.jpg';
    final kingHome =
        'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTmh23sKATbBapngG-T6TmUkaAgVF7RCbL27A&s';
    final slotMachine3d =
        'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcR7ot-CVTmXshGn_IsGEzkgBZvoLFEMCNIYSg&s';

    final roomState = ref.watch(roomSocketProvider);

    return Padding(
      padding: EdgeInsets.only(right: AppSpacing.md),
      child: SingleChildScrollView(
        child: Column(
          children: [
            // actionImage(
            //   context,
            //   slotMachine3d,
            //   onTap: () => _showSlotMachine(context),
            // ),
            // AppSpacing.sizedBoxLg,
            // actionImage(context, kingHome, onTap: () => _showKingHome(context)),
            // AppSpacing.sizedBoxLg,
            _buildMusicButton(context, roomState.currentRoomId),
            AppSpacing.sizedBoxLg,
            // Video button - new addition
            _buildVideoButton(context, roomState.currentRoomId),
            AppSpacing.sizedBoxLg,
            actionImage(
              context,
              messageIcon,
              onTap: () => _showMessage(context),
            ),
            AppSpacing.sizedBoxLg,
            actionImage(context, giftBox, onTap: () => _showGiftBox(context)),
            AppSpacing.sizedBoxLg,
            // Music button - new addition
            Consumer(
              builder: (context, ref, child) {
                return actionImage(
                  context,
                  movieSofa,
                  onTap: () => _showMovieSofa(context, ref),
                );
              },
            ),
            AppSpacing.sizedBoxLg,
          ],
        ),
      ),
    );
  }

  Widget actionImage(
    BuildContext context,
    String path, {
    bool isAsset = false,
    VoidCallback? onTap,
  }) {
    final iconSize = AspectSize.scale(context, 50);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: iconSize,
        height: iconSize,
        decoration: BoxDecoration(
          color: Colors.black,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .8),
              offset: const Offset(0, 1),
              blurRadius: 3,
            ),
          ],
          borderRadius: BorderRadius.circular(10),
          image: DecorationImage(
            image: isAsset ? AssetImage(path) : NetworkImage(path),
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }

  Widget _buildMusicButton(BuildContext context, int? roomId) {
    final iconSize = AspectSize.scale(context, 50);
    return Consumer(
      builder: (context, ref, child) => GestureDetector(
        onTap: roomId != null
            ? () => _openMusicList(context, roomId, ref)
            : null,
        child: Container(
          width: iconSize,
          height: iconSize,
          decoration: BoxDecoration(
            color: AppColor.primary,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .8),
                offset: const Offset(0, 1),
                blurRadius: 3,
              ),
            ],
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.music_note, color: Colors.white, size: 28),
        ),
      ),
    );
  }

  Widget _buildVideoButton(BuildContext context, int? roomId) {
    final iconSize = AspectSize.scale(context, 50);
    return Consumer(
      builder: (context, ref, child) {
        return GestureDetector(
          onTap: roomId != null
              ? () => _openVideoList(context, roomId, ref)
              : null,
          child: Container(
            width: iconSize,
            height: iconSize,
            decoration: BoxDecoration(
              color: Colors.red, // YouTube red color for video button
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .8),
                  offset: const Offset(0, 1),
                  blurRadius: 3,
                ),
              ],
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.video_library,
              color: Colors.white,
              size: 28,
            ),
          ),
        );
      },
    );
  }

  void _openMusicList(BuildContext context, int roomId, WidgetRef ref) {
    final roomState = ref.read(roomSocketProvider);
    final roomType = roomState.roomState.room?.roomTopicId ?? 'chat';

    // Only allow access to music list for audio rooms (Talent room type = 2)
    if (roomType == 'music') {
      context.push('/voice-party/music', extra: {'roomId': roomId});
    } else {
      // Show a message or handle the case where room type is not audio
      context.showIOSInfoDialog(
        title: 'Info',
        message: 'Music feature is only available in audio rooms.',
        onConfirm: context.pop,
        confirmText: 'Ok',
      );
    }
  }

  void _openVideoList(BuildContext context, int roomId, WidgetRef ref) {
    final roomState = ref.read(roomSocketProvider);
    final roomType = roomState.roomState.room?.roomType ?? 1;
    if (roomType == 3) {
      context.push('/voice-party/video', extra: {'roomId': roomId});
    } else {
      // Show a message or handle the case where room type is not video
      context.showIOSInfoDialog(
        title: 'Info',
        message: 'Video feature is only available in video rooms.',
        onConfirm: context.pop,
        confirmText: 'Ok',
      );
    }
  }

  // Placeholder methods for existing actions
  void _showSlotMachine(BuildContext context) {
    // TODO: Implement slot machine functionality
  }

  void _showKingHome(BuildContext context) {
    // TODO: Implement king home functionality
  }

  void _showMessage(BuildContext context) {
    showModalBottomSheet(
      isScrollControlled: true,
      backgroundColor: AppColor.white,
      context: context,
      builder: (_) {
        return ChatsTab();
      },
    );
    // TODO: Implement message functionality
  }

  void _showGiftBox(BuildContext context) {
    // TODO: Implement gift box functionality
  }

  void _showMovieSofa(BuildContext context, WidgetRef ref) {
    final roomSocketController = ref.read(roomSocketProvider.notifier);
    final roomState = ref.read(roomSocketProvider).roomState;
    final nextPosition = roomState.getNextAvailablePosition();
    if (nextPosition != null) {
      roomSocketController.sitOnPosition(nextPosition);
    } else {
      context.showIOSInfoDialog(
        title: 'Info',
        message:
            'You are looking for a seat, but all seats are occupied. please try again later.',
        onConfirm: context.pop,
        confirmText: 'Ok',
      );
    }
  }
}

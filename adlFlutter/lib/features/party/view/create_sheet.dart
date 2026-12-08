

import 'package:grandMastii/core/localization/localization.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/features/party/repository/party_repository.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/settings/providers/config_provider.dart';
import 'package:grandMastii/features/voice_party/models/room.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/back_ground_theme.dart';
import '../../../core/utils/color_const.dart';

class CreateOptionSheet extends ConsumerStatefulWidget {
  const CreateOptionSheet({super.key, this.currentRoom});

  final Room? currentRoom;

  @override
  ConsumerState<CreateOptionSheet> createState() => _CreateOptionSheetState();
}

class _CreateOptionSheetState extends ConsumerState<CreateOptionSheet> {
  late String _selectedTopic;
  late int _selectedRoomType;

  @override
  void initState() {
    super.initState();
    _selectedTopic = widget.currentRoom?.roomTopicId ?? 'chat';
    _selectedRoomType = widget.currentRoom?.roomType ?? 1;
  }

  @override
  void didUpdateWidget(CreateOptionSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Update local state when room data changes (e.g., from socket updates)
    if (widget.currentRoom?.roomTopicId != oldWidget.currentRoom?.roomTopicId) {
      _selectedTopic = widget.currentRoom?.roomTopicId ?? 'chat';
    }
    if (widget.currentRoom?.roomType != oldWidget.currentRoom?.roomType) {
      _selectedRoomType = widget.currentRoom?.roomType ?? 1;
    }
  }

  bool get _hasChanges {
    if (widget.currentRoom == null) return false;
    return _selectedTopic != widget.currentRoom!.roomTopicId ||
        _selectedRoomType != widget.currentRoom!.roomType;
  }

  Future<void> _updateRoom() async {
    if (widget.currentRoom == null) return;

    final localUser = await ref.read(localUserProvider.future);
    if (localUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User not found')),
      );
      return;
    }

    try {
      final repository = PartyRepository();
      final response = await repository.updateRoom(
        roomId: widget.currentRoom!.id,
        userId: localUser.id,
        title: widget.currentRoom!.title,
        themeId: widget.currentRoom!.themeId,
        topicId: _selectedTopic,
        roomTypeId: _selectedRoomType,
        roomImg: widget.currentRoom!.roomAvatarImg,
      );

      if (response.isSuccess) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Room updated successfully')),
          );
          // Don't pop immediately - wait for socket update to reflect changes
          Future.delayed(const Duration(milliseconds: 500), () {
            if (mounted) {
              context.pop();
            }
          });
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to update room: ${response.error?.message ?? 'Unknown error'}')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating room: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppImageBackground(
      child: Container(
        width: ScreenSize.width,
        padding: EdgeInsets.only(
          top: AppSpacing.lg,
          left: AppSpacing.lg,
          right: AppSpacing.lg,
          bottom: AppSpacing.bottomPad(context),
        ),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.4),
        ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppText(
                'Change Room type',
                style: TextStyles.heading3(
                  context,
                ).copyWith(color: Colors.white),
              ),
              // AppText(
              //   TranslationKeys.partyCreate.tr(ref),
              //   style: TextStyles.heading3(context)
              //       .copyWith(color: Colors.black),
              // ),
              GestureDetector(
                onTap: () => context.pop(),
                child: AppText(
                  TranslationKeys.partyCancel.tr(ref),
                  style: TextStyles.viewAllBtn(
                    context,
                  ).copyWith(color: Colors.grey),
                ),
              ),
            ],
          ),
          AppSpacing.sizedBoxLg,
          _RoomTypeGrid(
            currentRoomType: _selectedRoomType,
            onRoomTypeSelected: (roomTypeId) {
              setState(() {
                _selectedRoomType = roomTypeId;
              });
            },
          ),
          AppSpacing.sizedBoxLg,
          AppText(
            'Change Room topic',
            style: TextStyles.heading3(context).copyWith(color: Colors.white),
          ),
          AppSpacing.sizedBoxMd,
          Row(
            children: [
              _topicChip(
                icon: Icons.chat,
                label: TranslationKeys.partyChat.tr(ref),
                topicId: 'chat',
              ),
              AppSpacing.sizedBoxSm,
              _topicChip(
                icon: Icons.people,
                label: TranslationKeys.partyFriend.tr(ref),
                topicId: 'friend',
              ),
              AppSpacing.sizedBoxSm,
              _topicChip(
                icon: Icons.music_note,
                label: TranslationKeys.partyMusic.tr(ref),
                topicId: 'music',
              ),
            ],
          ),
          if (_hasChanges) ...[
            AppSpacing.sizedBoxLg,
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _updateRoom,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.primary,
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: AppText(
                      'Update Room',
                      style: TextStyles.heading4(context).copyWith(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ],
          SizedBox(height: ScreenSize.height / 12),
        ],
      ),
    ),
    );
  }

  Widget _topicChip({
    required IconData icon,
    required String label,
    required String topicId,
  }) {
    final isSelected = _selectedTopic == topicId;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTopic = topicId;
        });
      },
      child: Container(
        decoration: BoxDecoration(
          color: isSelected ? AppColor.primary : AppColor.white,
          borderRadius: BorderRadius.circular(30),
        ),
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : Colors.black,
              size: AspectSize.scale(context, 18),
            ),
            AppSpacing.sizedBoxXs,
            AppText(
              label,
              style: TextStyles.viewAllBtn(
                context,
              ).copyWith(color: isSelected ? Colors.white : Colors.black),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoomTypeGrid extends ConsumerWidget {
  const _RoomTypeGrid({this.currentRoomType, this.onRoomTypeSelected});

  final int? currentRoomType;
  final Function(int)? onRoomTypeSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roomTypes = ref.watch(roomTypesProvider);
    final gradients = [
      [const Color(0xffFFB74D), const Color(0xffFFA726)],
      [const Color(0xffBA68C8), const Color(0xffAB47BC)],
      [const Color(0xff64B5F6), const Color(0xff42A5F5)],
    ];

    return Wrap(
      alignment: WrapAlignment.start,
      runSpacing: AppSpacing.md,
      spacing: AppSpacing.md,
      children: List.generate(roomTypes.length, (index) {
        final roomType = roomTypes[index];
        final gradient = gradients[index % gradients.length];
        return _contentTile(
          label: roomType.name,
          context: context,
          gradient: gradient,
          onTap: () {
            onRoomTypeSelected?.call(roomType.id);
          },
          isSelected: roomType.id == currentRoomType,
        );
      }),
    );
  }

  Widget _contentTile({
    required String label,
    required BuildContext context,
    required List<Color> gradient,
    required VoidCallback? onTap,
    bool isSelected = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: ScreenSize.width / 4.2,
        height: ScreenSize.width / 6,
        alignment: AlignmentGeometry.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: isSelected ? Border.all(color: AppColor.primary, width: 2) : null,
          gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: AppText(
          label,
          style: TextStyles.heading4(context).copyWith(color: AppColor.white),
        ),
      ),
    );
  }

}
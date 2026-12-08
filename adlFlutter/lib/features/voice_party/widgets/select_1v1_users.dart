import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/app_messaging.dart';
import '../../../core/utils/app_sizing.dart';
import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/color_const.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text.dart';
import '../../../shared/widgets/cached_image.dart';
import '../models/room_member.dart';
import '../providers/room_socket_provider.dart';

class Select1v1UsersWidget extends ConsumerStatefulWidget {
  const Select1v1UsersWidget({super.key});

  @override
  ConsumerState<Select1v1UsersWidget> createState() =>
      _Select1v1UsersWidgetState();
}

class _Select1v1UsersWidgetState extends ConsumerState<Select1v1UsersWidget> {
  RoomMember? _userA;
  RoomMember? _userB;
  bool _isRequesting = false;

  void _toggleMember(RoomMember member) {
    setState(() {
      if (_userA?.userId == member.userId) {
        _userA = _userB;
        _userB = null;
      } else if (_userB?.userId == member.userId) {
        _userB = null;
      } else if (_userA == null) {
        _userA = member;
      } else if (_userB == null) {
        _userB = member;
      } else {
        _userA = member;
        _userB = null;
      }
    });
  }

  bool _isSelected(RoomMember m) =>
      _userA?.userId == m.userId || _userB?.userId == m.userId;

  Future<void> _startPk() async {
    if (_userA == null || _userB == null) {
      showInfoMessage(context, 'Select two users for 1v1 PK');
      return;
    }
    final duration = ref.read(pendingPk1v1DurationProvider);
    final durationMinutes = duration ?? 5;
    setState(() => _isRequesting = true);
    try {
      final res = await ref
          .read(roomSocketProvider.notifier)
          .requestPk1v1(
            userA: _userA!.userId,
            userB: _userB!.userId,
            durationMinutes: durationMinutes,
          );
      if (!mounted) return;
      if (res != null && (res['status'] == true || res['success'] == true)) {
        ref.read(pendingPk1v1DurationProvider.notifier).state = null;
        context.pop();
        context.pop();
        showSuccessMessage(context, 'PK invitation sent');
      } else {
        final msg = res?['message'] as String? ?? 'Failed to send PK request';
        showErrorMessage(context, msg);
      }
    } finally {
      if (mounted) setState(() => _isRequesting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final duration = ref.watch(pendingPk1v1DurationProvider);
    final durationMinutes = duration ?? 5;

    return Scaffold(
      extendBody: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        shape: const OutlineInputBorder(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(15),
            topRight: Radius.circular(15),
          ),
          borderSide: BorderSide.none,
        ),
        leading: IconButton(
          onPressed: _isRequesting ? null : () => context.pop(),
          icon: Icon(CupertinoIcons.back, color: AppColor.white),
        ),
        title: AppText(
          '1V1 Invitation',
          color: AppColor.white,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      body: Container(
        width: ScreenSize.width,
        height: ScreenSize.height,
        color: AppColor.white,
        padding: EdgeInsets.only(
          left: AppSpacing.md,
          right: AppSpacing.md,
          bottom: AppSpacing.bottomPad(context),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.max,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppSpacing.sizedBoxSm,
              AppText(
                'Select two users for 1v1 PK ($durationMinutes mins)',
                color: AppColor.bottomNavDarkBg,
              ),
              AppSpacing.sizedBoxSm,
              AppText(
                'Room members',
                style: TextStyles.heading4(context),
                color: AppColor.bottomNavDarkBg,
              ),
              AppSpacing.sizedBoxSm,
              Consumer(
                builder: (_, ref, _) {
                  final roomSocketState = ref.watch(roomSocketProvider);
                  final roomState = roomSocketState.roomState;
                  final currentUserId = roomState.currentUserId;
                  final activeMembers = roomState.members
                      .where((m) => m.leftAt == null)
                      .toList();
                  if (activeMembers.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: AppText(
                        'No other members in room',
                        color: AppColor.bottomNavDarkBg.withValues(alpha: 0.7),
                      ),
                    );
                  }
                  return Column(
                    children: activeMembers.map((member) {
                      final selected = _isSelected(member);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: InkWell(
                          onTap: () => _toggleMember(member),
                          borderRadius: BorderRadius.circular(8),
                          child: Row(
                            children: [
                              CachedCircleAvatar(
                                imageUrl: member.avatarUrl ?? '',
                                radius: 18,
                              ),
                              AppSpacing.sizedBoxSm,
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    AppText(
                                      member.name,
                                      color: AppColor.bottomNavDarkBg,
                                    ),
                                    AppText(
                                      'ID: ${member.userId}',
                                      color: AppColor.bottomNavDarkBg,
                                      style: TextStyles.caption(context),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                selected
                                    ? CupertinoIcons.checkmark_circle_fill
                                    : CupertinoIcons.circle,
                                color: selected
                                    ? AppColor.primary
                                    : AppColor.bottomNavDarkBg.withValues(
                                        alpha: .3,
                                      ),
                                size: AspectSize.scale(context, 22),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
              AppSpacing.sizedBoxLg,
              // if (_userA != null && _userB != null)
              //   AppButton(
              //     height: 40,
              //     text: 'Start 1v1 PK',
              //     isEnabled: _userA != null && _userB != null,
              //     onPressed: _startPk,
              //     isLoading: _isRequesting,
              //   ),
            ],
          ),
        ),
      ),
      bottomSheet: Container(
        color: AppColor.bottomNavDarkBg,
        padding: EdgeInsets.only(
          bottom: AppSpacing.bottomPad(context),
          left: AppSpacing.md,
          right: AppSpacing.md,
          top: AppSpacing.xs,
        ),
        child: AppButton(
          height: 40,
          text: 'Start 1v1 PK',
          isEnabled: _userA != null && _userB != null,
          onPressed: _startPk,
          isLoading: _isRequesting,
        ),
      ),
    );
  }
}

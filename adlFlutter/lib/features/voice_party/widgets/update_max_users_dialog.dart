import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/color_const.dart';
import '../../../shared/widgets/app_text.dart';
import '../providers/room_socket_provider.dart';

class UpdateMaxUsersDialog extends ConsumerStatefulWidget {
  final int currentMaxUsers;

  const UpdateMaxUsersDialog({
    super.key,
    required this.currentMaxUsers,
  });

  @override
  ConsumerState<UpdateMaxUsersDialog> createState() =>
      _UpdateMaxUsersDialogState();
}

class _UpdateMaxUsersDialogState
    extends ConsumerState<UpdateMaxUsersDialog> {
  late int _selectedMaxUsers;
  bool _isUpdating = false;

  // Fixed options: 5, 10, 15, 20
  static const List<int> _maxUsersOptions = [5, 10, 15, 20];

  @override
  void initState() {
    super.initState();
    // Set default to current max users, or closest option if not in list
    if (_maxUsersOptions.contains(widget.currentMaxUsers)) {
      _selectedMaxUsers = widget.currentMaxUsers;
    } else {
      // Find closest option
      _selectedMaxUsers = _maxUsersOptions.reduce((a, b) =>
          (a - widget.currentMaxUsers).abs() < (b - widget.currentMaxUsers).abs()
              ? a
              : b);
    }
  }

  Future<void> _updateMaxUsers() async {
    if (_selectedMaxUsers == widget.currentMaxUsers) {
      Navigator.pop(context);
      return;
    }

    setState(() {
      _isUpdating = true;
    });

    try {
      final success = await ref
          .read(roomSocketProvider.notifier)
          .updateMaxUsers(maxUsers: _selectedMaxUsers);

      if (mounted) {
        if (success) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Max users updated to $_selectedMaxUsers'),
              behavior: SnackBarBehavior.floating,
              backgroundColor: Colors.green,
            ),
          );
        } else {
          final errorMessage = ref.read(roomSocketProvider).errorMessage;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage ?? 'Failed to update max users'),
              behavior: SnackBarBehavior.floating,
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUpdating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
        top: AppSpacing.sm,
        bottom: AppSpacing.bottomPad(context),
      ),
      decoration: BoxDecoration(
        color: AppColor.bottomNavDarkBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppText(
                'Update Max Seats',
                style: TextStyles.heading3(context).copyWith(
                  color: AppColor.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                onPressed: _isUpdating ? null : () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: AppColor.white),
              ),
            ],
          ),
          AppSpacing.sizedBoxMd,

          // Current max users info
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColor.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: AppColor.primary,
                  size: 20,
                ),
                AppSpacing.sizedBoxSm,
                Expanded(
                  child: AppText(
                    'Current max seats: ${widget.currentMaxUsers}',
                    style: TextStyles.body(context).copyWith(
                      color: AppColor.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          AppSpacing.sizedBoxLg,

          // Options
          AppText(
            'Select Number of Seats',
            style: TextStyles.body(context).copyWith(
              color: AppColor.white.withValues(alpha: 0.7),
              fontWeight: FontWeight.w600,
            ),
          ),
          AppSpacing.sizedBoxSm,

          // Options grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: AppSpacing.md,
              mainAxisSpacing: AppSpacing.md,
              childAspectRatio: 2.5,
            ),
            itemCount: _maxUsersOptions.length,
            itemBuilder: (context, index) {
              final option = _maxUsersOptions[index];
              final isSelected = _selectedMaxUsers == option;
              final isCurrent = widget.currentMaxUsers == option;

              return GestureDetector(
                onTap: _isUpdating
                    ? null
                    : () {
                        setState(() {
                          _selectedMaxUsers = option;
                        });
                      },
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColor.primary
                        : AppColor.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? AppColor.primary
                          : AppColor.white.withValues(alpha: 0.3),
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AppText(
                          '$option Seats',
                          style: TextStyles.body(context).copyWith(
                            color: AppColor.white,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                        if (isCurrent) ...[
                          AppSpacing.sizedBoxXs,
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColor.primary.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: AppText(
                              'Current',
                              style: TextStyles.caption2(context).copyWith(
                                color: AppColor.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          AppSpacing.sizedBoxLg,

          // Update button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isUpdating ||
                      _selectedMaxUsers == widget.currentMaxUsers
                  ? null
                  : _updateMaxUsers,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.primary,
                foregroundColor: AppColor.white,
                disabledBackgroundColor:
                    AppColor.white.withValues(alpha: 0.2),
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.md,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isUpdating
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColor.white,
                        ),
                      ),
                    )
                  : AppText(
                      'Update to $_selectedMaxUsers Seats',
                      style: TextStyles.body(context).copyWith(
                        color: AppColor.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}


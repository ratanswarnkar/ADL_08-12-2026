import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:grandMastii/features/voice_party/view/pk_info.dart';
import '../../../core/utils/app_sizing.dart';
import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/color_const.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text.dart';
import '../../settings/models/pk_mode.dart';
import '../../settings/models/pk_time_option.dart';
import '../../settings/providers/config_provider.dart';
import '../providers/room_socket_provider.dart';
import '../widgets/select_1v1_users.dart';

/// PK config selection sheet - shows modes and time options from config.
/// Uses Riverpod providers for state management.
class SelectPkConfigWidget extends ConsumerStatefulWidget {
  const SelectPkConfigWidget({super.key});

  @override
  ConsumerState<SelectPkConfigWidget> createState() =>
      _SelectPkConfigWidgetState();
}

class _SelectPkConfigWidgetState extends ConsumerState<SelectPkConfigWidget> {
  int? selectedModeId;
  int? selectedTimeId;
  final lightYellow = Color(0xfff5db95);

  @override
  Widget build(BuildContext context) {
    final pkModes = ref.watch(pkModesProvider);
    final pkTimeOptions = ref.watch(pkTimeOptionsProvider);

    // Use first available as default selection when none selected
    final effectiveModeId = selectedModeId ?? pkModes.firstOrNull?.id;
    final effectiveTimeId = selectedTimeId ?? pkTimeOptions.firstOrNull?.id;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        shape: OutlineInputBorder(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(15),
            topRight: Radius.circular(15),
          ),
          borderSide: BorderSide.none,
        ),
        leading: IconButton(
          onPressed: () {
            showModalBottomSheet(
              context: context,
              builder: (_) {
                return PKInfoSheet();
              },
            );
          },
          icon: const Icon(CupertinoIcons.info),
        ),
        title: AppText(
          'PK',
          color: AppColor.white,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
        actions: [
          IconButton(
            onPressed: () {
              // TODO: Show PK history
            },
            icon: const Icon(Icons.history),
          ),
        ],
      ),
      body: Container(
        height: ScreenSize.height,
        width: ScreenSize.width,
        padding: EdgeInsets.only(
          top: AppSpacing.sm,
          left: AppSpacing.md,
          right: AppSpacing.md,
          bottom: AppSpacing.bottomPad(context),
        ),
        color: AppColor.white,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Consumer(
              builder: (context, ref, _) {
                final description = ref.watch(pkRulesProvider).whatIsPk;
                return AppText(
                  description,
                  color: AppColor.bottomNavDarkBg,
                  fontWeight: FontWeight.w400,
                  fontSize: TextStyles.viewAllBtn(context).fontSize,
                );
              },
            ),
            AppSpacing.sizedBoxMd,
            titleText('Select Mode'),
            AppSpacing.sizedBoxSm,
            _buildModeChips(pkModes, effectiveModeId),
            AppSpacing.sizedBoxMd,
            titleText('Select Time'),
            AppSpacing.sizedBoxSm,
            _buildTimeChips(pkTimeOptions, effectiveTimeId),
            AppSpacing.sizedBoxLg,
            Consumer(
              builder: (context, ref, _) {
                final pkState = ref.watch(roomSocketProvider).pkState;
                final canStartPk = !pkState.isActive;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // if (!canStartPk) ...[
                    //   AppText(
                    //     'A PK is already in progress.',
                    //     color: lightYellow,
                    //     fontSize: 12,
                    //   ),
                    //   AppSpacing.sizedBoxXs,
                    // ],
                    Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            text: 'Cancel',
                            height: 40,
                            isEnabled: true,
                            color: Colors.white,
                            onPressed: context.pop,
                            border: Border.all(
                              color: AppColor.bottomNavDarkBg.withValues(
                                alpha: .4,
                              ),
                            ),
                            textColor: AppColor.bottomNavDarkBg.withValues(
                              alpha: .5,
                            ),
                          ),
                        ),
                        AppSpacing.sizedBoxMd,
                        Expanded(
                          flex: 3,
                          child: AppButton(
                            text: !canStartPk
                                ? 'A PK is already in progress.'
                                : 'Proceed',
                            height: 40,
                            isEnabled: canStartPk,
                            onPressed: canStartPk
                                ? () {
                                    final timeOption = pkTimeOptions
                                        .where((o) => o.id == effectiveTimeId)
                                        .firstOrNull;
                                    final durationMinutes =
                                        timeOption?.durationMinutes ?? 5;
                                    ref
                                            .read(
                                              pendingPk1v1DurationProvider
                                                  .notifier,
                                            )
                                            .state =
                                        durationMinutes;
                                    if (context.mounted) {
                                      showModalBottomSheet(
                                        context: context,
                                        builder: (_) =>
                                            const Select1v1UsersWidget(),
                                      );
                                    }
                                  }
                                : null,
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
            AppSpacing.sizedBoxSm,
          ],
        ),
      ),
    );
  }

  Widget titleText(String label) {
    return Container(
      padding: EdgeInsets.only(left: AppSpacing.sm),
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: AppColor.primary, width: 1)),
      ),
      child: AppText(
        label,
        style: TextStyles.body(context).copyWith(color: AppColor.white),
      ),
    );
  }

  Widget _buildModeChips(List<PkMode> modes, int? effectiveModeId) {
    if (modes.isEmpty) {
      return AppText(
        'No PK modes available',
        style: TextStyles.caption(
          context,
        ).copyWith(color: AppColor.white.withValues(alpha: 0.6)),
      );
    }
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: modes.asMap().entries.map((entry) {
        final mode = entry.value;
        return GestureDetector(
          onTap: () => setState(() => selectedModeId = mode.id),
          child: _selectionChip(
            label: mode.label,
            isSelected: effectiveModeId == mode.id,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTimeChips(List<PkTimeOption> timeOptions, int? effectiveTimeId) {
    if (timeOptions.isEmpty) {
      return AppText(
        'No time options available',
        style: TextStyles.caption(
          context,
        ).copyWith(color: AppColor.white.withValues(alpha: 0.6)),
      );
    }
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: timeOptions.asMap().entries.map((entry) {
        final option = entry.value;
        return GestureDetector(
          onTap: () => setState(() => selectedTimeId = option.id),
          child: _selectionChip(
            label: option.label,
            isSelected: effectiveTimeId == option.id,
          ),
        );
      }).toList(),
    );
  }

  Widget _selectionChip({required String label, required bool isSelected}) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: isSelected
            ? lightYellow.withValues(alpha: 0.2)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(50),
        border: Border.all(
          color: isSelected
              ? lightYellow
              : AppColor.white.withValues(alpha: 0.5),
          // width: isSelected ? 2 : 1,
        ),
      ),
      child: AppText(
        label,
        style: TextStyles.caption(context).copyWith(
          color: isSelected ? lightYellow : AppColor.white,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }
}

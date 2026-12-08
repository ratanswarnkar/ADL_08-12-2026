import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/back_ground_theme.dart';
import '../../../core/utils/app_sizing.dart';
import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/color_const.dart';
import '../../../shared/widgets/app_text.dart';
import '../providers/gift_effect_preference_provider.dart';

class BlockEffectsSheet extends ConsumerStatefulWidget {
  const BlockEffectsSheet({super.key});

  @override
  ConsumerState<BlockEffectsSheet> createState() => _BlockEffectsSheetState();
}

class _BlockEffectsSheetState extends ConsumerState<BlockEffectsSheet> {
  bool _blockCars = false;
  bool _blockGameplay = false;

  @override
  Widget build(BuildContext context) {
    final giftEffectEnabled = ref.watch(giftEffectPreferenceProvider);
    
    return AppImageBackground(
      child: Container(
        width: ScreenSize.width,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.4),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
        ),
        padding: EdgeInsets.only(
          top: AppSpacing.md,
          left: AppSpacing.md,
          right: AppSpacing.md,
          bottom: AppSpacing.bottomPad(context),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            AppSpacing.sizedBoxMd,
            AppText(
              'Block effects',
              style: TextStyles.heading4(
                context,
              ).copyWith(color: AppColor.white, fontWeight: FontWeight.bold),
            ),
            AppSpacing.sizedBoxMd,
            _buildSwitchRow(
              title: "Block car's effects",
              description:
              'After turning on, only your own car effects will be played, others will not.',
              value: _blockCars,
              onChanged: (value) => setState(() => _blockCars = value),
            ),
            AppSpacing.sizedBoxMd,
            _buildSwitchRow(
              title: "Block gift's effects",
              description:
              'After turned on, only effects of the gifts you sent will be played, others will not.',
              value: !giftEffectEnabled,
              onChanged: (value) {
                ref.read(giftEffectPreferenceProvider.notifier).toggle();
              },
            ),
            AppSpacing.sizedBoxMd,
            _buildSwitchRow(
              title: 'Block room gameplay effects',
              description:
              'After turning it on, gameplay effects such as rockets and lucky bags will not be played. This may result in the inability to participate in certain gameplays.',
              value: _blockGameplay,
              onChanged: (value) => setState(() => _blockGameplay = value),
            ),
            AppSpacing.sizedBoxLg,
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchRow({
    required String title,
    required String description,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: AppText(
                title,
                style: TextStyles.body(
                  context,
                ).copyWith(color: AppColor.white, fontWeight: FontWeight.bold),
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeColor: AppColor.primary,
              activeTrackColor: AppColor.primary.withValues(alpha: 0.4),
              inactiveThumbColor: Colors.grey,
              inactiveTrackColor: Colors.grey.withValues(alpha: 0.3),
            ),
          ],
        ),
        AppSpacing.sizedBoxSm,
        AppText(
          description,
          style: TextStyles.caption(
            context,
          ).copyWith(color: AppColor.white.withValues(alpha: 0.7)),
        ),
      ],
    );
  }
}
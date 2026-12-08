import 'package:grandMastii/core/utils/assets_const.dart';
import 'package:grandMastii/features/settings/providers/wallet_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../shared/widgets/app_text.dart';
import '../../settings/view/widgets/diamond_tab.dart';
import '../../settings/view/widgets/gold_tab.dart';

class PurchasingSheet extends StatelessWidget {
  /// When true, shows Gold/Coins tab (for gift purchase).
  /// When false, shows Diamond tab.
  final bool showGoldTab;

  const PurchasingSheet({super.key, this.showGoldTab = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(0),
        color: Color(0xffffcc33),
      ),
      padding: EdgeInsetsGeometry.only(top: AppSpacing.topPad(context)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsetsGeometry.only(
              left: AppSpacing.md,
              right: AppSpacing.md,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  onPressed: () {
                    context.pop();
                  },
                  icon: Icon(Icons.clear, color: Colors.black),
                ),
                Consumer(
                  builder: (context, ref, _) {
                    final walletCon = ref.watch(walletProvider);
                    return Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Image.asset(
                            showGoldTab
                                ? Graphics.goldCoinIcon
                                : Graphics.diamondIcon,
                            scale: 6,
                          ),
                          AppSpacing.sizedBoxSm,
                          AppText(
                            showGoldTab
                                ? (walletCon?.gold ?? 0).toString()
                                : (walletCon?.diamonds ?? 0).toString(),
                            textAlign: TextAlign.center,
                            style: TextStyles.heading4(
                              context,
                            ).copyWith(color: Colors.black),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          // Divider(thickness: .09, color: Colors.black.withValues(alpha:.8)),
          AppSpacing.sizedBoxSm,
          Expanded(
            child: showGoldTab
                ? const GoldTabContent()
                : DiamondTabContent(shouldShowLvlCard: false),
          ),
        ],
      ),
    );
  }
}

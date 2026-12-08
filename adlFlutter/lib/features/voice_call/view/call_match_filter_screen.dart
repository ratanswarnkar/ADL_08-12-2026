import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/assets_const.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/auth/constants/avatar_presets.dart';
import 'package:grandMastii/features/voice_call/providers/voice_call_provider.dart';
import 'package:grandMastii/features/voice_call/widgets/rules_sheet.dart';
import 'package:grandMastii/generated/assets.dart';
import 'package:grandMastii/shared/widgets/app_bar_back_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/app_spacing.dart';
import '../../../shared/widgets/jelly_button.dart';
import '../widgets/bg_galaxy_look.dart';
import '../widgets/freq_equilizer.dart';
import '../widgets/purchasing_sheet.dart';
import '../widgets/setting_sheet.dart';

class CallMatchScreen extends ConsumerWidget {
  const CallMatchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          margin: EdgeInsetsGeometry.only(top: AppSpacing.md),
          alignment: AlignmentGeometry.bottomRight,
          child: GestureDetector(
            onTap: () {
              showModalBottomSheet(
                backgroundColor: AppColor.white,
                constraints: BoxConstraints(maxHeight: ScreenSize.height / 1.3),
                isScrollControlled: true,
                context: context,
                builder: (_) {
                  return PurchasingSheet();
                },
              );
            },
            child: Container(
              margin: EdgeInsetsGeometry.only(right: AppSpacing.md),
              padding: EdgeInsetsGeometry.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                border: Border.all(
                  color: AppColor.white.withValues(alpha: .1),
                  width: .8,
                ),
                color: AppColor.primary.withValues(alpha: .3),
                borderRadius: BorderRadius.circular(40),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(Graphics.diamondIcon, scale: 7),
                  AppSpacing.sizedBoxSm,
                  AppText(
                    '1',
                    style: TextStyles.heading4(
                      context,
                    ).copyWith(color: Colors.purple.shade200),
                  ),
                  AppSpacing.sizedBoxSm,
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColor.white.withValues(alpha: .1),
                    ),
                    child: Icon(
                      Icons.add,
                      color: AppColor.white.withValues(alpha: .7),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        AppSpacing.sizedBoxSm,

        SizedBox(
          height: ScreenSize.height / 5,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: AlignmentGeometry.center,
            children: [
              SizedBox(
                width: ScreenSize.width / 1.3,
                child: MultiWaveFrequencyLine(),
              ),
              // Positioned(
              //   top: -5,
              //   child: SizedBox(
              //     width: ScreenSize.width / 2,
              //     child: Image.asset(Assets.homeSectionMsgFloat),
              //   ),
              // ),
              Positioned(
                left: ScreenSize.width / 3.4,
                child: Container(
                  width: ScreenSize.width / 4.5,
                  height: ScreenSize.width / 4.5,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColor.white, width: 2),
                    shape: BoxShape.circle,
                    color: AppColor.white,
                    image: DecorationImage(
                      image: NetworkImage(kPresetAvatars[7]),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        AppText(
          padding: EdgeInsetsGeometry.symmetric(horizontal: AppSpacing.lg),
          textAlign: TextAlign.center,
          style: TextStyles.body(context).copyWith(
            color: AppColor.white.withValues(alpha: .6),
            fontSize: AspectSize.scale(context, 14),
          ),
          'The identities of both sides will be hidden by default during voice call. You can show the identity anytime you like.',
        ),
        AppSpacing.sizedBoxLg,
        Container(
          padding: EdgeInsetsGeometry.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          margin: EdgeInsetsGeometry.only(
            left: AppSpacing.md,
            right: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColor.white.withValues(alpha: .4)),
            gradient: LinearGradient(
              colors: [
                AppColor.primary.withValues(alpha: .3),
                Colors.purple.withValues(alpha: .3),
              ],
              begin: AlignmentGeometry.topCenter,
              end: AlignmentGeometry.bottomCenter,
            ),
          ),
          child: Row(
            children: [
              Icon(CupertinoIcons.location_solid, color: AppColor.white),
              AppSpacing.sizedBoxSm,
              AppText(
                'Location',
                style: TextStyles.heading4(
                  context,
                ).copyWith(color: AppColor.white),
              ),
              Spacer(),
              Icon(Icons.navigate_next, color: AppColor.white),
            ],
          ),
        ),
        AppSpacing.sizedBoxLg,
        Align(
          alignment: AlignmentGeometry.centerLeft,
          child: AppText(
            padding: EdgeInsetsGeometry.only(left: AppSpacing.md),
            'Gender',
            style: TextStyles.heading4(context).copyWith(color: AppColor.white),
          ),
        ),
        Padding(
          padding: EdgeInsetsGeometry.symmetric(horizontal: AppSpacing.md),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              genderOptions(
                [Colors.brown.shade300, Colors.brown.shade500],
                context,
                label: 'All',
                content: '1 time left today',
                icon: Icons.transgender,
                onTap: () {
                  _startVoiceCall(context, ref, 'all');
                },
              ),
              genderOptions(
                [Colors.purpleAccent.shade100, Colors.purpleAccent.shade700],
                context,
                label: 'Male',
                content: '299 💎to match',
                icon: Icons.male,
                onTap: () {
                  _startVoiceCall(context, ref, 'male');
                },
              ),
              genderOptions(
                [Colors.blue.shade300, AppColor.activeBlue],
                context,
                label: 'Female',
                content: '1299 💎to match',
                icon: Icons.female,
                onTap: () {
                  _startVoiceCall(context, ref, 'female');
                },
              ),
            ],
          ),
        ),
        AppSpacing.sizedBoxLg,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: JellyRectButton(
            width: ScreenSize.width,
            height: ScreenSize.width / 8.5,
            radius: 60,
            text: "Unlock Pass",
            onPressed: () {},
          ),
        ),
        SizedBox(height: AppSpacing.bottomPad(context)),
      ],
    );
    //   Scaffold(
    //   backgroundColor: Colors.transparent,
    //   extendBodyBehindAppBar: true,
    //   // appBar: AppBar(
    //   //   toolbarHeight: kToolbarHeight,
    //   //   leading: AppBarBackButton(
    //   //     btnBgColor: Colors.white.withValues(alpha:.05),
    //   //     btnColor: AppColor.white,
    //   //   ),
    //   //   title: AppText(
    //   //     'Call match',
    //   //     style: TextStyles.heading3(context).copyWith(color: AppColor.white),
    //   //   ),
    //   //   actions: [
    //   //     GestureDetector(
    //   //       onTap: () {
    //   //         showModalBottomSheet(
    //   //           backgroundColor: AppColor.bottomNavDarkBg,
    //   //           context: context,
    //   //           builder: (_) {
    //   //             return SettingSheet();
    //   //           },
    //   //         );
    //   //       },
    //   //       child: Container(
    //   //         decoration: BoxDecoration(
    //   //           borderRadius: BorderRadius.circular(12),
    //   //           color: Colors.white.withValues(alpha:.05),
    //   //         ),
    //   //         padding: EdgeInsets.all(AppSpacing.sm),
    //   //         child: Icon(CupertinoIcons.settings, color: Colors.white),
    //   //       ),
    //   //     ),
    //   //     AppSpacing.sizedBoxMd,
    //   //     GestureDetector(
    //   //       onTap: () {
    //   //         showModalBottomSheet(
    //   //           backgroundColor: AppColor.bottomNavDarkBg,
    //   //           context: context,
    //   //           builder: (_) {
    //   //             return RulesSheet();
    //   //           },
    //   //         );
    //   //       },
    //   //       child: Container(
    //   //         decoration: BoxDecoration(
    //   //           borderRadius: BorderRadius.circular(12),
    //   //           color: Colors.white.withValues(alpha:.05),
    //   //         ),
    //   //         padding: EdgeInsets.all(AppSpacing.sm),
    //   //         child: Icon(Icons.help_outline, color: Colors.white),
    //   //       ),
    //   //     ),
    //   //     AppSpacing.sizedBoxMd,
    //   //   ],
    //   //   backgroundColor: Colors.transparent,
    //   // ),
    //   body: Column(
    //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
    //     children: [
    //       Container(
    //         // color: Colors.red,
    //         alignment: AlignmentGeometry.bottomRight,
    //         height: ScreenSize.height / 6,
    //         child: GestureDetector(
    //           onTap: () {
    //             showModalBottomSheet(
    //               backgroundColor: AppColor.white,
    //               constraints: BoxConstraints(
    //                 maxHeight: ScreenSize.height / 1.3,
    //               ),
    //               isScrollControlled: true,
    //               context: context,
    //               builder: (_) {
    //                 return PurchasingSheet();
    //               },
    //             );
    //           },
    //           child: Container(
    //             margin: EdgeInsetsGeometry.only(right: AppSpacing.md),
    //             padding: EdgeInsetsGeometry.symmetric(
    //               horizontal: AppSpacing.sm,
    //               vertical: AppSpacing.xs,
    //             ),
    //             decoration: BoxDecoration(
    //               border: Border.all(
    //                 color: AppColor.white.withValues(alpha:.1),
    //                 width: .8,
    //               ),
    //               color: AppColor.primary.withValues(alpha:.3),
    //               borderRadius: BorderRadius.circular(40),
    //             ),
    //             child: Row(
    //               mainAxisSize: MainAxisSize.min,
    //               children: [
    //                 Image.asset(Graphics.diamondIcon, scale: 7),
    //                 AppSpacing.sizedBoxSm,
    //                 AppText(
    //                   '1',
    //                   style: TextStyles.heading4(
    //                     context,
    //                   ).copyWith(color: Colors.purple.shade200),
    //                 ),
    //                 AppSpacing.sizedBoxSm,
    //                 Container(
    //                   decoration: BoxDecoration(
    //                     shape: BoxShape.circle,
    //                     color: AppColor.white.withValues(alpha:.1),
    //                   ),
    //                   child: Icon(
    //                     Icons.add,
    //                     color: AppColor.white.withValues(alpha:.7),
    //                   ),
    //                 ),
    //               ],
    //             ),
    //           ),
    //         ),
    //       ),
    //       AppSpacing.sizedBoxSm,
    //
    //       SizedBox(
    //         height: ScreenSize.height / 5,
    //         child: Stack(
    //           clipBehavior: Clip.none,
    //           alignment: AlignmentGeometry.center,
    //           children: [
    //             SizedBox(
    //               width: ScreenSize.width / 1.3,
    //               child: MultiWaveFrequencyLine(),
    //             ),
    //             Positioned(
    //               top: -5,
    //               child: SizedBox(
    //                 width: ScreenSize.width / 2,
    //                 child: Image.asset(Assets.homeSectionMsgFloat),
    //               ),
    //             ),
    //             Positioned(
    //               left: ScreenSize.width / 3.4,
    //               child: Container(
    //                 width: ScreenSize.width / 4.5,
    //                 height: ScreenSize.width / 4.5,
    //                 decoration: BoxDecoration(
    //                   border: Border.all(color: AppColor.white, width: 2),
    //                   shape: BoxShape.circle,
    //                   color: AppColor.white,
    //                   image: DecorationImage(
    //                     image: NetworkImage(kPresetAvatars[7]),
    //                   ),
    //                 ),
    //               ),
    //             ),
    //           ],
    //         ),
    //       ),
    //       AppText(
    //         padding: EdgeInsetsGeometry.symmetric(horizontal: AppSpacing.lg),
    //         textAlign: TextAlign.center,
    //         style: TextStyles.body(context).copyWith(
    //           color: AppColor.white.withValues(alpha:.6),
    //           fontSize: AppFontSize.scale(context, 14),
    //         ),
    //         'The identities of both sides will be hidden by default during voice call. You can show the identity anytime you like',
    //       ),
    //       // AppSpacing.sizedBoxLg,
    //       Container(
    //         padding: EdgeInsetsGeometry.symmetric(
    //           horizontal: AppSpacing.md,
    //           vertical: AppSpacing.md,
    //         ),
    //         margin: EdgeInsetsGeometry.only(
    //           left: AppSpacing.md,
    //           right: AppSpacing.md,
    //         ),
    //         decoration: BoxDecoration(
    //           borderRadius: BorderRadius.circular(10),
    //           border: Border.all(color: AppColor.white.withValues(alpha:.4)),
    //           gradient: LinearGradient(
    //             colors: [
    //               AppColor.primary.withValues(alpha:.3),
    //               Colors.purple.withValues(alpha:.3),
    //             ],
    //             begin: AlignmentGeometry.topCenter,
    //             end: AlignmentGeometry.bottomCenter,
    //           ),
    //         ),
    //         child: Row(
    //           children: [
    //             Icon(CupertinoIcons.location_solid, color: AppColor.white),
    //             AppSpacing.sizedBoxSm,
    //             AppText(
    //               'Location',
    //               style: TextStyles.heading4(
    //                 context,
    //               ).copyWith(color: AppColor.white),
    //             ),
    //             Spacer(),
    //             Icon(Icons.navigate_next, color: AppColor.white),
    //           ],
    //         ),
    //       ),
    //       AppSpacing.sizedBoxLg,
    //       Align(
    //         alignment: AlignmentGeometry.centerLeft,
    //         child: AppText(
    //           padding: EdgeInsetsGeometry.only(left: AppSpacing.md),
    //           'Gender',
    //           style: TextStyles.heading4(
    //             context,
    //           ).copyWith(color: AppColor.white),
    //         ),
    //       ),
    //       Padding(
    //         padding: EdgeInsetsGeometry.symmetric(horizontal: AppSpacing.md),
    //         child: Row(
    //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
    //           children: [
    //             genderOptions(
    //               [Colors.brown.shade300, Colors.brown.shade500],
    //               context,
    //               label: 'All',
    //               content: '1 time left today',
    //               icon: Icons.transgender,
    //               onTap: () {
    //                 _startVoiceCall(context, ref, 'all');
    //               },
    //             ),
    //             genderOptions(
    //               [
    //                 Colors.purpleAccent.shade100,
    //                 Colors.purpleAccent.shade700,
    //               ],
    //               context,
    //               label: 'Male',
    //               content: '299 💎to match',
    //               icon: Icons.male,
    //               onTap: () {
    //                 _startVoiceCall(context, ref, 'male');
    //               },
    //             ),
    //             genderOptions(
    //               [Colors.blue.shade300, AppColor.activeBlue],
    //               context,
    //               label: 'Female',
    //               content: '1299 💎to match',
    //               icon: Icons.female,
    //               onTap: () {
    //                 _startVoiceCall(context, ref, 'female');
    //               },
    //             ),
    //           ],
    //         ),
    //       ),
    //       AppSpacing.sizedBoxLg,
    //       Padding(
    //         padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
    //         child: JellyRectButton(
    //           width: ScreenSize.width,
    //           height: ScreenSize.width / 8.5,
    //           radius: 60,
    //           text: "Unlock Pass",
    //           onPressed: () {},
    //         ),
    //       ),
    //       SizedBox(height: AppSpacing.bottomPad(context)),
    //     ],
    //   ),
    // );
  }

  void _startVoiceCall(BuildContext context, WidgetRef ref, String filterType) {
    // Start voice call matching and navigate to voice call screen
    ref.read(voiceCallProvider.notifier).startMatching(filterType: filterType);
    // context.push(RoutePath.voiceCallScreen);
  }

  Widget genderOptions(
    List<Color> color,
    BuildContext context, {
    String? label,
    content,
    IconData? icon,
    void Function()? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: ScreenSize.height / 6,
        width: ScreenSize.width / 3.7,
        alignment: Alignment.center,
        padding: EdgeInsetsGeometry.only(
          left: AppSpacing.md,
          right: AppSpacing.md,
          top: AppSpacing.md,
          bottom: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          border: Border.all(
            color: AppColor.white.withValues(alpha: .9),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: color,
            begin: AlignmentGeometry.topCenter,
            end: AlignmentGeometry.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: AppColor.white,
              size: AspectSize.scale(context, 35),
            ),
            AppSpacing.sizedBoxSm,
            AppText(
              '$label',
              style: TextStyles.body(context)
                  .copyWith(color: AppColor.white)
                  .copyWith(fontWeight: FontWeight.bold),
            ),
            AppSpacing.sizedBoxXs,
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Container(
                    margin: EdgeInsetsGeometry.only(right: 1),
                    height: 1,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColor.white.withValues(alpha: .05),
                          AppColor.white.withValues(alpha: .3),
                        ],
                      ),
                    ),
                  ),
                ),
                Icon(
                  CupertinoIcons.suit_diamond_fill,
                  size: AspectSize.scale(context, 7),
                  color: AppColor.white.withValues(alpha: .3),
                ),
                Expanded(
                  child: Container(
                    margin: EdgeInsetsGeometry.only(left: 1),
                    height: 1,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColor.white.withValues(alpha: .3),
                          AppColor.white.withValues(alpha: .05),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            AppSpacing.sizedBoxXs,
            AppText(
              textAlign: TextAlign.center,
              '$content',
              style: TextStyles.body(context).copyWith(
                color: AppColor.white,
                fontSize: AspectSize.scale(context, 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

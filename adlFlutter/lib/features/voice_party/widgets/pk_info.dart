// import 'package:grandMastii/core/utils/app_spacing.dart';
// import 'package:grandMastii/core/utils/app_text_styles.dart';
// import 'package:grandMastii/core/utils/color_const.dart';
// import 'package:grandMastii/features/settings/providers/config_provider.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:go_router/go_router.dart';
//
// import '../../../shared/widgets/app_text.dart';
//
// /// Displays all PK rules from config - pk_info, mode rules, additional notes.
// class PKInfoSheet extends ConsumerWidget {
//   const PKInfoSheet({super.key});
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final rules = ref.watch(pkRulesProvider);
//
//     return Scaffold(
//       backgroundColor: Colors.transparent,
//       appBar: AppBar(
//         // backgroundColor: AppColor.bottomNavDarkBg,
//         shape: const OutlineInputBorder(
//           borderRadius: BorderRadius.only(
//             topLeft: Radius.circular(15),
//             topRight: Radius.circular(15),
//           ),
//           borderSide: BorderSide.none,
//         ),
//         leading: IconButton(
//           onPressed: context.pop,
//           icon: const Icon(CupertinoIcons.back, color: AppColor.white),
//         ),
//         title: AppText(
//           'PK Rules',
//           style: TextStyles.heading2(context).copyWith(color: AppColor.white),
//         ),
//       ),
//       body: Container(
//         color: AppColor.bottomNavDarkBg,
//         padding: EdgeInsets.only(
//           left: AppSpacing.md,
//           right: AppSpacing.md,
//           bottom: AppSpacing.bottomPad(context),
//         ),
//         child: SingleChildScrollView(
//           child: Column(
//             mainAxisSize: MainAxisSize.max,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               AppSpacing.sizedBoxSm,
//               // pk_info section
//               if (rules.whatIsPk.isNotEmpty)
//                 _RuleSection(title: 'What is PK', content: rules.whatIsPk),
//               if (rules.whoCanStart.isNotEmpty) ...[
//                 AppSpacing.sizedBoxLg,
//                 _RuleSection(
//                   title: 'Who can start',
//                   content: rules.whoCanStart,
//                 ),
//               ],
//
//               // Mode rules (rules.pk_modes - each with how_it_works)
//               ...rules.modeRules.map((modeRule) {
//                 if (modeRule.title.isEmpty && modeRule.howItWorks.isEmpty) {
//                   return const SizedBox.shrink();
//                 }
//                 return Padding(
//                   padding: const EdgeInsets.only(top: AppSpacing.lg),
//                   child: _RuleSection(
//                     title: modeRule.title.isNotEmpty
//                         ? modeRule.title
//                         : modeRule.mode.isNotEmpty
//                         ? '${modeRule.mode} PK'
//                         : 'How it works',
//                     content: null,
//                     bulletPoints: modeRule.howItWorks,
//                   ),
//                 );
//               }),
//
//               // Additional notes
//               if (rules.additionalNotes.isNotEmpty) ...[
//                 AppSpacing.sizedBoxLg,
//                 _RuleSection(
//                   title: 'Additional notes',
//                   content: null,
//                   bulletPoints: rules.additionalNotes,
//                 ),
//               ],
//
//               AppSpacing.sizedBoxLg,
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class _RuleSection extends StatelessWidget {
//   const _RuleSection({required this.title, this.content, this.bulletPoints});
//
//   final String title;
//   final String? content;
//   final List<String>? bulletPoints;
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         // Title with left border accent
//         Container(
//           padding: EdgeInsets.only(left: AppSpacing.sm),
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(3),
//             border: Border(left: BorderSide(color: AppColor.primary, width: 2)),
//           ),
//           child: AppText(
//             title,
//             style: TextStyles.body1(
//               context,
//             ).copyWith(color: AppColor.white, fontWeight: FontWeight.bold),
//           ),
//         ),
//         AppSpacing.sizedBoxSm,
//         // Content or bullet points
//         Padding(
//           padding: EdgeInsets.only(left: AppSpacing.md),
//           child: content != null && content!.isNotEmpty
//               ? AppText(
//                   content!,
//                   style: TextStyles.caption(context).copyWith(
//                     color: AppColor.white.withValues(alpha: 0.85),
//                     height: 1.5,
//                   ),
//                 )
//               : bulletPoints != null && bulletPoints!.isNotEmpty
//               ? Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: bulletPoints!
//                       .map(
//                         (point) => Padding(
//                           padding: const EdgeInsets.only(bottom: AppSpacing.xs),
//                           child: Row(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               AppText(
//                                 '• ',
//                                 style: TextStyles.caption(context).copyWith(
//                                   color: AppColor.primary,
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),
//                               Expanded(
//                                 child: AppText(
//                                   point,
//                                   style: TextStyles.caption(context).copyWith(
//                                     color: AppColor.white.withValues(
//                                       alpha: 0.85,
//                                     ),
//                                     height: 1.5,
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       )
//                       .toList(),
//                 )
//               : const SizedBox.shrink(),
//         ),
//       ],
//     );
//   }
// }

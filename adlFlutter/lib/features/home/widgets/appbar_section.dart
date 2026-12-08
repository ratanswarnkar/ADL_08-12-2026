import 'package:grandMastii/core/localization/localization.dart';
import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class HomeAppBarWidget extends ConsumerWidget {
  const HomeAppBarWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Row(
        children: [
          AppText(
            'Home',
            style: TextStyles.heading1(context).copyWith(color: Colors.white),
            fontSize: AspectSize.scale(context, 26),
          ),
          AppSpacing.sizedBoxMd,
          // Entertainment menu button
          // _EntertainmentMenuButton(),
        ],
      ),
    );
  }
}

// class _EntertainmentMenuButton extends ConsumerWidget {
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     return PopupMenuButton<String>(
//       offset: const Offset(0, 50),
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//       ),
//       color: AppColor.bottomNavDarkBg,
//       child: Container(
//         padding: const EdgeInsets.symmetric(
//           horizontal: AppSpacing.md,
//           vertical: AppSpacing.sm,
//         ),
//         decoration: BoxDecoration(
//           color: Colors.white.withValues(alpha: 0.2),
//           borderRadius: BorderRadius.circular(20),
//           border: Border.all(
//             color: Colors.white.withValues(alpha: 0.3),
//             width: 1,
//           ),
//         ),
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             AppText(
//               'Entertainment',
//               style: TextStyles.body(context).copyWith(
//                 color: Colors.white,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//             AppSpacing.sizedBoxXs,
//             Icon(
//               Icons.arrow_drop_down,
//               color: Colors.white,
//               size: 20,
//             ),
//           ],
//         ),
//       ),
//       itemBuilder: (context) => [
//         PopupMenuItem(
//           value: 'voice_party',
//           child: _buildMenuItem(
//             context,
//             Icons.mic,
//             TranslationKeys.homeVoiceParty.tr(ref),
//             onTap: () {
//               Navigator.pop(context);
//               context.push(RoutePath.voicePartyScreen);
//             },
//           ),
//         ),
//         PopupMenuItem(
//           value: 'voice_call',
//           child: _buildMenuItem(
//             context,
//             Icons.phone,
//             TranslationKeys.homeVoiceCall.tr(ref),
//             onTap: () {
//               Navigator.pop(context);
//               context.push(RoutePath.voiceCallScreen);
//             },
//           ),
//         ),
//         PopupMenuItem(
//           value: 'voice_test',
//           child: _buildMenuItem(
//             context,
//             Icons.record_voice_over,
//             TranslationKeys.homeVoiceTest.tr(ref),
//             onTap: () {
//               Navigator.pop(context);
//               context.push(RoutePath.findVoiceTestMatch);
//             },
//           ),
//         ),
//         PopupMenuItem(
//           value: 'voice_match',
//           child: _buildMenuItem(
//             context,
//             Icons.favorite,
//             TranslationKeys.homeVoiceMatch.tr(ref),
//             onTap: () async {
//               Navigator.pop(context);
//               // Check if user has voice verification
//               final currentUser = await ref.read(localUserProvider.future);
//               if (currentUser?.verifyAudioUrl?.isNotEmpty == true) {
//                 if (context.mounted) {
//                   context.push(RoutePath.voiceMatchScreen);
//                 }
//               } else {
//                 if (context.mounted) {
//                   context.push(RoutePath.voiceVerification);
//                 }
//               }
//             },
//           ),
//         ),
//         PopupMenuItem(
//           value: 'personality_test',
//           child: _buildMenuItem(
//             context,
//             Icons.psychology,
//             TranslationKeys.homePersonalityTest.tr(ref),
//             onTap: () {
//               Navigator.pop(context);
//               context.push(RoutePath.personalityTestTabScreen);
//             },
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildMenuItem(
//     BuildContext context,
//     IconData icon,
//     String label, {
//     required VoidCallback onTap,
//   }) {
//     return InkWell(
//       onTap: onTap,
//       child: Padding(
//         padding: const EdgeInsets.symmetric(
//           vertical: AppSpacing.sm,
//           horizontal: AppSpacing.sm,
//         ),
//         child: Row(
//           children: [
//             Icon(icon, color: AppColor.white, size: 20),
//             AppSpacing.sizedBoxMd,
//             AppText(
//               label,
//               style: TextStyles.body(context).copyWith(
//                 color: AppColor.white,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

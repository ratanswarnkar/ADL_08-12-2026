import 'package:grandMastii/core/localization/localization.dart';
import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/assets_const.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/home/widgets/party_container.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/voice_party/providers/room_socket_provider.dart';
import 'package:grandMastii/generated/assets.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class MoreFeatures extends ConsumerWidget {
  const MoreFeatures({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = ScreenSize.width / 2.3;
    final height = size / 1.5;
    return Container(
      padding: EdgeInsetsGeometry.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
        bottom: AppSpacing.bottomPad(context),
        top: AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppText(
                'Have more fun with',
                style: TextStyles.heading2(
                  context,
                ).copyWith(color: AppColor.white),
              ),
              IconButton(
                onPressed: () {
                  context.pop();
                },
                icon: Icon(Icons.clear),
                color: Colors.grey,
              ),
            ],
          ),
          AppSpacing.sizedBoxMd,
          GridView.count(
            shrinkWrap: true,
            crossAxisCount: 2,
            childAspectRatio: 1.5,
            mainAxisSpacing: AppSpacing.md,
            crossAxisSpacing: AppSpacing.md,
            children: [
              PartyContainer(
                w: size,
                h: height,
                color: [Colors.purpleAccent, Colors.deepPurple],
                imageIcon:
                    Assets.assets.images.homeSection.partyOption.voiceCall.path,
                label: TranslationKeys.homeVoiceCall.tr(ref),
                onTap: () {
                  context.push(RoutePath.voiceCallScreen);
                },
              ),
              PartyContainer(
                w: size,
                h: height,
                color: [Color(0xff49C8F1), Color(0xff437CD7)],
                imageIcon: Graphics.voiceTestIcon,
                label: TranslationKeys.homeVoiceTest.tr(ref),
                onTap: () {
                  context.push(RoutePath.findVoiceTestMatch);
                },
              ),
              PartyContainer(
                w: size,
                h: height,
                color: [Color(0xffFF80BB), Color(0xffBD3E7E)],
                imageIcon: Graphics.voiceMatchIcon,
                label: TranslationKeys.homeVoiceMatch.tr(ref),
                onTap: () async {
                  // Check if user has voice verification
                  final currentUser = await ref.read(localUserProvider.future);
                  if (currentUser?.verifyAudioUrl?.isNotEmpty == true) {
                    // User has voice verification, go to match screen
                    if (context.mounted) {
                      context.push(RoutePath.voiceMatchScreen);
                    }
                  } else {
                    // User doesn't have voice verification, go to voice verification screen
                    if (context.mounted) {
                      context.push(RoutePath.voiceVerification);
                    }
                  }
                },
              ),
              PartyContainer(
                w: size,
                h: height,
                color: [Color(0xff59C8D3), Color(0xff4BC1E7)],
                imageIcon: Graphics.pTestIcon,
                label: TranslationKeys.homePersonalityTest.tr(ref),
                onTap: () {
                  context.push(RoutePath.personalityTestTabScreen);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class MoreFeaturedItems extends StatelessWidget {
  final String label;
  final String icon;
  final void Function()? onTap;
  const MoreFeaturedItems({
    super.key,
    required this.label,
    required this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final size = ScreenSize.width / 6;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              image: DecorationImage(
                image: AssetImage(icon),
                fit: BoxFit.cover,
              ),
            ),
            height: size,
            width: size,
          ),
          AppSpacing.sizedBoxSm,
          AppText(
            label,
            fontSize: AspectSize.scale(context, 10),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            color: AppColor.white.withValues(alpha: .6),
          ),
        ],
      ),
    );
  }
}

class MoreFeaturedItemsCustom extends StatelessWidget {
  final String label;
  final String icon;
  final List<Color> gradient;
  final void Function()? onTap;
  const MoreFeaturedItemsCustom({
    super.key,
    required this.label,
    required this.icon,
    required this.gradient,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final size = ScreenSize.width / 3.5;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: gradient),
              borderRadius: BorderRadius.circular(10),
              image: DecorationImage(
                image: AssetImage(icon),
                fit: BoxFit.contain,
                scale: 5,
                alignment: AlignmentGeometry.centerRight,
              ),
            ),
            height: size / 1.5,
            width: size,
          ),
          AppSpacing.sizedBoxSm,
          AppText(
            label,
            style: TextStyles.viewAllBtn(
              context,
            ).copyWith(fontWeight: FontWeight.bold),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            color: AppColor.white.withValues(alpha: .8),
          ),
        ],
      ),
    );
  }
}

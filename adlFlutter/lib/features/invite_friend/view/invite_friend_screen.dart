import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/core/theme/back_ground_theme.dart';
import 'package:grandMastii/features/settings/providers/config_provider.dart';
import 'package:grandMastii/generated/assets.dart';
import 'package:grandMastii/shared/widgets/app_bar_back_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class InviteFriendScreen extends ConsumerStatefulWidget {
  const InviteFriendScreen({super.key});

  @override
  ConsumerState<InviteFriendScreen> createState() => _InviteFriendScreenState();
}

class _InviteFriendScreenState extends ConsumerState<InviteFriendScreen> {
  // Invite code - TODO: Replace with actual invite code from API
  final String inviteCode = '123456';

  String get appDownloadLink {
    final url = ref.read(playStoreUrlProvider);
    return url.isNotEmpty
        ? url
        : 'https://www.foundercodes.com/best-GranMastii-mobile-app-devlopment-company-in-Lucknow';
  }

  List<int> coins = [100, 200, 500, 1000];

  // Share invite with image and app download link
  Future<void> _shareInviteLink() async {
    try {
      // Show loading indicator
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) =>
              const Center(child: CircularProgressIndicator()),
        );
      }

      // Copy asset image to temp directory
      final ByteData imageData = await rootBundle.load(
        Assets.assets.icons.appIcon.path,
      );
      final Uint8List bytes = imageData.buffer.asUint8List();

      // Get temp directory
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/app_invite_icon.png');
      await file.writeAsBytes(bytes);

      // Create XFile from temp file
      final xFile = XFile(file.path);

      // Create share message with invite code and download link
      final inviteMessage =
          '''
🎉 Join me on ADL VoiceChat!

Use my invite code: $inviteCode

Download the app: $appDownloadLink

#Grand Mstii #SocialNetworking
      '''
              .trim();

      // Hide loading indicator
      if (mounted && Navigator.canPop(context)) {
        Navigator.pop(context);
      }

      // Share image with text
      await Share.shareXFiles(
        [xFile],
        text: inviteMessage,
        subject: 'Join me on ADL VoiceChat',
      );
    } catch (e) {
      // Hide loading indicator if still showing
      if (mounted && Navigator.canPop(context)) {
        Navigator.pop(context);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: AppText(
              'Failed to share: $e',
              style: TextStyles.body(context).copyWith(color: AppColor.white),
            ),
            backgroundColor: AppColor.primary,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppImageBackground(
        child: Stack(
          children: [
            // Scrollable Content with Images
            SingleChildScrollView(
              child: Column(
                children: [
                  // First Image with Overlay
                  SizedBox(
                    height: ScreenSize.height,
                    child: Stack(
                      children: [
                        // Background Image
                        Image.asset(
                          Assets.assets.images.friends.friendBackground.path,
                          width: ScreenSize.width,
                          fit: BoxFit.fitWidth,
                        ),

                        Positioned(
                          top: ScreenSize.height * 0.46,
                          left: 0,
                          right: 0,
                          bottom: ScreenSize.height * -0.03,
                          child: Stack(
                            children: [
                              // Coin Section Image
                              Image.asset(
                                Assets.assets.images.friends.friendCoinSec.path,
                                width: ScreenSize.width,
                                fit: BoxFit.fitWidth,
                              ),

                              // Text Overlay on Coin Section Image
                              Positioned(
                                top: ScreenSize.height * 0.02,
                                left: 0,
                                right: 0,
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: AppSpacing.md,
                                  ),
                                  child: Column(
                                    children: [
                                      // First Text - Top
                                      SizedBox(
                                        width: ScreenSize.width * 0.8,
                                        child: AppGradientText(
                                          'Invite once getting unlimited vounce',
                                          gradientType: AppGradientType.gold,
                                          fontSize: 18,
                                        ),
                                      ),

                                      // textAlign: TextAlign.center,
                                      // ),
                                      SizedBox(height: AppSpacing.xl),
                                      AppGradientText(
                                        'Invite each friend at most can get',
                                        gradientType:
                                            AppGradientType.whiteSoftGold,
                                        fontSize: 16,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Positioned(
                                top: ScreenSize.height * 0.25,
                                left: 0,
                                right: ScreenSize.width * 0.6,
                                bottom: 0,
                                child: Column(
                                  children: [
                                    AppGradientText(
                                      '12345',
                                      gradientType: AppGradientType.gold,
                                      fontSize: 25,
                                    ),
                                    SizedBox(height: AppSpacing.sm),
                                    AppGradientText(
                                      'Invite to get',
                                      gradientType:
                                          AppGradientType.whiteSoftGold,
                                      fontSize: 14,
                                    ),
                                  ],
                                ),
                              ),
                              Positioned(
                                top: ScreenSize.height * 0.25,
                                left: ScreenSize.width * 0.6,
                                right: 0,
                                bottom: 0,
                                child: Column(
                                  children: [
                                    AppGradientText(
                                      '5 %',
                                      gradientType: AppGradientType.gold,
                                      fontSize: 25,
                                    ),
                                    SizedBox(height: AppSpacing.sm),
                                    SizedBox(
                                      width: ScreenSize.width * 0.3,
                                      child: AppGradientText(
                                        'Friends Recharge',
                                        gradientType:
                                            AppGradientType.whiteSoftGold,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Positioned(
                                top: ScreenSize.height * 0.38,
                                left: ScreenSize.width * 0.05,
                                right: ScreenSize.width * 0.05,
                                bottom: ScreenSize.height * 0.135,
                                child: Container(
                                  padding: EdgeInsets.symmetric(horizontal: 9),
                                  decoration: BoxDecoration(
                                    image: DecorationImage(
                                      image: AssetImage(
                                        Assets
                                            .assets
                                            .images
                                            .friends
                                            .friendHeading
                                            .path,
                                      ),
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                  child: Row(
                                    // mainAxisAlignment: MainAxisAlignment.spaceAround,
                                    children: [
                                      AppGradientText(
                                        "code : ",
                                        fontSize: 15,
                                        gradientType: AppGradientType.whiteGray,
                                      ),
                                      AppGradientText("123456", fontSize: 20),
                                      Spacer(),
                                      IconButton(
                                        onPressed: () {
                                          Clipboard.setData(
                                            const ClipboardData(text: '123456'),
                                          );
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: AppText(
                                                'Code copied to clipboard',
                                                style: TextStyles.body(context)
                                                    .copyWith(
                                                      color: AppColor.white,
                                                    ),
                                              ),
                                              backgroundColor: AppColor.primary,
                                              duration: const Duration(
                                                seconds: 2,
                                              ),
                                            ),
                                          );
                                        },
                                        icon: Icon(
                                          Icons.copy,
                                          color: AppColor.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      Container(
                        height: ScreenSize.height,
                        width: ScreenSize.width,
                        decoration: BoxDecoration(
                          image: DecorationImage(
                            image: AssetImage(
                              Assets.assets.images.friends.friendBottom.path,
                            ),
                            fit: BoxFit.fill,
                          ),
                        ),
                        child: Padding(
                          padding: EdgeInsets.only(
                            top: ScreenSize.height * 0.07,
                          ),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: ScreenSize.width * 0.09,
                            ),
                            child: Column(
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    Container(
                                      margin: EdgeInsets.only(
                                        bottom: 5,
                                        left: 8,
                                      ),
                                      height: ScreenSize.height * 0.06,
                                      width: ScreenSize.width * 0.4,
                                      decoration: BoxDecoration(
                                        // color: Colors.red,
                                        image: DecorationImage(
                                          image: AssetImage(
                                            Assets
                                                .assets
                                                .images
                                                .friends
                                                .codeBtn
                                                .path,
                                          ),
                                          fit: BoxFit.contain,
                                        ),
                                      ),
                                      child: Center(
                                        child: AppText(
                                          "Code",
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      // ),
                                    ),

                                    Container(
                                      height: ScreenSize.height * 0.05,
                                      width: ScreenSize.width * 0.4,
                                      decoration: BoxDecoration(
                                        image: DecorationImage(
                                          image: AssetImage(
                                            Assets
                                                .assets
                                                .images
                                                .friends
                                                .rankingBtn
                                                .path,
                                          ),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                      child: Center(
                                        child: AppText(
                                          "Code Rankings",
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                Container(
                                  height: ScreenSize.height * 0.25,
                                  width: ScreenSize.width * 0.8,
                                  decoration: BoxDecoration(
                                    image: DecorationImage(
                                      image: AssetImage(
                                        Assets
                                            .assets
                                            .images
                                            .friends
                                            .imageBottom
                                            .path,
                                      ),
                                    ),
                                  ),
                                  child: GridView.builder(
                                    padding: EdgeInsets.only(
                                      top: ScreenSize.height * 0.04,
                                    ),
                                    itemCount: 4,
                                    gridDelegate:
                                        const SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: 2,
                                          crossAxisSpacing: 10,
                                          mainAxisSpacing: 10,
                                          childAspectRatio: 2.4,
                                        ),
                                    itemBuilder: (context, index) {
                                      return Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          AppGradientText(
                                            gradientType: AppGradientType.gold,
                                            fontSize: 20,
                                            fontWeight: FontWeight.w800,
                                            "0",
                                          ),
                                          const SizedBox(height: 6),
                                          AppText('200', fontSize: 10),
                                        ],
                                      );
                                    },
                                  ),
                                ),
                                Container(
                                  margin: EdgeInsets.only(bottom: 5, left: 8),
                                  height: ScreenSize.height * 0.06,
                                  width: ScreenSize.width * 0.4,
                                  decoration: BoxDecoration(
                                    // color: Colors.red,
                                    image: DecorationImage(
                                      image: AssetImage(
                                        Assets
                                            .assets
                                            .images
                                            .friends
                                            .codeBtn
                                            .path,
                                      ),
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                  child: Center(
                                    child: AppText(
                                      "Rules",
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  // ),
                                ),

                                AppText(
                                  "1. By using ADL VoiceChat, you agree to follow our community rules. Respect all users. No abuse, harassment, spam, or adult content. Users must be 18+. Violations may result in suspension or permanent ban.",
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                                AppSpacing.sizedBoxSm,
                                AppText(
                                  "2. ADL VoiceChat use karte hue aap hamare rules se agree karte hain. Respectful behaviour rakhein. Abuse, spam ya adult content allowed nahi hai. App sirf 18+ users ke liye hai. Rule break karne par account suspend ya ban ho sakta hai.",
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                                AppSpacing.sizedBoxSm,
                                AppText(
                                  "3. By using ADL VoiceChat, you agree to follow our community rules.\n"
                                  "4 .Respect all users. No abuse, harassment, spam, or adult content.\n"
                                  "5. Users must be 18+. Violations may result in suspension or permanent ban.",
                                ),
                                AppSpacing.sizedBoxSm,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Back Button Overlay
            SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  top: AppSpacing.sm,
                  left: AppSpacing.sm,
                ),
                child: AppBarBackButton(
                  btnBgColor: AppColor.white.withValues(alpha: 0.2),
                  btnColor: AppColor.white,
                ),
              ),
            ),

            // Fixed Bottom Sheet with Invite Button
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                child: GestureDetector(
                  onTap: _shareInviteLink,
                  child: Container(
                    height: ScreenSize.height * 0.09,
                    // width: ScreenSize.width*0.8,
                    padding: EdgeInsets.symmetric(
                      vertical: AppSpacing.md,
                      horizontal: AppSpacing.lg,
                    ),
                    decoration: BoxDecoration(
                      // color: Colors.red,
                      image: DecorationImage(
                        image: AssetImage(
                          Assets.assets.images.friends.inviteFriendBtn.path,
                        ),
                        fit: BoxFit.contain,
                      ),
                    ),
                    child: Align(
                      alignment: AlignmentGeometry.bottomCenter,
                      child: AppGradientText(
                        "Invite Friends",
                        fontSize: 18,
                        gradientType: AppGradientType.gold,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

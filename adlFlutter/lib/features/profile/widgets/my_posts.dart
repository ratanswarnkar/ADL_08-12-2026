import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/extensions/translation_extension.dart';
import '../../../core/localization/models/translation_keys.dart';
import '../../../core/routes/route_name.dart';
import '../../../core/utils/app_sizing.dart';
import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/color_const.dart';
import '../../../generated/assets.dart';
import '../../../shared/widgets/app_text.dart';
import '../../auth/models/user_data.dart';
import '../models/user_moment.dart';
import 'my_moment_tile.dart';

class MyFeedTab extends ConsumerWidget {
  const MyFeedTab({super.key, required this.user, required this.posts});

  final UserData? user;
  final List<UserMoment> posts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (user == null) {
      return _EmptyState(
        title: TranslationKeys.profileSignInToSeeMoments.tr(ref),
        message: '',
      );
    }

    if (posts.isEmpty) {
      return _EmptyState(
        title: TranslationKeys.profileNoMomentsYet.tr(ref),
        message: TranslationKeys.profileNoMomentsDescription.tr(ref),
      );
    }

    return ListView.separated(
      padding: EdgeInsets.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
        top: AppSpacing.lg,
        bottom: AppSpacing.bottomPad(context) + AppSpacing.lg,
      ),
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: posts.length,
      itemBuilder: (context, index) {
        final post = posts[index];
        final detailPayload = buildMomentDetailPayload(user!, post, ref);

        return MyMomentTile(
          user: user!,
          post: post,
          onTap: () =>
              context.push(RoutePath.postDetails, extra: detailPayload),
          onImageTap: (i) {
            detailPayload['image_index'] = index;
            context.push(RoutePath.postDetails, extra: detailPayload);
          },
        );
      },
      separatorBuilder: (_, __) => Divider(
        thickness: .5,
        height: 0,
        color: Colors.grey.withValues(alpha: .3),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.lg,
      ),
      width: ScreenSize.width,
      decoration: BoxDecoration(
        color: AppColor.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withValues(alpha: .2)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.lg,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppSpacing.sizedBoxSm,
              AppText(title, style: TextStyles.heading4(context)),
              if (message.isNotEmpty) ...[
                SizedBox(height: AppSpacing.xs),
                AppText(message, textAlign: TextAlign.center),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

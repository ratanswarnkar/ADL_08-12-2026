import 'dart:convert';
import 'package:grandMastii/core/localization/extensions/translation_extension.dart';
import 'package:grandMastii/core/localization/models/translation_keys.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/settings/providers/config_provider.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/local_user_provider.dart';

class ProfileTabContent extends ConsumerWidget {
  const ProfileTabContent({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(localUserProvider);

    return userAsync.when(
      data: (user) {
        if (user == null) {
          return Center(
            child: AppText(
              TranslationKeys.profileNoProfileData.tr(ref),
              style: TextStyles.body(context),
            ),
          );
        }

        final interests = _parseInterests(user.interestedIn, ref);

        return SingleChildScrollView(
          padding: EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (user.name != null || user.username != null) ...[
                _InfoSection(
                  title: TranslationKeys.profileInfoName.tr(ref),
                  value: user.name ?? user.username ?? '--',
                ),
                AppSpacing.sizedBoxMd,
              ],
              if (user.gender != null) ...[
                _InfoSection(title: TranslationKeys.profileInfoGender.tr(ref), value: _capitalize(user.gender!)),
                AppSpacing.sizedBoxMd,
              ],
              if (user.age != null) ...[
                _InfoSection(title: TranslationKeys.profileInfoAge.tr(ref), value: user.age!),
                AppSpacing.sizedBoxMd,
              ],
              if (user.dob != null) ...[
                _InfoSection(
                  title: TranslationKeys.profileInfoDateOfBirth.tr(ref),
                  value: (user.dob!).substring(0, 10),
                ),
                AppSpacing.sizedBoxMd,
              ],
              if (user.phone != null) ...[
                _InfoSection(title: TranslationKeys.profileInfoPhone.tr(ref), value: user.phone!),
                AppSpacing.sizedBoxMd,
              ],
              if (user.email != null && user.email!.isNotEmpty) ...[
                _InfoSection(title: TranslationKeys.profileInfoEmail.tr(ref), value: user.email!),
                AppSpacing.sizedBoxMd,
              ],
              if (interests.isNotEmpty) ...[
                _InfoSection(title: TranslationKeys.profileInfoInterests.tr(ref), value: interests.join(', ')),
                AppSpacing.sizedBoxMd,
              ],
              if (user.education != null && user.education!.isNotEmpty) ...[
                _InfoSection(title: TranslationKeys.profileInfoEducation.tr(ref), value: user.education!),
                AppSpacing.sizedBoxMd,
              ],
              if (user.spokenLanguage != null &&
                  user.spokenLanguage!.isNotEmpty) ...[
                _InfoSection(
                  title: TranslationKeys.profileInfoSpokenLanguage.tr(ref),
                  value: user.spokenLanguage!,
                ),
                AppSpacing.sizedBoxMd,
              ],
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(
        child: AppText(
          TranslationKeys.profileErrorLoadingProfile.tr(ref),
          style: TextStyles.body(context),
        ),
      ),
    );
  }

  List<String> _parseInterests(String? raw, WidgetRef ref) {
    if (raw == null || raw.isEmpty) return [];
    List<String> interestsList = [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      final interests = ref.read(interestsProvider);
      final listInt = list.map((e) => e.toString()).toList();
      for (var v in listInt) {
        for (var interest in interests) {
          if (interest.id.toString() == v) {
            interestsList.add(interest.interestName);
          }
        }
      }
      return interestsList;
    } catch (_) {
      return [];
    }
  }

  String _capitalize(String value) {
    if (value.isEmpty) return value;
    return value[0].toUpperCase() + value.substring(1).toLowerCase();
  }
}

class _InfoSection extends StatelessWidget {
  const _InfoSection({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: Colors.grey.withValues(alpha: .09)),
        gradient: LinearGradient(
          colors: [
            AppColor.activeBlue.withValues(alpha: .1),
            AppColor.primary.withValues(alpha: .2),
            AppColor.activeBlue.withValues(alpha: .3),
            AppColor.primary.withValues(alpha: .4),
          ],
          begin: AlignmentGeometry.topLeft,
          end: AlignmentGeometry.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            title,
            style: TextStyles.caption(context).copyWith(
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w600,
            ),
          ),
          AppSpacing.sizedBoxXs,
          AppText(
            value,
            style: TextStyles.body1(
              context,
            ).copyWith(color: AppColor.postTileBgDarkBlue, height: 1.5),
          ),
        ],
      ),
    );
  }
}

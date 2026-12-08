import 'dart:convert';

import 'package:grandMastii/core/localization/localization.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/extensions/translation_extension.dart';
import '../../../core/localization/models/translation_keys.dart';
import '../../../core/routes/route_name.dart';
import '../../../core/theme/back_ground_theme.dart';
import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/color_const.dart';
import '../../../core/utils/dob_formatter.dart';
import '../../../generated/assets.dart';
import '../../../shared/widgets/app_app_bar.dart';
import '../../../shared/widgets/app_text.dart';
import '../../../shared/widgets/cached_image.dart';
import '../../applied_effect/providers/applied_effect_provider.dart';
import '../../auth/models/user_data.dart';
import '../../vip/providers/vip_provider.dart';
import '../providers/local_user_provider.dart';
import '../widgets/avatar_options_sheet.dart';
import 'edit_dob_sheet.dart';

class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(localUserProvider);
    final accountTitle = TranslationKeys.profileAccount.tr(ref);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppAppBar(
        title: accountTitle,
        backgroundColor: Colors.transparent,
        textColor: AppColor.white,
      ),
      body: AppImageBackground(
        child: Padding(
          padding: EdgeInsets.only(top: 0),
          child: userAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stackTrace) => _ErrorState(
              message: error.toString(),
              onRetry: () {
                ref.invalidate(localUserProvider);
              },
            ),
            data: (user) {
              if (user == null) {
                return _EmptyState(
                  onReload: () {
                    ref.invalidate(localUserProvider);
                  },
                );
              }

              final completionProgress = _completionProgress(user);
              final completionPercent = (completionProgress * 100).round();

              return RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(localUserProvider);
                  await ref.read(localUserProvider.future);
                },
                child: ListView(
                  padding: EdgeInsets.only(
                    top: AppSpacing.lg,
                    bottom: AppSpacing.bottomPad(context),
                  ),
                  children: [
                    _ProfileHeader(
                      user: user,
                      completionPercent: completionPercent,
                      progress: completionProgress,
                    ),
                    AppSpacing.sizedBoxLg,
                    _ProfileSection(
                      title: 'Personal info',
                      children: [
                        _AccountRow(
                          label: 'Avatar',
                          value:
                              (user.avatarUrl != null &&
                                  user.avatarUrl!.isNotEmpty)
                              ? 'Change photo'
                              : 'Add photo',
                          onTap: () => _showAvatarOptions(context, ref, user),
                        ),
                        _AccountRow(
                          label: 'Gender',
                          value: user.gender?.isNotEmpty == true
                              ? _capitalize(user.gender!)
                              : 'Add gender',
                          onTap: () {},
                        ),
                        _AccountRow(
                          label: 'Nickname',
                          value: user.username ?? 'Add nickname',
                          onTap: () => _openEditName(context, user),
                        ),
                        _AccountRow(
                          label: 'Birthday',
                          value: DobFormatter.formatDob(user.dob),
                          onTap: () {
                            showModalBottomSheet(
                              backgroundColor: Colors.transparent,
                              context: context,
                              builder: (_) {
                                return EditDobSheet();
                              },
                            );
                          },
                        ),
                        // _AccountRow(
                        //   label: 'Interests',
                        //   // value: formattedInterests == '—'
                        //   //     ? 'Add interests'
                        //   //     : formattedInterests,
                        //   onTap: () => context.push(RoutePath.editInterests),
                        // ),
                        // _AccountRow(
                        //   label: 'Education',
                        //   value: user.education ?? 'Add education',
                        //   onTap: () => _openEditEducation(context, user),
                        // ),
                        _AccountRow(
                          label: 'School',
                          value: _getSchool(user),
                          showAddButton: _getSchool(user) == null,
                          onTap: () => _openEditSchool(context, user),
                          showChevron: _getSchool(user) != null,
                        ),
                        // _AccountRow(
                        //   label: 'Occupation',
                        //   value: _getOccupation(user),
                        //   showAddButton: _getOccupation(user) == null,
                        //   onTap: () => _openEditOccupation(context, user),
                        //   showChevron: _getOccupation(user) != null,
                        // ),
                        // _AccountRow(
                        //   label: 'Spoken Language',
                        //   value: user.spokenLanguage ?? 'Add language',
                        //   onTap: () => _openEditSpokenLanguage(context, user),
                        // ),
                        _AccountRow(
                          label: 'About me',
                          value: _getBio(user),
                          showAddButton: _getBio(user) == null,
                          onTap: () {
                            final bio = _getBio(user);
                            context.push(
                              '${RoutePath.editAboutMe}${bio != null ? '?bio=${Uri.encodeComponent(bio)}' : ''}',
                            );
                          },
                          showChevron: _getBio(user) != null,
                        ),
                      ],
                    ),
                    // Divider(color: Colors.grey.shade100, thickness: 10),
                    // AppSpacing.sizedBoxLg,
                    // if (profileQuestions.isNotEmpty)
                    //   _ProfileSection(
                    //     title: 'My answers',
                    //     children: profileQuestions
                    //         .map(
                    //           (question) => _AccountRow(
                    //             label: question.question,
                    //             showAddButton: true,
                    //             onTap: () {
                    //               context.push(
                    //                 '${RoutePath.editQuestionAnswer}?questionId=${question.questionId}',
                    //               );
                    //             },
                    //             showChevron: false,
                    //           ),
                    //         )
                    //         .toList(),
                    //   ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  void _openEditName(BuildContext context, UserData user) {
    final initial = user.username ?? user.name ?? '';
    context.push(RoutePath.editName, extra: initial);
  }

  void _openEditSchool(BuildContext context, UserData user) {
    final initial = _getSchool(user);
    context.push(RoutePath.editSchool, extra: initial);
  }

  Map<String, dynamic> _decodeUserSetting(UserData user) {
    if (user.userSetting == null || user.userSetting!.isEmpty) {
      return <String, dynamic>{};
    }
    try {
      return jsonDecode(user.userSetting!) as Map<String, dynamic>;
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  String? _getBio(UserData user) {
    final setting = _decodeUserSetting(user);
    final value = setting['bio'];
    return value is String && value.isNotEmpty ? value : null;
  }

  String? _getSchool(UserData user) {
    final setting = _decodeUserSetting(user);
    final value = setting['school'];
    return value is String && value.isNotEmpty ? value : null;
  }

  double _completionProgress(UserData user) {
    final userSetting = _decodeUserSetting(user);

    // Core profile fields
    final coreFields = <String?>[
      user.avatarUrl,
      user.gender,
      user.username,
      user.dob,
      user.interestedIn,
      user.education,
      user.spokenLanguage,
    ];

    // Fields from user settings (bio, occupation, school)
    final settingFields = <String?>[
      userSetting['bio'] as String?,
      userSetting['occupation'] as String?,
      userSetting['school'] as String?,
    ];

    // Combine all fields
    final allFields = [...coreFields, ...settingFields];

    final filled = allFields.where((value) {
      final trimmed = value?.trim();
      return trimmed != null && trimmed.isNotEmpty;
    }).length;

    if (allFields.isEmpty) return 0;
    return filled / allFields.length;
  }

  void _showAvatarOptions(BuildContext context, WidgetRef ref, UserData user) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return AvatarOptionsSheet(
          onUploadGif: () {
            sheetContext.pop();
            context.push(RoutePath.uploadGif);
          },
          onUploadPic: () {
            sheetContext.pop();
            context.push(RoutePath.uploadPicture);
          },
          onChangeAvatar: () async {
            sheetContext.pop();
            await context.push(RoutePath.editAvatar, extra: user.avatarUrl);
          },
          onAvatarHistory: () {
            sheetContext.pop();
            context.push(RoutePath.avatarHistory);
          },
        );
      },
    );
  }
}

String _capitalize(String value) {
  if (value.isEmpty) return value;
  return value[0].toUpperCase() + value.substring(1).toLowerCase();
}

class _ProfileHeader extends ConsumerWidget {
  const _ProfileHeader({
    required this.user,
    required this.completionPercent,
    required this.progress,
  });

  final UserData user;
  final int completionPercent;
  final double progress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final avtarSize = ScreenSize.width / 4;
    return Padding(
      padding: EdgeInsets.only(left: AppSpacing.md, right: AppSpacing.md),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                height: avtarSize + 15,
                width: avtarSize + 15,
                child: CircularProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  strokeWidth: 3,
                  backgroundColor: Colors.grey.shade700,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColor.white),
                ),
              ),
              SizedBox(
                height: avtarSize,
                width: avtarSize,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    (user.avatarUrl != null && user.avatarUrl!.isNotEmpty)
                        ? CachedCircleAvatar(
                            imageUrl: user.avatarUrl!,
                            radius: avtarSize / 2.4,
                            backgroundColor: AppColor.primary.withValues(
                              alpha: .15,
                            ),
                          )
                        : CircleAvatar(
                            radius: avtarSize / 2.4,
                            backgroundColor: AppColor.primary.withValues(
                              alpha: .15,
                            ),
                            child: Icon(
                              Icons.person,
                              size: 48,
                              color: AppColor.primary,
                            ),
                          ),
                    Builder(
                      builder: (context) {
                        final appliedFrameAsync = ref.watch(
                          appliedFrameForUserProvider(user),
                        );
                        String? frameUrl;

                        if (appliedFrameAsync.hasValue &&
                            appliedFrameAsync.value != null &&
                            appliedFrameAsync.value!.trim().isNotEmpty) {
                          frameUrl = appliedFrameAsync.value;
                        } else {
                          final vipLevelId = user.vipLevelId ?? 0;
                          if (vipLevelId > 0) {
                            frameUrl = ref
                                .read(vipProvider)
                                .getVIPFrameImage(vipLevelId);
                          }
                        }

                        return Positioned.fill(
                          child: Transform.scale(
                            scale: 1.4,
                            child:
                                frameUrl != null && frameUrl.trim().isNotEmpty
                                ? CachedImage(
                                    imageUrl: frameUrl,
                                    fit: BoxFit.contain,
                                  )
                                : Image.asset(
                                    Assets
                                        .assets
                                        .icons
                                        .myProfile
                                        .profileCircle
                                        .path,
                                    fit: BoxFit.contain,
                                  ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
          AppSpacing.sizedBoxSm,
          AppGradientText(
            '$completionPercent% complete',
            gradientType: AppGradientType.gold,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
          AppSpacing.sizedBoxSm,
          AppGradientText(
            'Complete your account info to attract more like-minded mates.',
            // style: subtitleStyle,
            textAlign: TextAlign.center,
            fontSize: AspectSize.scale(context, 13),
          ),
        ],
      ),
    );
  }
}

class _ProfileSection extends StatelessWidget {
  const _ProfileSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: AppSpacing.md, right: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            title,
            style: TextStyles.viewAllBtn(
              context,
            ).copyWith(color: Colors.black, fontWeight: FontWeight.normal),
          ),
          AppSpacing.sizedBoxSm,
          Container(
            padding: EdgeInsets.symmetric(horizontal: 9),
            decoration: BoxDecoration(
              color: AppColor.white,
              borderRadius: BorderRadius.circular(20),
              // border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              children: [
                for (int i = 0; i < children.length; i++) ...[
                  children[i],
                  if (i != children.length - 1)
                    Divider(
                      height: 1,
                      thickness: 1,
                      color: Colors.grey.shade500,
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountRow extends StatelessWidget {
  const _AccountRow({
    required this.label,
    this.value,
    this.showAddButton = false,
    this.showChevron = true,
    this.onTap,
  });

  final String label;
  final String? value;
  final bool showAddButton;
  final bool showChevron;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final labelStyle = TextStyles.body1(
      context,
    ).copyWith(fontWeight: FontWeight.w400);
    final valueStyle = TextStyles.body1(
      context,
    ).copyWith(color: Colors.grey.shade600);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(
          // horizontal: AppSpacing.md,
          vertical: AppSpacing.lg,
        ),
        child: Row(
          children: [
            Expanded(child: AppText(label, style: labelStyle)),
            if (showAddButton)
              const _AddButton()
            else ...[
              if (value != null)
                Expanded(
                  child: AppText(
                    value!,
                    style: valueStyle,
                    maxLines: 1,
                    textAlign: TextAlign.end,
                  ),
                ),
              if (showChevron)
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Icon(Icons.chevron_right, color: Colors.grey.shade400),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: const BoxDecoration(
        color: AppColor.primary,
        shape: BoxShape.circle,
      ),
      child: const Icon(Icons.add, size: 18, color: Colors.white),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onReload});

  final VoidCallback onReload;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.person_outline, size: 64, color: Colors.grey),
          AppSpacing.sizedBoxSm,
          AppText('No profile found locally', style: TextStyles.body(context)),
          AppSpacing.sizedBoxSm,
          TextButton(onPressed: onReload, child: const Text('Reload')),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.redAccent),
          AppSpacing.sizedBoxSm,
          AppText('Unable to load profile', style: TextStyles.body(context)),
          AppSpacing.sizedBoxXs,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: AppText(
              message,
              style: TextStyles.caption(context),
              textAlign: TextAlign.center,
            ),
          ),
          TextButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    );
  }
}

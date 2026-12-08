import 'package:grandMastii/core/localization/localization.dart';
import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/auth/providers/session_cache.dart';
import 'package:grandMastii/features/auth/providers/auth_provider.dart';
import 'package:grandMastii/features/settings/providers/config_provider.dart';
import 'package:grandMastii/features/settings/providers/cache_provider.dart';
import 'package:grandMastii/features/settings/providers/user_settings_provider.dart';
import 'package:grandMastii/features/settings/view/widgets/clear_cache_sheet.dart';
import 'package:grandMastii/features/settings/view/widgets/logout_sheet.dart';
import 'package:grandMastii/features/settings/view/widgets/notification_setting_sheet.dart';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/features/settings/view/widgets/who_can_chat_to_me_option_sheet.dart';
import 'package:grandMastii/features/settings/view/widgets/theme_selection_sheet.dart';
import 'package:grandMastii/core/theme/providers/theme_provider.dart';
import 'package:grandMastii/core/theme/models/app_theme.dart';
import 'package:grandMastii/core/theme/back_ground_theme.dart';
import 'package:grandMastii/shared/widgets/app_app_bar.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_client.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const List<String> _fallbackContentLanguages = [
    'English',
    'Hindi',
    'Arabic',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final configState = ref.watch(configControllerProvider);
    final settingsState = ref.watch(userSettingsControllerProvider);
    final userSettings = settingsState.settings;
    final isSavingSettings = settingsState.isSaving;
    final appConfig = configState.config != null
        ? configState.config!.appConfig.isNotEmpty
              ? configState.config!.appConfig.first
              : null
        : null;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppAppBar(
        title: TranslationKeys.settingsTitle.tr(ref),
        textColor: Colors.white,
        backgroundColor: Colors.transparent,
      ),
      body: AppImageBackground(
        child: Container(
          margin: EdgeInsetsGeometry.only(top: 0),
          child: ListView(
            padding: EdgeInsets.only(bottom: AppSpacing.bottomPad(context)),
            children: [
              if (isSavingSettings) const LinearProgressIndicator(minHeight: 2),
              if (settingsState.errorMessage != null)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.sm,
                  ),
                  child: AppText(
                    settingsState.errorMessage!,
                    style: TextStyles.body(context).copyWith(color: Colors.red),
                  ),
                ),
              Container(height: AppSpacing.md, color: Colors.transparent),
              _SettingsTile(
                title: TranslationKeys.settingsAccount.tr(ref),
                icon: CupertinoIcons.profile_circled,
                onTap: () => context.push(RoutePath.accountScreen),
              ),
              contentDivider(),
              _SettingsTile(
                title: TranslationKeys.settingsMatchSwitch.tr(ref),
                icon: Icons.toggle_off,
                subtitle: TranslationKeys.settingsMatchSwitchHint.tr(ref),
                trailing: Transform.scale(
                  scale: 1,
                  child: Switch.adaptive(
                    value: userSettings?.matchSwitch ?? true,
                    onChanged: (isSavingSettings || userSettings == null)
                        ? null
                        : (v) => _handleSettingUpdate(
                            context,
                            ref,
                            matchSwitch: v,
                            successKey: TranslationKeys.settingsPrivacyUpdated,
                          ),
                    activeColor: AppColor.primary,
                  ),
                ),
                onTap: null,
              ),

              sectionDivider(),
              Consumer(
                builder: (context, ref, child) {
                  final currentLocale = ref.watch(currentLocaleProvider);
                  return _SettingsTile(
                    title: TranslationKeys.settingsSystemLanguage.tr(ref),
                    subtitle: currentLocale.displayName,
                    icon: Icons.language,
                    onTap: () => context.push(RoutePath.systemLanguageScreen),
                  );
                },
              ),
              contentDivider(),
              Consumer(
                builder: (context, ref, child) {
                  final currentTheme = ref.watch(currentThemeProvider);
                  return _SettingsTile(
                    title: 'System Theme',
                    subtitle: currentTheme.displayName,
                    icon: Icons.palette_outlined,
                    onTap: () => _showThemeSelectionSheet(context, ref),
                  );
                },
              ),
              sectionDivider(),

              _SettingsTile(
                title: TranslationKeys.settingsPrivacyPolicy.tr(ref),
                icon: Icons.privacy_tip_outlined,
                onTap: () {},
                // onTap: () => _showHtmlContent(
                //   context,
                //   TranslationKeys.settingsPrivacyPolicy.tr(ref),
                //   appConfig!.privacyPolicy,
                // ),
              ),
              contentDivider(),
              _SettingsTile(
                title: TranslationKeys.settingsTermsConditions.tr(ref),
                icon: Icons.description_outlined,
                // onTap: () => _showHtmlContent(
                //   context,
                //   TranslationKeys.settingsTermsConditions.tr(ref),
                //   appConfig!.terms,
                // ),
                onTap: () {},
              ),
              contentDivider(),
              _SettingsTile(
                title: TranslationKeys.settingsAboutUs.tr(ref),
                icon: Icons.info_outline,
                onTap: () {},
                // onTap: () => _showHtmlContent(
                //   context,
                //   TranslationKeys.settingsAboutUs.tr(ref),
                //   appConfig!.about,
                // ),
              ),
              sectionDivider(),
              Consumer(
                builder: (context, ref, child) {
                  final cacheSizeAsync = ref.watch(cacheSizeProvider);
                  final isClearing = ref.watch(cacheClearingProvider);

                  return _SettingsTile(
                    title: TranslationKeys.settingsClearCache.tr(ref),
                    trailing: cacheSizeAsync.when(
                      data: (size) => AppText(
                        size,
                        fontSize: AspectSize.scale(context, 12),
                      ),
                      loading: () => AppText(
                        'Calculating...',
                        fontSize: AspectSize.scale(context, 12),
                      ),
                      error: (_, __) => AppText(
                        'Unknown',
                        fontSize: AspectSize.scale(context, 12),
                      ),
                    ),
                    icon: Icons.cleaning_services_outlined,
                    onTap: isClearing
                        ? null
                        : () => _confirmClearCache(context, ref),
                  );
                },
              ),

              sectionDivider(),
              GestureDetector(
                onTap: () => _confirmLogout(context, ref),
                child: Container(
                  alignment: AlignmentGeometry.center,
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                  color: Colors.transparent,
                  child: AppText(
                    TranslationKeys.settingsLogOut.tr(ref),
                    style: TextStyles.body(context).copyWith(color: Colors.red),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showHtmlContent(
    BuildContext context,
    String title,
    String htmlContent,
  ) {
    context.push(
      RoutePath.htmlContentView,
      extra: {'title': title, 'content': htmlContent},
    );
  }

  String _pushNotificationLabel(WidgetRef ref, String? value) {
    switch (value) {
      case 'only_message_moments_and_interaction':
        return TranslationKeys.settingsPushMessagesMoments.tr(ref);
      case 'only_message':
        return TranslationKeys.settingsPushMessagesOnly.tr(ref);
      case 'no':
        return TranslationKeys.settingsPushNone.tr(ref);
      case 'all':
      default:
        return TranslationKeys.settingsPushAll.tr(ref);
    }
  }

  String _whoCanChatLabel(WidgetRef ref, String? value) {
    switch (value) {
      case 'followers':
        return TranslationKeys.settingsWhoOptionFollowers.tr(ref);
      case 'none':
        return TranslationKeys.settingsWhoOptionNone.tr(ref);
      case 'every':
      default:
        return TranslationKeys.settingsWhoOptionEvery.tr(ref);
    }
  }

  Future<void> _handleSettingUpdate(
    BuildContext context,
    WidgetRef ref, {
    bool? matchSwitch,
    bool? preventFollowingRoom,
    String? whoCanChatToMe,
    bool? mysteriousVisitor,
    String? pushNotification,
    bool? inAppNotification,
    String? contentLanguage,
    String? successKey,
  }) async {
    final controller = ref.read(userSettingsControllerProvider.notifier);
    final success = await controller.updateSettings(
      matchSwitch: matchSwitch,
      preventFollowingRoom: preventFollowingRoom,
      whoCanChatToMe: whoCanChatToMe,
      mysteriousVisitor: mysteriousVisitor,
      pushNotification: pushNotification,
      inAppNotification: inAppNotification,
      contentLanguage: contentLanguage,
    );

    if (!context.mounted) return;

    if (success) {
      if (successKey != null) {
        // showSuccessMessage(context, successKey.tr(ref));
      }
    } else {
      final error =
          ref.read(userSettingsControllerProvider).errorMessage ??
          'Failed to update settings';
      showErrorMessage(context, error);
    }
  }

  Future<void> _showWhoCanChatSheet(BuildContext context, WidgetRef ref) async {
    final state = ref.read(userSettingsControllerProvider);
    final current = state.settings?.whoCanChatToMe ?? 'every';
    final options = [
      SheetOption(
        label: TranslationKeys.settingsWhoOptionEvery.tr(ref),
        value: 'every',
      ),
      SheetOption(
        label: TranslationKeys.settingsWhoOptionFollowers.tr(ref),
        value: 'followers',
      ),
      SheetOption(
        label: TranslationKeys.settingsWhoOptionNone.tr(ref),
        value: 'none',
      ),
    ];

    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => OptionSelectionSheet(
        title: TranslationKeys.settingsWhoCanChatToMe.tr(ref),
        options: options,
        selectedValue: current,
      ),
    );

    if (selected == null || selected == current || !context.mounted) return;

    await _handleSettingUpdate(
      context,
      ref,
      whoCanChatToMe: selected,
      successKey: TranslationKeys.settingsWhoUpdated,
    );
  }

  // ignore: unused_element
  Future<void> _showContentLanguageSheet(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final state = ref.read(userSettingsControllerProvider);
    final currentLanguage =
        state.settings?.contentLanguage ??
        TranslationKeys.settingsContentLanguageHint.tr(ref);
    final languages = ref.read(languagesProvider);

    final options =
        (languages.isNotEmpty
                ? languages.map((language) => language.name).toList()
                : _fallbackContentLanguages)
            .map((name) => SheetOption(label: name, value: name))
            .toList();

    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => OptionSelectionSheet(
        title: TranslationKeys.settingsContentLanguage.tr(ref),
        options: options,
        selectedValue: currentLanguage,
      ),
    );

    if (selected == null || selected == currentLanguage || !context.mounted) {
      return;
    }

    await _handleSettingUpdate(
      context,
      ref,
      contentLanguage: selected,
      successKey: TranslationKeys.settingsContentLanguageUpdated,
    );
  }

  Widget sectionDivider() {
    return SizedBox(height: AppSpacing.sm);
  }

  Widget contentDivider() {
    return Divider(
      height: 0,
      color: AppColor.bottomNavDarkBg,
      thickness: .4,
      indent: AppSpacing.md,
      endIndent: AppSpacing.lg,
    );
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final shouldLogout = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return LogoutConfirmationSheet(
          onCancel: () => Navigator.of(sheetContext).pop(false),
          onConfirm: () => Navigator.of(sheetContext).pop(true),
        );
      },
    );

    if (shouldLogout != true) return;

    final controller = ref.read(authControllerProvider.notifier);
    controller.setContext(context);
    await controller.signOut();

    invalidateUserSessionCaches(ref);

    if (!context.mounted) return;
    context.go(RoutePath.intro);
  }

  Future<void> _confirmClearCache(BuildContext context, WidgetRef ref) async {
    final shouldClear = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return ClearCacheConfirmationSheet(
          onCancel: () => Navigator.of(sheetContext).pop(false),
          onConfirm: () => Navigator.of(sheetContext).pop(true),
        );
      },
    );

    if (shouldClear != true) return;

    final notifier = ref.read(cacheClearingProvider.notifier);
    final success = await notifier.clearCache();

    if (!context.mounted) return;

    if (success) {
      showSuccessMessage(context, 'Cache cleared successfully');
    } else {
      showErrorMessage(context, 'Failed to clear cache');
    }
  }

  void _showThemeSelectionSheet(BuildContext context, WidgetRef ref) {
    final currentTheme = ref.read(currentThemeProvider);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => ThemeSelectionSheet(currentTheme: currentTheme),
    );
  }
}

class SheetOption {
  const SheetOption({required this.label, required this.value});

  final String label;
  final String value;
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.title,
    required this.icon,
    required this.onTap,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: Colors.white,
      shape: OutlineInputBorder(
        borderRadius: BorderRadius.circular(0),
        borderSide: BorderSide.none,
      ),
      child: ListTile(
        contentPadding: EdgeInsets.only(
          left: AppSpacing.md,
          right: AppSpacing.lg,
          top: AppSpacing.sm,
          bottom: AppSpacing.sm,
        ),
        leading: Icon(icon, color: theme.colorScheme.onSurface),
        title: AppText(title, color: Colors.black, fontWeight: FontWeight.w700),
        subtitle: subtitle != null
            ? AppText(subtitle!, fontSize: 12, color: Colors.black)
            : null,
        trailing:
            trailing ?? Icon(Icons.chevron_right, color: Colors.grey.shade300),
        onTap: onTap,
      ),
    );
  }
}

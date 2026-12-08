import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/features/start_up/widgets/app_logo.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../provider/server_down_provider.dart';

class ServerDownScreen extends ConsumerStatefulWidget {
  const ServerDownScreen({super.key});

  @override
  ConsumerState<ServerDownScreen> createState() => _ServerDownScreenState();
}

class _ServerDownScreenState extends ConsumerState<ServerDownScreen> {
  @override
  void initState() {
    super.initState();
    // Automatically check server status when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(serverDownProvider.notifier).checkServerStatus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final provider = ref.watch(serverDownProvider);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // App Logo
              // const AppLogoWidget(),
              // AppSpacing.sizedBoxLg,

              // Server Down Icon
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: colorScheme.error.withValues(alpha:0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.cloud_off_outlined,
                  size: 64,
                  color: colorScheme.error,
                ),
              ),
              AppSpacing.sizedBoxLg,

              // Title
              AppText(
                'Server Unavailable',
                style: TextStyles.heading2(context).copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
              AppSpacing.sizedBoxMd,

              // Description
              AppText(
                'Our servers are currently undergoing maintenance or experiencing high traffic. Please try again in a few moments.',
                style: TextStyles.body(context).copyWith(
                  color:
                      textTheme.bodyMedium?.color?.withValues(alpha:0.7) ??
                      colorScheme.onSurface.withValues(alpha:0.7),
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              AppSpacing.sizedBoxXl,

              // Try Again Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: provider.isChecking
                      ? null
                      : () => ref
                            .read(serverDownProvider.notifier)
                            .checkServerStatus(),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: colorScheme.primary,
                    foregroundColor: colorScheme.onPrimary,
                    disabledBackgroundColor: colorScheme.primary.withValues(alpha:
                      0.6,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: provider.isChecking
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  colorScheme.onPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            AppText(
                              'Checking...',
                              style: TextStyles.button(context),
                            ),
                          ],
                        )
                      : AppText('Try Again', style: TextStyles.button(context)),
                ),
              ),

              // Additional Info
              if (provider.lastCheckedAt != null)
                Padding(
                  padding: const EdgeInsets.only(top: 24.0),
                  child: AppText(
                    'Last checked: ${provider.lastCheckedAt}',
                    style: TextStyles.caption(context).copyWith(
                      color:
                          textTheme.bodySmall?.color?.withValues(alpha:0.5) ??
                          colorScheme.onSurface.withValues(alpha:0.5),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

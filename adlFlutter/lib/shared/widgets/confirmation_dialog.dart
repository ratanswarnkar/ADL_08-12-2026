import 'dart:ui';

import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';
import '../../core/utils/app_spacing.dart';
import '../../core/utils/app_text_styles.dart';
import 'app_text.dart';

class IOSConfirmationDialog extends StatelessWidget {
  final String title;
  final String message;
  final String? confirmText;
  final String? cancelText;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;
  final bool isDestructive;

  const IOSConfirmationDialog({
    super.key,
    required this.title,
    required this.message,
    this.confirmText,
    this.cancelText,
    this.onConfirm,
    this.onCancel,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
              ),
              child: Column(
                children: [
                  // Warning Icon for destructive actions
                  if (isDestructive) ...[
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        CupertinoIcons.exclamationmark_triangle,
                        color: Colors.red,
                        size: 30,
                      ),
                    ),
                    AppSpacing.sizedBoxMd,
                  ],

                  AppText(
                    title,
                    style: TextStyles.body(context).copyWith(
                      fontWeight: FontWeight.w600,
                      color: isDestructive
                          ? Colors.red
                          : theme.colorScheme.onSurface,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  AppSpacing.sizedBoxMd,
                  AppText(
                    message,
                    style: TextStyles.viewAllBtn(context).copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            // Divider
            Divider(
              height: 1,
              color: theme.colorScheme.outline.withValues(alpha: 0.2),
            ),

            // Buttons
            Row(
              children: [
                // Cancel Button
                Expanded(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        // context.pop(false);
                        onCancel?.call();
                      },
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(16),
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.md,
                        ),
                        child: AppText(
                          cancelText ?? 'Cancel',
                          style: TextStyles.body1(context).copyWith(
                            color: theme.disabledColor,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                ),

                // Vertical Divider
                Container(
                  width: 1,
                  height: 50,
                  color: theme.colorScheme.outline.withValues(alpha: 0.2),
                ),

                // Confirm Button
                Expanded(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        context.pop(true);
                        onConfirm?.call();
                      },
                      borderRadius: const BorderRadius.only(
                        bottomRight: Radius.circular(16),
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.md,
                        ),
                        child: AppText(
                          confirmText ?? 'Confirm',
                          style: TextStyles.body1(context).copyWith(
                            color: isDestructive
                                ? Colors.red
                                : theme.colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Extension to show confirmation dialog
extension IOSConfirmationDialogExtension on BuildContext {
  Future<bool?> showIOSConfirmationDialog({
    required String title,
    required String message,
    String? confirmText,
    String? cancelText,
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
    bool isDestructive = false,
    bool isDismissible = true,
  }) async {
    return showDialog(
      context: this,
      barrierDismissible: isDismissible,
      builder: (context) => IOSConfirmationDialog(
        title: title,
        message: message,
        confirmText: confirmText,
        cancelText: cancelText,
        onConfirm: onConfirm,
        onCancel: onCancel,
        isDestructive: isDestructive,
      ),
    );
  }
}

class IOSInfoDialog extends StatelessWidget {
  final String title;
  final String message;
  final String? confirmText;
  final String? cancelText;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;
  final bool isDestructive;
  final bool isDismissible;

  const IOSInfoDialog({
    super.key,
    required this.title,
    required this.message,
    this.confirmText,
    this.cancelText,
    this.onConfirm,
    this.onCancel,
    this.isDestructive = false,
    this.isDismissible = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PopScope(
      canPop: isDismissible,
      onPopInvokedWithResult: (didPop, result) {
        // If dialog is not dismissible and back button was pressed, trigger onConfirm
        if (!isDismissible && !didPop && onConfirm != null) {
          onConfirm!();
        }
      },
      child: Dialog(
        backgroundColor: Colors.transparent,

        child: Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                ),
                child: Column(
                  children: [
                    // Warning Icon for destructive actions
                    if (isDestructive) ...[
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          CupertinoIcons.exclamationmark_triangle,
                          color: Colors.red,
                          size: 30,
                        ),
                      ),
                      AppSpacing.sizedBoxMd,
                    ],

                    AppText(
                      title,
                      style: TextStyles.body(context).copyWith(
                        fontWeight: FontWeight.w600,
                        color: isDestructive
                            ? Colors.red
                            : theme.colorScheme.onSurface,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    AppSpacing.sizedBoxMd,
                    AppText(
                      message,
                      style: TextStyles.viewAllBtn(context).copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.7,
                        ),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              // Divider
              Divider(
                height: 1,
                color: theme.colorScheme.outline.withValues(alpha: 0.2),
              ),

              // Buttons
              Row(
                children: [
                  // Confirm Button
                  Expanded(
                    child: Material(
                      color: Colors.white,
                      shape: OutlineInputBorder(
                        borderSide: BorderSide.none,
                        borderRadius: const BorderRadius.only(
                          bottomRight: Radius.circular(16),
                          bottomLeft: Radius.circular(16),
                        ),
                      ),
                      child: InkWell(
                        onTap: () {
                          onConfirm?.call();
                        },
                        // borderRadius: const BorderRadius.only(
                        //   bottomRight: Radius.circular(16),
                        // ),
                        borderRadius: const BorderRadius.horizontal(
                          left: Radius.circular(16),
                          right: Radius.circular(16),
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.md,
                          ),
                          child: AppText(
                            confirmText ?? 'Confirm',
                            style: TextStyles.body1(context).copyWith(
                              color: isDestructive
                                  ? Colors.red
                                  : theme.colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Extension to show confirmation dialog
extension IOSInfoDialogExtension on BuildContext {
  Future<bool?> showIOSInfoDialog({
    required String title,
    required String message,
    String? confirmText,
    String? cancelText,
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
    bool isDestructive = false,
    bool isDismissible = true,
  }) async {
    return showDialog(
      context: this,
      barrierDismissible: isDismissible,
      builder: (context) => IOSInfoDialog(
        title: title,
        message: message,
        confirmText: confirmText,
        cancelText: cancelText,
        onConfirm: onConfirm,
        onCancel: onCancel,
        isDestructive: isDestructive,
        isDismissible: isDismissible,
      ),
    );
  }
}

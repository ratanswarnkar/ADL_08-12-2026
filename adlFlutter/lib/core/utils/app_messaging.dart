import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

void showAppSnackBar(
  BuildContext context, {
  required String message,
  Color? backgroundColor,
  Duration duration = const Duration(seconds: 1),
  IconData? icon,
  Color? iconColor,
}) {
  // Check if context is still valid
  if (!context.mounted) return;

  final theme = Theme.of(context);
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Row(
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              color: iconColor ?? theme.colorScheme.onPrimary,
              size: 20,
            ),
            const SizedBox(width: 8),
          ],
          Expanded(child: Text(message)),
        ],
      ),
      duration: duration,
      backgroundColor: backgroundColor ?? theme.colorScheme.primary,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}

/// ✅ Presets
void showSuccessMessage(BuildContext context, String message) {
  final theme = Theme.of(context);
  showAppSnackBar(
    context,
    message: message,
    backgroundColor: theme.colorScheme.primary,
    icon: CupertinoIcons.check_mark_circled_solid,
    iconColor: theme.colorScheme.onPrimary,
  );
}

void showInfoMessage(BuildContext context, String message) {
  showAppSnackBar(
    context,
    message: message,
    backgroundColor: Colors.orange.shade600,
    icon: CupertinoIcons.info_circle_fill,
    iconColor: Colors.white,
  );
}

void showErrorMessage(BuildContext context, String message) {
  showAppSnackBar(
    context,
    message: message,
    backgroundColor: Colors.blue.shade700,
    icon: CupertinoIcons.clear_circled_solid,
    iconColor: Colors.white,
  );
}

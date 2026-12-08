import 'package:grandMastii/shared/widgets/app_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';

import '../../../../core/utils/app_spacing.dart';
import '../../../../core/utils/app_text_styles.dart';

class HtmlViewerScreen extends StatelessWidget {
  const HtmlViewerScreen({
    super.key,
    required this.title,
    required this.htmlContent,
  });

  final String title;
  final String htmlContent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppAppBar(title: title),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: SelectionArea(
          child: _buildHtmlContent(context, theme, htmlContent),
        ),
      ),
    );
  }

  Widget _buildHtmlContent(
    BuildContext context,
    ThemeData theme,
    String htmlContent,
  ) {
    return Html(
      data: htmlContent,
      style: {
        "body": Style(
          margin: Margins.zero,
          padding: HtmlPaddings.zero,
          fontSize: FontSize(AspectSize.scale(context, 10)),
          color: theme.colorScheme.onSurface,
          lineHeight: const LineHeight(1.5),
        ),
        "h1": Style(
          fontSize: FontSize(AspectSize.scale(context, 15)),
          fontWeight: FontWeight.bold,
          color: theme.colorScheme.onSurface,
          margin: Margins.only(bottom: 16),
        ),
        "h2": Style(
          fontSize: FontSize(AspectSize.scale(context, 13)),
          fontWeight: FontWeight.bold,
          color: theme.colorScheme.onSurface,
          margin: Margins.only(bottom: 12),
        ),
        "h3": Style(
          fontSize: FontSize(AspectSize.scale(context, 11)),
          fontWeight: FontWeight.bold,
          color: theme.colorScheme.onSurface,
          margin: Margins.only(bottom: 8),
        ),
        "p": Style(
          fontSize: FontSize(AspectSize.scale(context, 10)),
          color: theme.colorScheme.onSurface.withValues(alpha:0.8),
          margin: Margins.only(bottom: 12),
        ),
        "ul": Style(margin: Margins.only(bottom: 12)),
        "li": Style(
          fontSize: FontSize(AspectSize.scale(context, 10)),
          color: theme.colorScheme.onSurface.withValues(alpha:0.8),
          margin: Margins.only(bottom: 4),
        ),
        "strong": Style(
          fontWeight: FontWeight.bold,
          color: theme.colorScheme.onSurface,
        ),
      },
    );
  }
}

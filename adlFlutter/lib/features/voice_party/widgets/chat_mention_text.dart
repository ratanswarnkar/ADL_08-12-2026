import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:grandMastii/core/utils/color_const.dart';

/// Renders chat text with highlighted @mentions. Tappable when [taggedUserId] matches.
class ChatMentionText extends StatefulWidget {
  const ChatMentionText({
    super.key,
    required this.text,
    required this.baseStyle,
    this.taggedUserId,
    this.taggedUserName,
    this.onMentionTap,
  });

  final String text;
  final TextStyle baseStyle;
  final int? taggedUserId;
  final String? taggedUserName;
  final void Function(int userId)? onMentionTap;

  @override
  State<ChatMentionText> createState() => _ChatMentionTextState();
}

class _ChatMentionTextState extends State<ChatMentionText> {
  final List<TapGestureRecognizer> _recognizers = [];

  @override
  void dispose() {
    for (final r in _recognizers) {
      r.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _recognizers.clear();

    final mentionStyle = widget.baseStyle.copyWith(
      color: AppColor.gold,
      fontWeight: FontWeight.w700,
      decoration: TextDecoration.underline,
      decorationColor: AppColor.gold.withValues(alpha: 0.6),
    );

    final spans = <InlineSpan>[];
    final regex = RegExp(r'@(\S+)');
    var lastEnd = 0;

    for (final match in regex.allMatches(widget.text)) {
      if (match.start > lastEnd) {
        spans.add(
          TextSpan(
            text: widget.text.substring(lastEnd, match.start),
            style: widget.baseStyle,
          ),
        );
      }

      final mentionLabel = match.group(0)!;
      final mentionName = match.group(1)!;
      final isKnownMention = widget.taggedUserId != null &&
          widget.taggedUserName != null &&
          widget.taggedUserName!.trim().isNotEmpty &&
          mentionName.toLowerCase() ==
              widget.taggedUserName!.trim().toLowerCase();

      TapGestureRecognizer? recognizer;
      if (isKnownMention && widget.onMentionTap != null) {
        final userId = widget.taggedUserId!;
        recognizer = TapGestureRecognizer()
          ..onTap = () => widget.onMentionTap!(userId);
        _recognizers.add(recognizer);
      }

      spans.add(
        TextSpan(
          text: mentionLabel,
          style: isKnownMention ? mentionStyle : mentionStyle.copyWith(
            decoration: TextDecoration.none,
            fontWeight: FontWeight.w600,
          ),
          recognizer: recognizer,
        ),
      );
      lastEnd = match.end;
    }

    if (lastEnd < widget.text.length) {
      spans.add(
        TextSpan(
          text: widget.text.substring(lastEnd),
          style: widget.baseStyle,
        ),
      );
    }

    if (spans.isEmpty) {
      return Text(widget.text, style: widget.baseStyle);
    }

    return RichText(
      text: TextSpan(children: spans),
    );
  }
}

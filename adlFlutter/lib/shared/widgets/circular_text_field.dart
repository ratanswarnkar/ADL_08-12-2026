import 'package:flutter/material.dart';

import '../../core/utils/app_spacing.dart';
import '../../core/utils/app_text_styles.dart';
import '../../core/utils/color_const.dart';
import 'app_text.dart';

class CircularInput extends StatelessWidget {
  const CircularInput({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.maxLength,
    this.shouldShowInnerCount = true,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final int maxLength;
  final bool shouldShowInnerCount;

  @override
  Widget build(BuildContext context) {
    final borderStyle = OutlineInputBorder(
      borderRadius: BorderRadius.circular(50),
      borderSide: BorderSide.none,
    );
    final theme = Theme.of(context);
    return TextField(
      controller: controller,
      onChanged: (value) {
        if (value.characters.length > maxLength) {
          controller.text = value.characters.take(maxLength).toString();
          controller.selection = TextSelection.collapsed(offset: maxLength);
          onChanged(controller.text);
        } else {
          onChanged(value);
        }
      },
      decoration: InputDecoration(
        fillColor: Colors.white,
        suffixIcon: shouldShowInnerCount
            ? AppText(
          padding: EdgeInsets.only(top: AppSpacing.md, right: AppSpacing.md),
          'Random',
          style: TextStyles.caption(
            context,
          ).copyWith(color:AppColor.primary),
        )
            : null,

        hintText: 'Please enter room name',
        border: borderStyle,
        enabledBorder: borderStyle,
        focusedBorder: borderStyle,
        hintStyle: TextStyles.body(
          context,
        ).copyWith(color: theme.colorScheme.onSurface.withValues(alpha:0.4)),
      ),
    );
  }
}
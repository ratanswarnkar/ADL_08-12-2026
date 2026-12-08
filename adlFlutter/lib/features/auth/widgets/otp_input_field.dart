import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class OtpInputField extends StatelessWidget {
  const OtpInputField({
    super.key,
    required this.controller,
    required this.focusNode,
    this.onCompleted,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String>? onCompleted;

  @override
  Widget build(BuildContext context) {
    final otp = controller.text;
    final digits = otp.padRight(4);

    return Stack(
      // mainAxisSize: MainAxisSize.min,
      children: [
        Center(
          child: GestureDetector(
            onTap: () => focusNode.requestFocus(),
            child: SizedBox(
              width: ScreenSize.width * 0.8,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(4, (index) {
                  final isActive = otp.length == index;
                  final showCursor = otp.length == index && otp.length < 4;
                  return _OtpDigitBox(
                    value: digits[index],
                    isActive: isActive,
                    showCursor: showCursor,
                  );
                }),
              ),
            ),
          ),
        ),
        SizedBox(height: AppSpacing.lg),
        _HiddenOtpField(
          controller: controller,
          focusNode: focusNode,
          onCompleted: onCompleted,
        ),
      ],
    );
  }
}

class _HiddenOtpField extends StatelessWidget {
  const _HiddenOtpField({
    required this.controller,
    required this.focusNode,
    this.onCompleted,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String>? onCompleted;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 0,
      child: TextField(
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
        controller: controller,
        focusNode: focusNode,
        keyboardType: TextInputType.number,
        maxLength: 4,
        cursorOpacityAnimates: true,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(4),
        ],
        style: TextStyle(color: Colors.transparent),
        cursorColor: Colors.transparent,
        onChanged: (value) {
          if (value.length == 4) {
            onCompleted?.call(value);
          }
        },
        decoration: const InputDecoration(
          isCollapsed: true,
          border: InputBorder.none,
          counterText: '',
          contentPadding: EdgeInsets.zero,
          enabledBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
        ),
      ),
    );
  }
}

class _OtpDigitBox extends StatelessWidget {
  const _OtpDigitBox({
    required this.value,
    required this.isActive,
    required this.showCursor,
  });

  final String value;
  final bool isActive;
  final bool showCursor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final display = value.trim().isEmpty ? '' : value;

    return Container(
      width: 66,
      height: 68,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: theme.colorScheme.surfaceVariant.withValues(alpha: 0.45),
        border: Border.all(
          color: isActive ? theme.colorScheme.onPrimary : Colors.transparent,
          width: 1.4,
        ),
      ),
      alignment: Alignment.center,
      child: showCursor
          ? Container(
              width: 2,
              height: 28,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                borderRadius: BorderRadius.circular(2),
              ),
            )
          : AppText(
              display,
              style: TextStyles.heading2(
                context,
              ).copyWith(color: theme.colorScheme.onSurface),
            ),
    );
  }
}

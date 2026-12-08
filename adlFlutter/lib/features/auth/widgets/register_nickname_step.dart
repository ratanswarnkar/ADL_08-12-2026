import 'package:grandMastii/core/localization/localization.dart';
import 'package:grandMastii/core/utils/app_labels.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/register_provider.dart';

class RegisterNicknameStep extends ConsumerStatefulWidget {
  const RegisterNicknameStep({
    super.key,
    required this.avatarUrl,
    required this.nickname,
    required this.onNicknameChanged,
    required this.onNext,
    required this.isSubmitEnabled,
    required this.isPhoneRegistration,
    this.maxLength = 30,
    this.isLoading = false,
  });

  final String? avatarUrl;
  final String? nickname;
  final ValueChanged<String> onNicknameChanged;
  final VoidCallback onNext;
  final bool isSubmitEnabled;
  final bool isPhoneRegistration;
  final int maxLength;
  final bool isLoading;

  @override
  ConsumerState<RegisterNicknameStep> createState() =>
      _RegisterNicknameStepState();
}

class _RegisterNicknameStepState extends ConsumerState<RegisterNicknameStep> {
  late final TextEditingController _controller;
  late final TextEditingController _passwordController;

  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.nickname ?? '');
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final avatarSize = ScreenSize.width / 3.5;

    final phone = ref.read(registerControllerProvider.notifier).phoneNumber;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xl,
      ),
      child: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: AppSpacing.xl),

            /// AVATAR
            _AvatarDisplay(size: avatarSize, imageUrl: widget.avatarUrl),

            SizedBox(height: AppSpacing.lg),

            /// TITLE
            AppText(
              TranslationKeys.authEverybodyCallMe.tr(ref),
              style: TextStyles.heading3(
                context,
              ).copyWith(color: AppColor.white),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: AppSpacing.lg),

            /// NICKNAME
            NicknameInput(
              controller: _controller,
              onChanged: widget.onNicknameChanged,
              maxLength: widget.maxLength,
              ref: ref,
              isEnabled: !widget.isLoading,
            ),

            SizedBox(height: 16),

            if (widget.isPhoneRegistration) ...[
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 20,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(50),
                ),
                child: Row(
                  children: [
                    Icon(Icons.phone, color: AppColor.gold, size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AppText(
                        phone ?? "No number",
                        style: TextStyles.body(
                          context,
                        ).copyWith(color: AppColor.white),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                style: TextStyles.body(context).copyWith(color: Colors.black),
                decoration: InputDecoration(
                  hintText: "Create Password",
                  prefixIcon: Icon(Icons.lock, color: Colors.grey),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                      color: Colors.grey,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade200,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(50),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: AppText(
                  "Password must be at least 6 characters",
                  style: TextStyles.caption(
                    context,
                  ).copyWith(color: Colors.grey),
                ),
              ),
            ],

            SizedBox(height: ScreenSize.height / 4),

            /// ✅ SUBMIT BUTTON
            AppButton(
              color: theme.hintColor,
              text: TranslationKeys.authLetsJoinInApp
                  .tr(ref)
                  .replaceAll('{0}', Label.appName),
              icon: Icons.arrow_forward,
              iconAlign: 'right',
              isEnabled: widget.isSubmitEnabled && !widget.isLoading,
              isLoading: widget.isLoading,
              width: double.infinity,
              onPressed: widget.isSubmitEnabled && !widget.isLoading
                  ? () {
                      if (widget.isPhoneRegistration) {
                        final password = _passwordController.text.trim();
                        if (password.length < 6) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                "Password must be at least 6 characters",
                              ),
                            ),
                          );
                          return;
                        }

                        final controller = ref.read(
                          registerControllerProvider.notifier,
                        );
                        controller.setPassword(password);
                      }
                      widget.onNext();
                    }
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

// class RegisterNicknameStep extends ConsumerStatefulWidget {
//   const RegisterNicknameStep({
//     super.key,
//     required this.avatarUrl,
//     required this.nickname,
//     required this.onNicknameChanged,
//     required this.onNext,
//     required this.isSubmitEnabled,
//     this.maxLength = 30,
//     this.isLoading = false,
//   });
//
//   final String? avatarUrl;
//   final String? nickname;
//   final ValueChanged<String> onNicknameChanged;
//   final VoidCallback onNext;
//   final bool isSubmitEnabled;
//   final int maxLength;
//   final bool isLoading;
//
//   @override
//   ConsumerState<RegisterNicknameStep> createState() =>
//       _RegisterNicknameStepState();
// }
//
// class _RegisterNicknameStepState extends ConsumerState<RegisterNicknameStep> {
//   late final TextEditingController _controller;
//   late final TextEditingController _passwordController;
//
//   @override
//   void initState() {
//     super.initState();
//     _controller = TextEditingController(text: widget.nickname ?? '');
//     _passwordController = TextEditingController();
//   }
//
//   @override
//   void didUpdateWidget(covariant RegisterNicknameStep oldWidget) {
//     super.didUpdateWidget(oldWidget);
//     if ((widget.nickname ?? '') != _controller.text) {
//       _controller.value = TextEditingValue(
//         text: widget.nickname ?? '',
//         selection: TextSelection.collapsed(
//           offset: (widget.nickname ?? '').length,
//         ),
//       );
//     }
//   }
//
//   @override
//   void dispose() {
//     _controller.dispose();
//     _passwordController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final avatarSize = ScreenSize.width / 3.5;
//
//     return Padding(
//       padding: EdgeInsets.symmetric(
//         horizontal: AppSpacing.lg,
//         vertical: AppSpacing.xl,
//       ),
//       child: SingleChildScrollView(
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.center,
//           mainAxisAlignment: MainAxisAlignment.start,
//           children: [
//             SizedBox(height: AppSpacing.xl),
//             _AvatarDisplay(size: avatarSize, imageUrl: widget.avatarUrl),
//             SizedBox(height: AppSpacing.lg),
//             AppText(
//               TranslationKeys.authEverybodyCallMe.tr(ref),
//               style: TextStyles.heading3(
//                 context,
//               ).copyWith(color: AppColor.white),
//               textAlign: TextAlign.center,
//             ),
//             SizedBox(height: AppSpacing.lg),
//             NicknameInput(
//               controller: _controller,
//               onChanged: widget.onNicknameChanged,
//               maxLength: widget.maxLength,
//               ref: ref,
//               isEnabled: !widget.isLoading,
//             ),
//
//             SizedBox(height: 16),
//
//             TextField(
//               controller: _passwordController,
//               obscureText: true,
//               decoration: InputDecoration(
//                 hintText: "Enter Password",
//                 filled: true,
//                 fillColor: Colors.grey.shade200,
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(50),
//                   borderSide: BorderSide.none,
//                 ),
//               ),
//             ),
//
//             // const Spacer(),
//             SizedBox(height: ScreenSize.height / 3),
//             AppButton(
//               color: theme.hintColor,
//               text: TranslationKeys.authLetsJoinInApp
//                   .tr(ref)
//                   .replaceAll('{0}', Label.appName),
//               fSize: 18,
//               icon: Icons.arrow_forward,
//               iconAlign: 'right',
//               onPressed: widget.isSubmitEnabled && !widget.isLoading
//                   ? () {
//                       final controller = ref.read(
//                         registerControllerProvider.notifier,
//                       );
//                       controller.setPassword(_passwordController.text); // ✅ ADD
//                       widget.onNext();
//                     }
//                   : null,
//               // onPressed: widget.isSubmitEnabled && !widget.isLoading
//               //     ? widget.onNext
//               //     : null,
//               isEnabled: widget.isSubmitEnabled && !widget.isLoading,
//               isLoading: widget.isLoading,
//               width: double.infinity,
//               shadowAllowed: true,
//             ),
//             // SizedBox(height: AppSpacing.bottomPad(context)),
//           ],
//         ),
//       ),
//     );
//   }
// }

class _AvatarDisplay extends StatelessWidget {
  const _AvatarDisplay({required this.size, required this.imageUrl});

  final double size;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.4),
        ),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipOval(
        child: imageUrl == null
            ? Container(
                color: theme.colorScheme.surfaceVariant,
                child: Icon(
                  Icons.person,
                  size: size / 1.8,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                ),
              )
            : Image.network(imageUrl!, fit: BoxFit.cover),
      ),
    );
  }
}

class NicknameInput extends ConsumerWidget {
  const NicknameInput({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.maxLength,
    this.shouldShowInnerCount = true,
    required this.ref,
    this.isEnabled = true,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final int maxLength;
  final bool shouldShowInnerCount;
  final WidgetRef ref;
  final bool isEnabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final borderStyle = OutlineInputBorder(
      borderRadius: BorderRadius.circular(50),
      borderSide: BorderSide.none,
    );
    final theme = Theme.of(context);
    return TextField(
      controller: controller,
      enabled: isEnabled,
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
        fillColor: Colors.grey.shade200,
        suffixIcon: shouldShowInnerCount
            ? AppText(
                padding: EdgeInsets.only(top: AppSpacing.md),
                '${controller.text.length}/$maxLength',
                style: TextStyles.caption(context).copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                ),
              )
            : null,

        hintText: TranslationKeys.authPleaseEnterNickname.tr(ref),
        border: borderStyle,
        enabledBorder: borderStyle,
        focusedBorder: borderStyle,
        hintStyle: TextStyles.body(
          context,
        ).copyWith(color: theme.badgeTheme.backgroundColor),
      ),
    );
  }
}

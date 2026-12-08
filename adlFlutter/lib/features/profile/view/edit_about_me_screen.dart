import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/localization.dart';
import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/color_const.dart';
import '../../../shared/widgets/app_app_bar.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text.dart';
import '../../../shared/widgets/loading_interaction_overlay.dart';
import '../providers/profile_edit_provider.dart';

class EditAboutMeScreen extends ConsumerStatefulWidget {
  const EditAboutMeScreen({super.key, this.initialBio});

  final String? initialBio;

  @override
  ConsumerState<EditAboutMeScreen> createState() => _EditAboutMeScreenState();
}

class _EditAboutMeScreenState extends ConsumerState<EditAboutMeScreen> {
  late final TextEditingController _controller;
  late final provider = editBioControllerProvider(widget.initialBio ?? '');
  final aboutMaxLength = 300;
  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialBio ?? '');
    _controller.addListener(_handleInput);
  }

  void _handleInput() {
    ref.read(provider.notifier).onChanged(_controller.text);
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_handleInput)
      ..dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final controller = ref.read(provider.notifier);
    final updated = await controller.save();
    if (!mounted || updated == null) return;
    context.pop(updated);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(provider);
    final theme = Theme.of(context);
    ref.listen<EditBioState>(provider, (previous, next) {
      final message = next.errorMessage;
      if (message != null &&
          message.isNotEmpty &&
          message != previous?.errorMessage) {
        showErrorMessage(context, message);
      }
    });
    final borderStyle = OutlineInputBorder(
      borderSide: BorderSide.none,
      borderRadius: BorderRadius.circular(10),
    );
    return Scaffold(
      backgroundColor: AppColor.white,
      appBar: AppAppBar(
        title: TranslationKeys.profileAboutMe.tr(ref),
        backgroundColor: AppColor.white,
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: AppText(
              TranslationKeys.commonSkip.tr(ref),
              style: TextStyles.body1(context).copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Column(
                  children: [
                    SizedBox(height: AppSpacing.xl),
                    // Illustration
                    // _BioIllustration(),
                    SizedBox(
                      height: ScreenSize.height / 5,
                      child: CachedImage(
                        imageUrl:
                            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRninQqdKnxwMvir98dBs49qR9Kz7gcUPQiqVkvDsMb_g8nhHkBQFcoCWj4lqIRDUr7wvo&usqp=CAU',
                      ),
                    ),
                    SizedBox(height: AppSpacing.xl),
                    // Heading
                    Align(
                      alignment: AlignmentGeometry.centerLeft,
                      child: SizedBox(
                        width: ScreenSize.width / 2,
                        child: AppText(
                          TranslationKeys.profileWriteBioIntro.tr(ref),
                          style: TextStyles.heading2(context).copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                          textAlign: TextAlign.left,
                        ),
                      ),
                    ),
                    SizedBox(height: AppSpacing.xl),
                    // Text input field
                    TextField(
                      controller: _controller,
                      maxLength: aboutMaxLength,
                      maxLines: 8,
                      minLines: 7,
                      style: TextStyles.body1(context),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.grey.withValues(alpha: .08),
                        hintText: TranslationKeys.profileBioPlaceholder.tr(ref),
                        hintStyle: TextStyles.body(
                          context,
                        ).copyWith(color: Colors.grey.shade500),
                        border: borderStyle,
                        enabledBorder: borderStyle,
                        disabledBorder: borderStyle,
                        focusedBorder: borderStyle,
                        contentPadding: EdgeInsets.all(AppSpacing.md),
                        counterText: '',
                      ),
                      inputFormatters: [
                        LengthLimitingTextInputFormatter(aboutMaxLength),
                      ],
                    ),
                    SizedBox(height: AppSpacing.sm),
                    // Character counter
                    Align(
                      alignment: Alignment.centerRight,
                      child: AppText(
                        '${state.value.length}/$aboutMaxLength',
                        style: TextStyles.caption(context).copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.6,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Bottom button
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              decoration: BoxDecoration(
                color: AppColor.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: AppButton(
                  text: TranslationKeys.commonOk.tr(ref),
                  isEnabled: state.canSubmit,
                  isLoading: state.isSaving,
                  width: double.infinity,
                  onPressed: state.canSubmit ? _handleSave : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

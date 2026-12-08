import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/localization.dart';
import '../../../core/utils/app_messaging.dart';
import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/color_const.dart';
import '../../../shared/widgets/app_app_bar.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text.dart';
import '../../settings/providers/config_provider.dart'
    show universitiesProvider;
import '../providers/profile_edit_provider.dart';

class EditSchoolScreen extends ConsumerStatefulWidget {
  const EditSchoolScreen({super.key, this.initialSchool});

  final String? initialSchool;

  @override
  ConsumerState<EditSchoolScreen> createState() => _EditSchoolScreenState();
}

class _EditSchoolScreenState extends ConsumerState<EditSchoolScreen> {
  late final TextEditingController _searchController;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController()
      ..addListener(() {
        setState(() {
          _query = _searchController.text.trim();
        });
      });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final universities = ref.watch(universitiesProvider);
    final provider = editSchoolControllerProvider(widget.initialSchool ?? '');
    final state = ref.watch(provider);
    ref.listen<SingleChoiceEditState>(provider, (previous, next) {
      final message = next.errorMessage;
      if (message != null &&
          message.isNotEmpty &&
          message != previous?.errorMessage) {
        showErrorMessage(context, message);
      }
    });
    final controller = ref.read(provider.notifier);
    final theme = Theme.of(context);

    final filtered = universities.where((university) {
      if (_query.isEmpty) return true;
      return university.universityName.toLowerCase().contains(
        _query.toLowerCase(),
      );
    }).toList();

    return Scaffold(
      backgroundColor: AppColor.white,
      appBar: AppAppBar(
        title: TranslationKeys.profileSchoolTitle.tr(ref),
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
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: TranslationKeys.profileSchoolSearchHint.tr(ref),
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: theme.colorScheme.surfaceVariant.withValues(
                    alpha: 0.4,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              AppSpacing.sizedBoxMd,
              Align(
                alignment: Alignment.centerLeft,
                child: AppText(
                  TranslationKeys.profileSchoolSubtitle.tr(ref),
                  style: TextStyles.body1(
                    context,
                  ).copyWith(color: Colors.grey.shade600),
                ),
              ),
              AppSpacing.sizedBoxMd,
              Expanded(
                child: universities.isEmpty
                    ? Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation(
                            theme.colorScheme.primary,
                          ),
                        ),
                      )
                    : filtered.isEmpty
                    ? Center(
                        child: AppText(
                          TranslationKeys.profileSchoolEmpty.tr(ref),
                          style: TextStyles.body(context).copyWith(
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: 0.5,
                            ),
                          ),
                        ),
                      )
                    : ListView.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => AppSpacing.sizedBoxMd,
                        itemBuilder: (context, index) {
                          final university = filtered[index];
                          final isSelected =
                              university.universityName == state.selectedValue;
                          return _SelectionTile(
                            label: university.universityName,
                            isSelected: isSelected,
                            onTap: () =>
                                controller.select(university.universityName),
                          );
                        },
                      ),
              ),
              AppSpacing.sizedBoxSm,
              AppButton(
                text: TranslationKeys.commonSave.tr(ref),
                isEnabled: state.canSubmit,
                isLoading: state.isSaving,
                width: double.infinity,
                onPressed: state.canSubmit
                    ? () async {
                        final updated = await controller.save();
                        if (!context.mounted || updated == null) return;
                        showSuccessMessage(
                          context,
                          TranslationKeys.profileSchoolSuccess.tr(ref),
                        );
                        context.pop(updated);
                      }
                    : null,
              ),
              AppSpacing.sizedBoxSm,
            ],
          ),
        ),
      ),
    );
  }
}

class _SelectionTile extends StatelessWidget {
  const _SelectionTile({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final outline = theme.colorScheme.primary;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(
            vertical: AppSpacing.md,
            horizontal: AppSpacing.lg,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: isSelected
                ? outline.withValues(alpha: .12)
                : theme.colorScheme.onSurface.withValues(alpha: .05),
            border: Border.all(
              color: isSelected ? outline : Colors.transparent,
              width: 1.2,
            ),
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: AppText(
              label,
              style: TextStyles.body(context).copyWith(
                color: isSelected
                    ? outline
                    : theme.colorScheme.onSurface.withValues(alpha: .75),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

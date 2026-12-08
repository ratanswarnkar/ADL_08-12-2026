import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/settings/models/tag.dart';
import 'package:grandMastii/shared/widgets/app_bar_back_button.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TagsSelectionScreen extends ConsumerStatefulWidget {
  const TagsSelectionScreen({
    super.key,
    required this.availableTags,
    required this.selectedTags,
  });

  final List<Tag> availableTags;
  final List<Tag> selectedTags;

  @override
  ConsumerState<TagsSelectionScreen> createState() =>
      _TagsSelectionScreenState();
}

class _TagsSelectionScreenState extends ConsumerState<TagsSelectionScreen> {
  static const int _maxSelectedTags = 5;
  late List<Tag> _selectedTags;
  late List<Tag> _filteredTags;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedTags = List.from(widget.selectedTags);
    _filteredTags = List.from(widget.availableTags);
    _searchController.addListener(_filterTags);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterTags() {
    final query = _searchController.text.toLowerCase().trim();
    setState(() {
      if (query.isEmpty) {
        _filteredTags = List.from(widget.availableTags);
      } else {
        _filteredTags = widget.availableTags
            .where((tag) => tag.name.toLowerCase().contains(query))
            .toList();
      }
    });
  }

  void _toggleTagSelection(Tag tag) {
    setState(() {
      if (_selectedTags.contains(tag)) {
        _selectedTags.remove(tag);
      } else {
        if (_selectedTags.length >= _maxSelectedTags) {
          return;
        }
        _selectedTags.add(tag);
      }
    });
  }

  void _handleDone() {
    Navigator.of(context).pop(_selectedTags);
  }

  @override
  Widget build(BuildContext context) {
    ScreenSize.init(context);
    return Scaffold(
      backgroundColor: AppColor.white,
      appBar: AppBar(
        backgroundColor: AppColor.white,
        elevation: 0,
        leading: AppBarBackButton(),
        title: AppText(
          'Add Topic (${_selectedTags.length}/$_maxSelectedTags)',
          style: TextStyles.heading4(context).copyWith(color: Colors.black),
        ),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(kToolbarHeight),
          child: Padding(
            padding: EdgeInsets.only(
              left: AppSpacing.md,
              right: AppSpacing.md,
              bottom: AppSpacing.sm,
            ),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                controller: _searchController,
                style: TextStyles.body(context),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  hintText: 'Search topic...',
                  hintStyle: TextStyles.body(context).copyWith(),
                  prefixIcon: Icon(CupertinoIcons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(
                            CupertinoIcons.clear_circled_solid,
                            color: Colors.white54,
                          ),
                          onPressed: () {
                            _searchController.clear();
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            if (_selectedTags.isNotEmpty)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(_selectedTags.length, (index) {
                    final tag = _selectedTags[index];
                    return Padding(
                      padding: EdgeInsets.only(right: AppSpacing.md,left:index == 0 ? AppSpacing.md : 0),
                      child: Chip(
                        label: AppText(
                          '#${tag.name}',
                          style: TextStyles.body(
                            context,
                          ).copyWith(color: AppColor.bottomNavDarkBg),
                        ),
                        backgroundColor: Colors.grey.shade50,
                        deleteIcon: Icon(Icons.close, size: 18),
                        onDeleted: () => _toggleTagSelection(tag),
                      ),
                    );
                  }),
                ),
              ),
            // Tags list
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.md,
              ),
              child: _filteredTags.isEmpty
                  ? Center(
                      child: AppText(
                        'No tags found',
                        style: TextStyles.body(
                          context,
                        ).copyWith(color: Colors.white54),
                      ),
                    )
                  : Wrap(
                      runSpacing: AppSpacing.md,
                      spacing: AppSpacing.sm,
                      children: List.generate(_filteredTags.length, (i) {
                        final tag = _filteredTags[i];
                        final isSelected = _selectedTags.contains(tag);
                        return GestureDetector(
                          onTap: () => _toggleTagSelection(tag),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.xs,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha:0.05),
                              borderRadius: BorderRadius.circular(50),
                              border: Border.all(
                                color: isSelected
                                    ? AppColor.primary
                                    : Colors.black.withValues(alpha:0.1),
                                width: 1,
                              ),
                            ),
                            child: AppText(
                              tag.name,
                              style: TextStyles.body(context).copyWith(
                                color: Colors.black,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
            ),
            SizedBox(height: AppSpacing.bottomPad(context)),
          ],
        ),
      ),
      bottomSheet: Padding(
        padding: EdgeInsets.only(left: AppSpacing.md, right: AppSpacing.md, bottom:AppSpacing.bottomPad(context)),
        child: AppButton(
          text: 'Done',
          isEnabled: true,
          width: double.infinity,
          onPressed: _handleDone,
        ),
      ),
    );
  }
}

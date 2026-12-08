import 'package:grandMastii/core/localization/localization.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/color_const.dart';

class DobPickerCustom extends ConsumerStatefulWidget {
  const DobPickerCustom({
    super.key,
    this.initialDate,
    this.bgColor,
    required this.ref,
    this.onDateChanged,
  });

  final DateTime? initialDate;
  final Color? bgColor;
  final WidgetRef ref;
  final ValueChanged<DateTime>? onDateChanged;

  @override
  ConsumerState<DobPickerCustom> createState() => _DobPickerCustomState();
}

class _DobPickerCustomState extends ConsumerState<DobPickerCustom> {
  static const int _yearsRange = 80;

  late final List<int> _years;
  final List<int> _months = List<int>.generate(12, (index) => index + 1);
  late int _selectedYear;
  late int _selectedMonth;
  late int _selectedDay;

  late FixedExtentScrollController _yearController;
  late FixedExtentScrollController _monthController;
  late FixedExtentScrollController _dayController;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _years = List<int>.generate(_yearsRange, (index) => now.year - 18 - index);

    final defaultDate = widget.initialDate ?? DateTime(now.year - 18, 1, 1);

    _selectedYear = defaultDate.year;
    _selectedMonth = defaultDate.month;
    _selectedDay = defaultDate.day;

    _yearController = FixedExtentScrollController(
      initialItem: _yearIndexFor(_selectedYear - 3),
    );
    _monthController = FixedExtentScrollController(
      initialItem: _selectedMonth + 3,
    );
    _dayController = FixedExtentScrollController(initialItem: _selectedDay + 3);
  }

  @override
  void didUpdateWidget(covariant DobPickerCustom oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialDate != null &&
        widget.initialDate != oldWidget.initialDate) {
      final date = widget.initialDate!;
      _selectedYear = date.year;
      _selectedMonth = date.month;
      _selectedDay = date.day.clamp(1, _maxDayForSelection);

      _yearController.jumpToItem(_yearIndexFor(_selectedYear));
      _monthController.jumpToItem(_selectedMonth - 1);
      _dayController.jumpToItem(_selectedDay - 1);
    }
  }

  @override
  void dispose() {
    _yearController.dispose();
    _monthController.dispose();
    _dayController.dispose();
    super.dispose();
  }

  int get _maxDayForSelection =>
      DateTime(_selectedYear, _selectedMonth + 1, 0).day;

  DateTime get _selectedDate =>
      DateTime(_selectedYear, _selectedMonth, _selectedDay);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final overlayColor = theme.colorScheme.primary.withValues(alpha: 0.12);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _PickerLabel(text: TranslationKeys.authDay.tr(ref)),
            _PickerLabel(text: TranslationKeys.authMonth.tr(ref)),
            _PickerLabel(text: TranslationKeys.authYear.tr(ref)),
          ],
        ),
        AppSpacing.sizedBoxMd,
        Container(
          decoration: BoxDecoration(
            color: widget.bgColor ?? theme.canvasColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: SizedBox(
            height: ScreenSize.height / 3.6,
            child: Row(
              children: [
                Expanded(
                  child: _buildPicker(
                    controller: _dayController,
                    itemCount: _maxDayForSelection,
                    displayValue: (index) =>
                        (index + 1).toString().padLeft(2, '0'),
                    onSelectedItemChanged: (index) {
                      setState(() {
                        _selectedDay = index + 1;
                        widget.onDateChanged?.call(_selectedDate);
                      });
                    },
                    overlayColor: overlayColor,
                  ),
                ),
                Expanded(
                  child: _buildPicker(
                    controller: _monthController,
                    itemCount: _months.length,
                    displayValue: (index) =>
                        _months[index].toString().padLeft(2, '0'),
                    onSelectedItemChanged: (index) {
                      setState(() {
                        _selectedMonth = _months[index];
                        _ensureValidDay();
                        widget.onDateChanged?.call(_selectedDate);
                      });
                    },
                    overlayColor: overlayColor,
                  ),
                ),
                Expanded(
                  child: _buildPicker(
                    controller: _yearController,
                    itemCount: _years.length,
                    displayValue: (index) => _years[index].toString(),
                    onSelectedItemChanged: (index) {
                      setState(() {
                        _selectedYear = _years[index];
                        _ensureValidDay();
                        widget.onDateChanged?.call(_selectedDate);
                      });
                    },
                    overlayColor: overlayColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPicker({
    required FixedExtentScrollController controller,
    required int itemCount,
    required String Function(int index) displayValue,
    required ValueChanged<int> onSelectedItemChanged,
    required Color overlayColor,
  }) {
    final theme = Theme.of(context);
    return CupertinoPicker(
      diameterRatio: 3,
      scrollController: controller,
      itemExtent: 45,
      magnification: 1.6,
      squeeze: .8,
      useMagnifier: true,
      onSelectedItemChanged: onSelectedItemChanged,
      selectionOverlay: Container(
        decoration: BoxDecoration(color: overlayColor),
      ),
      backgroundColor: Colors.transparent,
      children: List<Widget>.generate(
        itemCount,
        (index) => Center(
          child: AppText(
            displayValue(index),
            style: TextStyles.body1(context).copyWith(
              color: theme.unselectedWidgetColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  int _yearIndexFor(int year) {
    final index = _years.indexOf(year);
    return index == -1 ? 0 : index;
  }

  void _ensureValidDay() {
    final maxDay = _maxDayForSelection;
    if (_selectedDay > maxDay) {
      _selectedDay = maxDay;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _dayController.animateToItem(
            maxDay - 1,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
          );
        }
      });
    }
  }
}

class _PickerLabel extends StatelessWidget {
  const _PickerLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Align(
        alignment: Alignment.center,
        child: AppText(
          text,
          style: TextStyles.body(
            context,
          ).copyWith(color: AppColor.white, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

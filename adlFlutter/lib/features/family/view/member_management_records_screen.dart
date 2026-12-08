import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:grandMastii/core/localization/extensions/translation_extension.dart';
import 'package:grandMastii/core/localization/models/translation_keys.dart';
import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/family/models/family_history_response.dart';
import 'package:grandMastii/features/family/providers/family_history_provider.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';

class MemberManagementRecordsScreen extends ConsumerWidget {
  final int familyId;

  const MemberManagementRecordsScreen({super.key, required this.familyId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(familyHistoryProvider(familyId));

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.black87, size: 20),
          onPressed: () => context.pop(),
        ),
        centerTitle: true,
        title: AppText(
          TranslationKeys.familyRecordsTitle.tr(ref),
          fontSize: 18,
          color: Colors.black87,
          fontWeight: FontWeight.w600,
        ),
      ),
      body: historyAsync.when(
        loading: () =>
            Center(child: CircularProgressIndicator(color: AppColor.gold)),
        error: (err, _) => Center(
          child: AppText(
            TranslationKeys.familyRecordsLoadFailed.tr(
              ref,
              args: [err.toString()],
            ),
            fontSize: 14,
            color: Colors.black54,
          ),
        ),
        data: (items) {
          if (items == null || items.isEmpty) {
            return Center(
              child: AppText(
                TranslationKeys.familyRecordsNoRecords.tr(ref),
                fontSize: 14,
                color: Colors.black54,
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(familyHistoryProvider(familyId));
              await ref.read(familyHistoryProvider(familyId).future);
            },
            color: AppColor.gold,
            child: ListView.separated(
              padding: EdgeInsets.all(AppSpacing.md),
              itemCount: items.length,
              separatorBuilder: (_, __) => SizedBox(height: AppSpacing.lg),
              itemBuilder: (context, index) {
                return _buildRecordItem(context, ref, items[index]);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildRecordItem(
    BuildContext context,
    WidgetRef ref,
    FamilyHistoryItem item,
  ) {
    final (middleText, hasTarget) = _getActionDisplayText(ref, item.action);
    final suffix = _getActionSuffix(ref, item.action);
    final dateStr = _formatDate(item.createdAtDate);
    final baseStyle = GoogleFonts.nunito(
      fontSize: 14,
      color: Colors.black87,
      height: 1.5,
    );

    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: RichText(
              text: TextSpan(
                style: baseStyle,
                children: [
                  _nameSpan(context, ref, item.actor, baseStyle),
                  TextSpan(text: middleText),
                  if (hasTarget)
                    _nameSpan(context, ref, item.target, baseStyle),
                  if (hasTarget) TextSpan(text: suffix),
                ],
              ),
            ),
          ),
          SizedBox(width: AppSpacing.sm),
          AppText(dateStr, fontSize: 12, color: Colors.grey.shade600),
        ],
      ),
    );
  }

  TextSpan _nameSpan(
    BuildContext context,
    WidgetRef ref,
    FamilyHistoryUser user,
    TextStyle baseStyle,
  ) {
    final name = user.name.isNotEmpty
        ? user.name
        : TranslationKeys.familyRecordsUser.tr(ref);
    return TextSpan(
      text: name,
      style: baseStyle.copyWith(
        color: AppColor.gold,
        fontWeight: FontWeight.w600,
      ),
      recognizer: TapGestureRecognizer()
        ..onTap = () {
          if (user.id > 0) {
            context.push(
              RoutePath.userProfileVisit,
              extra: {'userId': user.id},
            );
          }
        },
    );
  }

  (String, bool) _getActionDisplayText(WidgetRef ref, String action) {
    switch (action.toLowerCase()) {
      case 'removed':
        return (TranslationKeys.familyRecordsActionRemove.tr(ref), true);
      case 'appoint':
      case 'appointed':
        return (TranslationKeys.familyRecordsActionAppoint.tr(ref), true);
      case 'demote':
      case 'makes':
        return (TranslationKeys.familyRecordsActionMakes.tr(ref), true);
      default:
        return (' ${action} ', true);
    }
  }

  String _getActionSuffix(WidgetRef ref, String action) {
    switch (action.toLowerCase()) {
      case 'removed':
        return TranslationKeys.familyRecordsSuffixOutOfFamily.tr(ref);
      case 'appoint':
      case 'appointed':
        return TranslationKeys.familyRecordsSuffixAsManager.tr(ref);
      case 'demote':
      case 'makes':
        return TranslationKeys.familyRecordsSuffixOrdinaryMember.tr(ref);
      default:
        return '';
    }
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return '';
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return '$d/$m';
  }
}

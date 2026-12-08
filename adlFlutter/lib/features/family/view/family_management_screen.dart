import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/family/models/family_members_response.dart';
import 'package:grandMastii/features/family/models/remove_family_member_request.dart';
import 'package:grandMastii/features/family/providers/family_members_provider.dart';
import 'package:grandMastii/features/family/repository/remove_family_member_repository.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';

class FamilyManagementScreen extends ConsumerStatefulWidget {
  final int familyId;
  final String familyName;

  const FamilyManagementScreen({
    super.key,
    required this.familyId,
    this.familyName = '',
  });

  @override
  ConsumerState<FamilyManagementScreen> createState() =>
      _FamilyManagementScreenState();
}

class _FamilyManagementScreenState
    extends ConsumerState<FamilyManagementScreen> {
  int _selectedTab = 0; // 0: members, 1: apply for, 2: member management
  final RemoveFamilyMemberRepository _removeMemberRepo =
      RemoveFamilyMemberRepository();
  final Set<int> _removingMemberIds = {};

  static const List<String> _tabLabels = [
    'members',
    'apply for',
    'member management',
  ];

  @override
  Widget build(BuildContext context) {
    final membersAsync = ref.watch(familyMembersProvider(widget.familyId));

    return Scaffold(
      backgroundColor: AppColor.bottomNavDarkBg,
      appBar: AppBar(
        backgroundColor: AppColor.bottomNavDarkBg,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: AppColor.white, size: 20),
          onPressed: () => context.pop(),
        ),
        centerTitle: true,
        title: AppText(
          'Management',
          fontSize: 18,
          color: AppColor.white,
          fontWeight: FontWeight.w600,
        ),
        actions: [
          IconButton(
            onPressed: () {
              context.push(
                RoutePath.memberManagementRecordsScreen,
                extra: {'familyId': widget.familyId},
              );
            },
            icon: Icon(Icons.access_time, color: AppColor.white, size: 22),
          ),
          SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: Column(
        children: [
          _buildTabBar(),
          Expanded(
            child: membersAsync.when(
              loading: () => Center(
                child: CircularProgressIndicator(color: AppColor.gold),
              ),
              error: (err, _) => Center(
                child: AppText(
                  'Failed to load: ${err.toString()}',
                  fontSize: 14,
                  color: Colors.white70,
                ),
              ),
              data: (data) {
                if (data == null) {
                  return Center(
                    child: AppText(
                      'No data',
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  );
                }
                return _buildTabContent(data);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      padding: EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColor.gold.withValues(alpha: 0.6),
          width: 1,
        ),
      ),
      child: Row(
        children: List.generate(_tabLabels.length, (i) {
          final isSelected = _selectedTab == i;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                if (i == 2) {
                  context.push(
                    RoutePath.memberManagementDetailScreen,
                    extra: {
                      'familyId': widget.familyId,
                      'familyName': widget.familyName,
                    },
                  );
                } else {
                  setState(() => _selectedTab = i);
                }
              },
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColor.gold.withValues(alpha: 0.3)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                  border: isSelected
                      ? Border.all(color: AppColor.gold, width: 1.5)
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (i == 0) ...[
                      Icon(
                        Icons.format_list_bulleted,
                        size: 14,
                        color: isSelected ? AppColor.gold : Colors.white70,
                      ),
                      SizedBox(width: 4),
                    ],
                    Flexible(
                      child: AppText(
                        _tabLabels[i],
                        fontSize: 12,
                        color: isSelected ? AppColor.gold : Colors.white70,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w500,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildTabContent(FamilyMembersData data) {
    switch (_selectedTab) {
      case 0:
        return _buildMemberList(
          data.acceptedMembers,
          showRemove: true,
          canRemoveFromFamily: true,
        );
      case 1:
        return _buildMemberList(
          data.pendingMembers,
          showRemove: true,
          canRemoveFromFamily: false,
        );
      case 2:
        // Member management tab opens separate screen - show empty/placeholder
        return const SizedBox.shrink();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildMemberList(
    List<FamilyMemberInfo> members, {
    bool showRemove = false,
    bool canRemoveFromFamily = false,
  }) {
    if (members.isEmpty) {
      return Center(
        child: AppText(
          _selectedTab == 0
              ? 'No members yet'
              : _selectedTab == 1
              ? 'No pending requests'
              : 'No managers',
          fontSize: 14,
          color: Colors.white54,
        ),
      );
    }

    return ListView.separated(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
      itemCount: members.length,
      separatorBuilder: (_, __) =>
          Divider(color: Colors.white.withValues(alpha: 0.1), height: 1),
      itemBuilder: (context, index) {
        final m = members[index];
        return _buildMemberRow(
          member: m,
          showRemove: showRemove,
          isManager: m.role == 'manager',
          canRemoveFromFamily: canRemoveFromFamily,
        );
      },
    );
  }

  Widget _buildMemberRow({
    required FamilyMemberInfo member,
    required bool showRemove,
    required bool isManager,
    bool canRemoveFromFamily = false,
  }) {
    final currentUser = ref.read(localUserProvider).value;
    final isRemoving = _removingMemberIds.contains(member.userId);

    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isManager
                        ? Colors.green.withValues(alpha: 0.8)
                        : AppColor.gold.withValues(alpha: 0.5),
                    width: 2,
                  ),
                ),
                child: ClipOval(
                  child:
                      member.avatarUrl != null && member.avatarUrl!.isNotEmpty
                      ? CachedImage(
                          imageUrl: member.avatarUrl!,
                          fit: BoxFit.cover,
                        )
                      : Container(
                          color: Colors.grey.shade700,
                          child: Icon(
                            Icons.person,
                            color: Colors.white54,
                            size: 24,
                          ),
                        ),
                ),
              ),
              if (isManager)
                Positioned(
                  bottom: -4,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: AppText(
                        'Manager',
                        fontSize: 9,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  member.name.isNotEmpty ? member.name : 'Member',
                  fontSize: 14,
                  color: AppColor.white,
                  fontWeight: FontWeight.w600,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 2),
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.orange.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.hexagon_outlined,
                            size: 12,
                            color: Colors.orange.shade400,
                          ),
                          SizedBox(width: 4),
                          AppText(
                            'EXP',
                            fontSize: 10,
                            color: Colors.orange.shade400,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 4),
                    AppText('-', fontSize: 11, color: Colors.white54),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              AppText(
                member.status == 'pending' ? 'Pending' : 'Today',
                fontSize: 11,
                color: Colors.white54,
              ),
              if (showRemove &&
                  canRemoveFromFamily &&
                  currentUser?.id != member.userId &&
                  member.role == 'member') ...[
                SizedBox(height: 4),
                GestureDetector(
                  onTap: isRemoving
                      ? null
                      : () => _showRemoveMemberConfirmDialog(member),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.red.shade800,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: isRemoving
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : AppText(
                            'remove',
                            fontSize: 11,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  void _showRemoveMemberConfirmDialog(FamilyMemberInfo member) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: RichText(
          text: TextSpan(
            style: TextStyle(fontSize: 14, color: Colors.black87, height: 1.5),
            children: [
              const TextSpan(text: 'Are you sure to remove '),
              TextSpan(
                text: member.name.isNotEmpty ? member.name : 'Member',
                style: const TextStyle(
                  color: Color(0xFF2DD4BF),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const TextSpan(text: ' from the family?'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: AppText(
              'Cancel',
              fontSize: 14,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w600,
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _onRemoveMember(member);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: AppText(
              'Confirm',
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _onRemoveMember(FamilyMemberInfo member) async {
    final currentUser = ref.read(localUserProvider).value;
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please login to remove members'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _removingMemberIds.add(member.userId));

    final response = await _removeMemberRepo.removeMember(
      RemoveFamilyMemberRequest(
        familyId: widget.familyId,
        userId: member.userId,
        actionBy: currentUser.id,
      ),
    );

    if (!mounted) return;
    setState(() => _removingMemberIds.remove(member.userId));

    if (response.isSuccess) {
      ref.invalidate(familyMembersProvider(widget.familyId));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response.data?.message ?? 'Member removed'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response.error?.message ?? 'Failed to remove member'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

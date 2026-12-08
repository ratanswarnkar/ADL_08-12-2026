import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/family/models/change_family_role_request.dart';
import 'package:grandMastii/features/family/models/family_members_response.dart';
import 'package:grandMastii/features/family/providers/family_members_provider.dart';
import 'package:grandMastii/features/family/repository/change_family_role_repository.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';

import '../../../generated/assets.dart';

/// Separate screen for Member Management - ornate design with Family Leader
/// section and managers grid. Tapping "member management" tab opens this.
class MemberManagementDetailScreen extends ConsumerStatefulWidget {
  final int familyId;
  final String familyName;

  const MemberManagementDetailScreen({
    super.key,
    required this.familyId,
    required this.familyName,
  });

  @override
  ConsumerState<MemberManagementDetailScreen> createState() =>
      _MemberManagementDetailScreenState();
}

class _MemberManagementDetailScreenState
    extends ConsumerState<MemberManagementDetailScreen> {
  final ChangeFamilyRoleRepository _changeRoleRepo =
      ChangeFamilyRoleRepository();
  final Set<int> _removingIds = {};

  @override
  Widget build(BuildContext context) {
    final membersAsync = ref.watch(familyMembersProvider(widget.familyId));

    // final lightGold = const Color(0xFFFFE4A8);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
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
      body: membersAsync.when(
        loading: () => Stack(
          children: [
            _buildScreenBackground(context, Colors.black),
            Center(child: CircularProgressIndicator(color: AppColor.gold)),
          ],
        ),
        error: (err, _) => Stack(
          children: [
            _buildScreenBackground(context, Colors.black),
            Center(
              child: AppText(
                'Failed to load: ${err.toString()}',
                fontSize: 14,
                color: Colors.white70,
              ),
            ),
          ],
        ),
        data: (data) {
          final managers = data?.managers ?? [];
          final acceptedMembers = data?.acceptedMembers ?? [];
          return Stack(
            children: [
              // SizedBox(height: AppSpacing.lg),
              _buildScreenBackground(context, Colors.black),

              // Top section - fixed (no scroll), bottom - scrollable
              Positioned.fill(
                child: Column(
                  children: [
                    SizedBox(
                      height:
                          MediaQuery.of(context).padding.top + kToolbarHeight,
                    ),
                    _buildFamilyLeaderSection(managers),
                    // Bottom section - scrollable
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: () async {
                          ref.invalidate(
                            familyMembersProvider(widget.familyId),
                          );
                          await ref.read(
                            familyMembersProvider(widget.familyId).future,
                          );
                        },
                        // color: AppColor.gold,
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: Column(
                            children: [
                              // SizedBox(height: AppSpacing.lg),
                              // SizedBox(height: AppSpacing.lg),
                              SizedBox(height: AppSpacing.sm),
                              _buildManagerBanner(),
                              SizedBox(height: AppSpacing.sm),
                              _buildManagersGrid(managers, acceptedMembers),
                              SizedBox(height: AppSpacing.xl),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildScreenBackground(BuildContext context, Color lightGold) {
    return Column(
      children: [
        Container(
          height: MediaQuery.of(context).size.height * 0.5,
          width: double.infinity,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage(Assets.assets.images.family.familySecBack.path),
              fit: BoxFit.fill,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.25),
                offset: const Offset(0, 8),
                blurRadius: 24,
                spreadRadius: 0,
              ),
            ],
          ),
        ),
        Expanded(child: Container(color: lightGold)),
      ],
    );
  }

  Widget _buildFamilyLeaderSection(List<FamilyManagerInfo> managers) {
    final ownerList = managers.where((m) => m.role == 'owner').toList();
    final leader = ownerList.isNotEmpty
        ? ownerList.first
        : (managers.isNotEmpty ? managers.first : null);

    return Container(
      width: ScreenSize.width,
      height: ScreenSize.height * 0.35,
      padding: EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          Container(
            width: ScreenSize.width * 0.6,
            height: ScreenSize.height * 0.18,
            decoration: BoxDecoration(shape: BoxShape.circle),
            child: Stack(
              alignment: Alignment.center,
              children: [
                ClipOval(
                  child: SizedBox(
                    width: 100,
                    height: 100,
                    child:
                        leader != null &&
                            leader.avatarUrl != null &&
                            leader.avatarUrl!.isNotEmpty
                        ? CachedImage(
                            imageUrl: leader.avatarUrl!,
                            fit: BoxFit.fill,
                          )
                        : Container(
                            color: Colors.grey.shade800,
                            child: Icon(
                              Icons.person,
                              color: AppColor.gold,
                              size: 40,
                            ),
                          ),
                  ),
                ),
                Positioned.fill(
                  child: Image.asset(
                    Assets.assets.images.family.familyLeader.path,
                    fit: BoxFit.contain,
                  ),
                ),
              ],
            ),
          ),
          if (leader != null && leader.name.isNotEmpty) ...[
            SizedBox(height: 10),
            Container(
              width: ScreenSize.width * 0.3,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.5),
                border: Border.symmetric(
                  horizontal: BorderSide(color: AppColor.gold, width: 1.5),
                ),
              ),
              child: Center(
                child: AppText(
                  leader.name,
                  fontSize: 16,
                  color: AppColor.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildManagerBanner() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: AppSpacing.md),
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColor.bottomNavDarkBg.withValues(alpha: 0.4),
            AppColor.bottomNavDarkBg.withValues(alpha: 0.2),
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColor.gold.withValues(alpha: 0.8)),
      ),
      child: Center(
        child: AppText(
          'Manager',
          fontSize: 16,
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildManagersGrid(
    List<FamilyManagerInfo> managers,
    List<FamilyMemberInfo> acceptedMembers,
  ) {
    const int maxSlots = 12;
    const int columns = 4;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: AppSpacing.md),
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColor.gold.withValues(alpha: 0.4)),
      ),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 0.75,
        ),
        itemCount: maxSlots,
        itemBuilder: (context, index) {
          if (index < 2) {
            if (index < managers.length) {
              return _buildManagerSlot(managers[index], canRemove: true);
            }
            return _buildAddManagerSlot(acceptedMembers, managers);
          }
          return _buildLockedSlot();
        },
      ),
    );
  }

  Widget _buildLockedSlot() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColor.gold.withValues(alpha: 0.5),
              width: 2,
            ),
            color: Colors.black.withValues(alpha: 0.2),
          ),
          child: Icon(
            Icons.lock,
            color: AppColor.gold.withValues(alpha: 0.7),
            size: 24,
          ),
        ),
        SizedBox(height: 6),
        AppText('Locked', fontSize: 11, color: Colors.white54),
      ],
    );
  }

  Widget _buildAddManagerSlot(
    List<FamilyMemberInfo> acceptedMembers,
    List<FamilyManagerInfo> managers,
  ) {
    final managerIds = managers.map((m) => m.userId).toSet();
    final eligibleMembers = acceptedMembers
        .where((m) => !managerIds.contains(m.userId))
        .toList();

    return GestureDetector(
      onTap: () => _showAppointMemberSheet(eligibleMembers),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColor.gold.withValues(alpha: 0.5),
                width: 2,
              ),
              color: Colors.black.withValues(alpha: 0.2),
            ),
            child: Icon(
              Icons.add,
              color: AppColor.gold.withValues(alpha: 0.8),
              size: 28,
            ),
          ),
        ],
      ),
    );
  }

  void _showAppointMemberSheet(List<FamilyMemberInfo> eligibleMembers) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.3,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      AppText(
                        'Please select a member to appoint',
                        fontSize: 16,
                        color: const Color(0xFF2DD4BF),
                        fontWeight: FontWeight.w600,
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(Icons.close, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: Colors.grey.shade300),
                Expanded(
                  child: eligibleMembers.isEmpty
                      ? Center(
                          child: AppText(
                            'No members available to appoint',
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        )
                      : ListView.builder(
                          controller: scrollController,
                          itemCount: eligibleMembers.length,
                          itemBuilder: (context, index) {
                            final m = eligibleMembers[index];
                            return _buildMemberListTile(m);
                          },
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildMemberListTile(FamilyMemberInfo member) {
    return ListTile(
      onTap: () {
        Navigator.pop(context);
        _showAppointConfirmDialog(member);
      },
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColor.gold.withValues(alpha: 0.6)),
        ),
        child: ClipOval(
          child: member.avatarUrl != null && member.avatarUrl!.isNotEmpty
              ? CachedImage(imageUrl: member.avatarUrl!, fit: BoxFit.cover)
              : Container(
                  color: Colors.grey.shade300,
                  child: Icon(Icons.person, color: Colors.grey.shade600),
                ),
        ),
      ),
      title: AppText(
        member.name.isNotEmpty ? member.name : 'Member',
        fontSize: 14,
        color: Colors.black87,
        fontWeight: FontWeight.w600,
      ),
      subtitle: Row(
        children: [
          Icon(Icons.hexagon_outlined, size: 14, color: Colors.orange.shade400),
          SizedBox(width: 4),
          AppText('EXP', fontSize: 12, color: Colors.orange.shade400),
          SizedBox(width: 4),
          AppText('-', fontSize: 12, color: Colors.grey.shade600),
        ],
      ),
      trailing: AppText('Today', fontSize: 12, color: Colors.grey.shade500),
    );
  }

  void _showAppointConfirmDialog(FamilyMemberInfo member) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RichText(
              text: TextSpan(
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.black87,
                  height: 1.5,
                ),
                children: [
                  const TextSpan(text: 'Are you sure to appoint '),
                  TextSpan(
                    text: member.name.isNotEmpty ? member.name : 'Member',
                    style: const TextStyle(
                      color: Color(0xFF2DD4BF),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const TextSpan(
                    text:
                        ' to Manager? Modified family members will be notified by IM.',
                  ),
                ],
              ),
            ),
          ],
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
              _onAppointManager(member);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColor.gold,
              foregroundColor: Colors.black87,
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

  Future<void> _onAppointManager(FamilyMemberInfo member) async {
    setState(() => _removingIds.add(member.userId));

    final response = await _changeRoleRepo.changeRole(
      ChangeFamilyRoleRequest(
        familyId: widget.familyId,
        userId: member.userId,
        role: 'manager',
      ),
    );

    if (!mounted) return;
    setState(() => _removingIds.remove(member.userId));

    if (response.isSuccess) {
      ref.invalidate(familyMembersProvider(widget.familyId));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response.data?.message ?? 'Manager appointed'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response.error?.message ?? 'Failed to appoint manager'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildManagerSlot(
    FamilyManagerInfo manager, {
    required bool canRemove,
  }) {
    final isRemoving = _removingIds.contains(manager.userId);
    final currentUser = ref.read(localUserProvider).value;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColor.gold, width: 2),
              ),
              child: ClipOval(
                child:
                    manager.avatarUrl != null && manager.avatarUrl!.isNotEmpty
                    ? CachedImage(
                        imageUrl: manager.avatarUrl!,
                        fit: BoxFit.cover,
                      )
                    : Container(
                        color: Colors.grey.shade700,
                        child: Icon(Icons.person, color: Colors.white54),
                      ),
              ),
            ),
            SizedBox(height: 6),
            AppText(
              manager.name.isNotEmpty ? manager.name : 'Manager',
              fontSize: 11,
              color: Colors.white,
              fontWeight: FontWeight.w600,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ],
        ),
        if (canRemove && currentUser?.id != manager.userId)
          Positioned(
            top: -6,
            right: -6,
            child: GestureDetector(
              onTap: isRemoving
                  ? null
                  : () => _showRemoveManagerConfirmDialog(manager),
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: Colors.red.shade700,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1),
                ),
                child: isRemoving
                    ? Padding(
                        padding: EdgeInsets.all(4),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Icon(Icons.close, size: 14, color: Colors.white),
              ),
            ),
          ),
      ],
    );
  }

  void _showRemoveManagerConfirmDialog(FamilyManagerInfo manager) {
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
                text: manager.name.isNotEmpty ? manager.name : 'Manager',
                style: const TextStyle(
                  color: Color(0xFF2DD4BF),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const TextSpan(text: ' from Manager?'),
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
              _onRemoveManager(manager);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColor.gold,
              foregroundColor: Colors.black87,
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

  Future<void> _onRemoveManager(FamilyManagerInfo manager) async {
    setState(() => _removingIds.add(manager.userId));

    final response = await _changeRoleRepo.changeRole(
      ChangeFamilyRoleRequest(
        familyId: widget.familyId,
        userId: manager.userId,
        role: 'member',
      ),
    );

    if (!mounted) return;
    setState(() => _removingIds.remove(manager.userId));

    if (response.isSuccess) {
      ref.invalidate(familyMembersProvider(widget.familyId));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response.data?.message ?? 'Role updated'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response.error?.message ?? 'Failed to update role'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

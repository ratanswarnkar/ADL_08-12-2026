import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/shared/widgets/app_app_bar.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';

import '../../../../core/utils/color_const.dart';
import '../../../profile/providers/local_user_provider.dart';
import '../models/agency_member.dart';
import '../providers/agency_members_provider.dart';

class AgencyMembersScreen extends ConsumerStatefulWidget {
  final int agencyId;

  const AgencyMembersScreen({super.key, required this.agencyId});

  @override
  ConsumerState<AgencyMembersScreen> createState() =>
      _AgencyMembersScreenState();
}

class _AgencyMembersScreenState extends ConsumerState<AgencyMembersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(agencyMembersProvider.notifier).loadMembers(widget.agencyId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(agencyMembersProvider);
    final currentUser = ref.watch(localUserProvider).asData?.value;
    final isOwner = state.isCurrentUserOwner(currentUser?.id);

    ref.listen<AgencyMembersState>(agencyMembersProvider, (previous, next) {
      if (next.error != null && next.error != previous?.error) {
        showErrorMessage(context, next.error!);
      }
      if (next.actionMessage != null &&
          next.actionMessage != previous?.actionMessage) {
        showSuccessMessage(context, next.actionMessage!);
      }
    });

    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      appBar: const AppAppBar(title: 'Agency Members'),
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(agencyMembersProvider.notifier).loadMembers(widget.agencyId),
        child: state.isLoading && state.members.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 120),
                  Center(child: CircularProgressIndicator()),
                ],
              )
            : state.error != null && state.members.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                children: [
                  const SizedBox(height: 60),
                  Icon(Icons.error_outline, color: Colors.red.shade300, size: 42),
                  const SizedBox(height: 10),
                  AppText(state.error!, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () => ref
                        .read(agencyMembersProvider.notifier)
                        .loadMembers(widget.agencyId),
                    child: const Text('Retry'),
                  ),
                ],
              )
            : ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(14),
                children: [
                  if (isOwner && state.pending.isNotEmpty) ...[
                    _sectionTitle(
                      'Pending requests',
                      count: state.pending.length,
                      color: Colors.orange,
                    ),
                    const SizedBox(height: 8),
                    ...state.pending.map(
                      (m) => _memberTile(
                        member: m,
                        isOwnerView: isOwner,
                        showApprove: true,
                        showRemove: true,
                        busy: state.isActing,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (state.owners.isNotEmpty) ...[
                    _sectionTitle('Owners', count: state.owners.length),
                    const SizedBox(height: 8),
                    ...state.owners.map(
                      (m) => _memberTile(
                        member: m,
                        isOwnerView: isOwner,
                        showApprove: false,
                        showRemove: false,
                        busy: state.isActing,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (state.admins.isNotEmpty) ...[
                    _sectionTitle('Admins', count: state.admins.length),
                    const SizedBox(height: 8),
                    ...state.admins.map(
                      (m) => _memberTile(
                        member: m,
                        isOwnerView: isOwner,
                        showApprove: false,
                        showRemove: isOwner && m.userId != currentUser?.id,
                        busy: state.isActing,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  _sectionTitle('Hosts', count: state.hosts.length),
                  const SizedBox(height: 8),
                  if (state.hosts.isEmpty)
                    _emptyCard('No hosts yet')
                  else
                    ...state.hosts.map(
                      (m) => _memberTile(
                        member: m,
                        isOwnerView: isOwner,
                        showApprove: false,
                        showRemove: isOwner && m.userId != currentUser?.id,
                        busy: state.isActing,
                      ),
                    ),
                  // Non-owner: still show pending as read-only if any
                  if (!isOwner && state.pending.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _sectionTitle(
                      'Pending',
                      count: state.pending.length,
                      color: Colors.orange,
                    ),
                    const SizedBox(height: 8),
                    ...state.pending.map(
                      (m) => _memberTile(
                        member: m,
                        isOwnerView: false,
                        showApprove: false,
                        showRemove: false,
                        busy: false,
                      ),
                    ),
                  ],
                  if (state.left.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _sectionTitle(
                      'Left',
                      count: state.left.length,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 8),
                    ...state.left.map(
                      (m) => _memberTile(
                        member: m,
                        isOwnerView: isOwner,
                        showApprove: false,
                        showRemove: false,
                        busy: state.isActing,
                        dimmed: true,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                ],
              ),
      ),
    );
  }

  Widget _sectionTitle(String title, {required int count, Color? color}) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: color ?? AppColor.primary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        AppText(title, fontWeight: FontWeight.bold, fontSize: 16),
        const SizedBox(width: 6),
        AppText(
          '($count)',
          color: Colors.grey.shade600,
          fontSize: 13,
        ),
      ],
    );
  }

  Widget _emptyCard(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: AppText(text, color: Colors.grey.shade600, textAlign: TextAlign.center),
    );
  }

  Widget _memberTile({
    required AgencyMember member,
    required bool isOwnerView,
    required bool showApprove,
    required bool showRemove,
    required bool busy,
    bool dimmed = false,
  }) {
    final image = (member.avatarUrl ?? '').trim();
    return Opacity(
      opacity: dimmed ? 0.65 : 1,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: Colors.grey.shade200,
              backgroundImage: image.isNotEmpty ? NetworkImage(image) : null,
              child: image.isEmpty
                  ? const Icon(Icons.person, color: Colors.grey)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    member.displayName,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                  const SizedBox(height: 2),
                  AppText(
                    'ID: ${member.userId} · ${member.role} · ${member.status}',
                    fontSize: 11,
                    color: Colors.grey.shade600,
                  ),
                  if (member.isLeft && (member.leftAt ?? '').isNotEmpty) ...[
                    const SizedBox(height: 2),
                    AppText(
                      'Left at: ${member.leftAt}',
                      fontSize: 10,
                      color: Colors.grey.shade500,
                    ),
                  ],
                ],
              ),
            ),
            if (isOwnerView && showApprove)
              TextButton(
                onPressed: busy
                    ? null
                    : () => ref.read(agencyMembersProvider.notifier).approveJoin(
                          agencyId: widget.agencyId,
                          targetUserId: member.userId,
                        ),
                child: const Text('Approve'),
              ),
            if (isOwnerView && showRemove)
              IconButton(
                tooltip: 'Remove member',
                onPressed: busy ? null : () => _confirmRemove(member),
                icon: Icon(
                  Icons.person_remove_outlined,
                  color: Colors.red.shade400,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmRemove(AgencyMember member) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Remove member'),
          content: Text(
            'Remove ${member.displayName} from this agency?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade600,
                foregroundColor: Colors.white,
              ),
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      await ref.read(agencyMembersProvider.notifier).removeMember(
            agencyId: widget.agencyId,
            targetUserId: member.userId,
          );
    }
  }
}

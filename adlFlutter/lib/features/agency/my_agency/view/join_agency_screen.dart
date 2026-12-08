import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';

import '../../../../core/utils/color_const.dart';
import '../../../profile/providers/local_user_provider.dart';
import '../models/agency.dart';
import '../providers/join_agency_provider.dart';
import '../utils/agency_navigation.dart';

class JoinAgencyPage extends ConsumerStatefulWidget {
  final Agency? agency;

  const JoinAgencyPage({super.key, this.agency});

  @override
  ConsumerState<JoinAgencyPage> createState() => _JoinAgencyPageState();
}

class _JoinAgencyPageState extends ConsumerState<JoinAgencyPage> {
  bool _navigating = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(joinAgencyProvider.notifier).reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    final agency = widget.agency;
    final userAsync = ref.watch(localUserProvider);
    final joinState = ref.watch(joinAgencyProvider);

    ref.listen<JoinAgencyState>(joinAgencyProvider, (previous, next) async {
      if ((previous?.error != next.error) && next.error != null) {
        showErrorMessage(context, next.error!);
      }
      if (next.isSubmitted &&
          (previous?.isSubmitted ?? false) != next.isSubmitted &&
          !_navigating) {
        _navigating = true;
        showSuccessMessage(
          context,
          next.message ?? 'Join request sent successfully',
        );
        // Refresh local agency, then return to Profile.
        await refreshAgencyAndReturnToProfile(
          context,
          ref,
          agencyId: agency?.id,
        );
      }
    });

    if (agency == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Join agency')),
        body: const Center(
          child: AppText('Agency data not found. Please try again.'),
        ),
      );
    }

    final currentUser = userAsync.when(
      data: (user) => user,
      loading: () => null,
      error: (_, __) => null,
    );
    final alreadyInAgency = userHasAgency(currentUser);
    final canApply =
        !joinState.isLoading &&
        !joinState.isSubmitted &&
        !alreadyInAgency &&
        !_navigating;

    return Scaffold(
      body: Column(
        children: [
          _buildHeader(context, agency),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (alreadyInAgency) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.orange.shade200),
                      ),
                      child: const AppText(
                        'You already belong to an agency, so you cannot apply to another one.',
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  const AppText(
                    'Agency President',
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  const SizedBox(height: 12),
                  _buildPresidentCard(agency),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(13),
            child: AppButton(
              isEnabled: canApply,
              isLoading: joinState.isLoading || _navigating,
              text: alreadyInAgency
                  ? 'Already in an Agency'
                  : joinState.isSubmitted
                  ? 'Request Sent'
                  : 'Apply',
              color: AppColor.primary,
              onPressed: !canApply
                  ? null
                  : () {
                      if (currentUser == null) {
                        showInfoMessage(
                          context,
                          'Please login again to continue',
                        );
                        return;
                      }
                      ref
                          .read(joinAgencyProvider.notifier)
                          .joinAgency(
                            userId: currentUser.id,
                            agencyId: agency.id,
                          );
                    },
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, Agency agency) {
    final statusText = agency.status?.toString().trim().isNotEmpty == true
        ? agency.status.toString()
        : 'N/A';
    final hasLogo = (agency.avatarUrl ?? '').trim().isNotEmpty;

    return Stack(
      children: [
        Container(
          padding: const EdgeInsets.only(top: 20),
          width: double.infinity,
          height: 230,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFF5A623), Color(0xFFFFBC55)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: ListTile(
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back,
                color: Colors.white70,
                size: 16,
              ),
              onPressed: () => Navigator.maybePop(context),
            ),
            title: const AppText(
              'Join agency',
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ),
        Positioned(
          right: -10,
          top: 70,
          child: AppText(
            'AGENCY',
            fontSize: 72,
            fontWeight: FontWeight.w900,
            color: Colors.white.withValues(alpha: 0.18),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 64, 20, 28),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    AppText(
                      agency.agencyName,
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppText(
                      'Agency ID: ${agency.id}',
                      color: Colors.white,
                      fontSize: 13,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          color: Colors.white,
                          size: 17,
                        ),
                        const SizedBox(width: 6),
                        AppText(
                          statusText,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                        const SizedBox(width: 14),
                        const Icon(
                          Icons.payment_outlined,
                          color: Colors.white,
                          size: 17,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: AppText(
                            agency.payMode,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: const Color(0xFF0D1B3E),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: hasLogo
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          agency.avatarUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.business,
                            color: Colors.white70,
                            size: 40,
                          ),
                        ),
                      )
                    : const Icon(
                        Icons.business,
                        color: Colors.white70,
                        size: 40,
                      ),
              ),
            ],
          ),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            height: 30,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(30),
                topRight: Radius.circular(30),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPresidentCard(Agency agency) {
    final displayName = (agency.username ?? '').trim().isNotEmpty
        ? agency.username!
        : [
            agency.firstName,
            agency.lastName,
          ].where((e) => e != null && e.trim().isNotEmpty).join(' ').trim();
    final ownerName = displayName.isNotEmpty ? displayName : 'Unknown';
    final avatarUrl = (agency.avatarUrl ?? '').trim();
    final gender = (agency.gender ?? '').toLowerCase();
    final genderIcon = gender == 'female' ? Icons.female : Icons.male;
    final genderColor = gender == 'female' ? Colors.pink.shade400 : Colors.blue;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: Colors.orange.shade100,
            backgroundImage: avatarUrl.isNotEmpty
                ? NetworkImage(avatarUrl)
                : null,
            child: avatarUrl.isEmpty
                ? Icon(Icons.person, color: Colors.grey.shade700, size: 32)
                : null,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: AppText(
                        ownerName,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: genderColor.withValues(alpha: 0.25),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(genderIcon, color: genderColor, size: 14),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                AppText(
                  'ID: ${agency.ownerUserId}',
                  fontSize: 13,
                  color: Colors.grey.shade600,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

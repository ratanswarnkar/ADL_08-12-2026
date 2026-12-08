import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routes/route_name.dart';
import '../../../../core/utils/app_sizing.dart';
import '../../../../core/utils/app_spacing.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../shared/widgets/app_app_bar.dart';
import '../../../../shared/widgets/cached_image.dart';
import '../../../../shared/widgets/no_data_widget.dart';
import '../../../profile/providers/local_user_provider.dart';
import '../models/agency.dart';
import '../providers/agencies_provider.dart';
import '../utils/agency_navigation.dart';

class AllAgenciesScreen extends ConsumerStatefulWidget {
  const AllAgenciesScreen({super.key});

  @override
  ConsumerState<AllAgenciesScreen> createState() => _AllAgenciesScreenState();
}

class _AllAgenciesScreenState extends ConsumerState<AllAgenciesScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(localUserProvider).asData?.value;
      if (userHasAgency(user)) {
        // Already created/applied — only that agency UI is allowed.
        refreshAndOpenUserAgency(
          context,
          ref,
          agencyId: user?.agencyId ?? user?.myAgency?.id,
          replace: true,
        );
      }
    });
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      ref.read(agenciesProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final agenciesAsync = ref.watch(agenciesProvider);
    final notifier = ref.read(agenciesProvider.notifier);
    final user = ref.watch(localUserProvider).asData?.value;
    final hasAgency = userHasAgency(user);

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppAppBar(title: 'All Agencies'),
      body: hasAgency
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search agencies',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                          notifier.searchAgencies('');
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              onChanged: (_) => setState(() {}),
              onSubmitted: (value) => notifier.searchAgencies(value),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                await notifier.refresh();
              },
              child: agenciesAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error, size: 48, color: Colors.red),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'Failed to load agencies',
                        style: TextStyles.body1(context),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      ElevatedButton(
                        onPressed: () => notifier.refresh(),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
                data: (agencies) {
                  if (agencies.isEmpty) {
                    return ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(height: ScreenSize.height * 0.2),
                        NoDataWidget(
                          message: 'No agencies found',
                          content: 'Be the first to create an agency!',
                        ),
                      ],
                    );
                  }

                  return GridView.builder(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(AppSpacing.md),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: AppSpacing.md,
                          mainAxisSpacing: AppSpacing.md,
                          childAspectRatio: 0.6,
                        ),
                    itemCount: agencies.length + (notifier.hasMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index >= agencies.length) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(12),
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        );
                      }
                      return _AgencyCard(agency: agencies[index]);
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: hasAgency
          ? null
          : FloatingActionButton.extended(
              onPressed: () => context.push(RoutePath.agencyRegistration),
              label: const Text('Create Agency'),
              icon: const Icon(Icons.add_business),
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
    );
  }
}

class _AgencyCard extends StatelessWidget {
  final Agency agency;

  const _AgencyCard({required this.agency});

  @override
  Widget build(BuildContext context) {
    final imageUrl = (agency.avatarUrl ?? '').trim();
    final statusText = agency.status?.toString().trim().isNotEmpty == true
        ? agency.status.toString()
        : 'unknown';

    return GestureDetector(
      onTap: () {
        context.push(RoutePath.joinAgencyPage, extra: agency);
      },
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.sm),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: imageUrl.isNotEmpty
                    ? CachedImage(
                        borderRadius: BorderRadius.circular(5),
                        imageUrl: imageUrl,
                        width: ScreenSize.width,
                        height: ScreenSize.width,
                        fit: BoxFit.cover,
                      )
                    : Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Icon(
                          Icons.business,
                          color: Colors.green.shade600,
                          size: 36,
                        ),
                      ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                agency.agencyName,
                style: TextStyles.viewAllBtn(
                  context,
                ).copyWith(fontWeight: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                agency.username ??
                    agency.agencyCode ??
                    'ID: ${agency.id}',
                style: TextStyles.caption(
                  context,
                ).copyWith(color: Colors.grey.shade600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.xs),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: _getStatusColor(statusText).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppSpacing.xs),
                ),
                child: Text(
                  statusText.toUpperCase(),
                  style: TextStyles.caption(context).copyWith(
                    color: _getStatusColor(statusText),
                    fontWeight: FontWeight.w500,
                    fontSize: 10,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Icon(Icons.payment, size: 14, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      agency.payMode,
                      style: TextStyles.caption(
                        context,
                      ).copyWith(color: Colors.grey.shade600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              if (agency.agencyContactWhatsapp.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Icon(Icons.phone, size: 14, color: Colors.grey.shade600),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        agency.agencyContactWhatsapp,
                        style: TextStyles.caption(
                          context,
                        ).copyWith(color: Colors.grey.shade600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
      case 'approved':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'rejected':
      case 'inactive':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}

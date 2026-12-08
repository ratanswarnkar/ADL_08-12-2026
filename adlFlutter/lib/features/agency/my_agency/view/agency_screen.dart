import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routes/route_name.dart';
import '../../../../core/utils/app_spacing.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../shared/widgets/app_bar_back_button.dart';
import '../../../my_agency/widgets/personal_tab_content.dart';
import '../../../auth/models/user_data.dart';
import '../../../profile/providers/local_user_provider.dart';
import '../providers/agency_details_provider.dart';
import '../utils/agency_navigation.dart';
import '../widgets/agency_tab_content.dart';

class AgencySectionScreen extends ConsumerStatefulWidget {
  const AgencySectionScreen({super.key});

  @override
  ConsumerState<AgencySectionScreen> createState() =>
      _AgencySectionScreenState();
}

class _AgencySectionScreenState extends ConsumerState<AgencySectionScreen>
    with SingleTickerProviderStateMixin {
  late TabController agencyTabCon;
  bool _didRedirect = false;

  @override
  void initState() {
    super.initState();
    agencyTabCon = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshAgency());
  }

  Future<void> _refreshAgency() async {
    final agency = await ref.read(agencyDetailsProvider.notifier).refresh();
    if (!mounted || _didRedirect) return;

    // If agency is already active/approved, open the live dashboard instead.
    if (agency != null && agency.isApproved) {
      _didRedirect = true;
      context.pushReplacement(RoutePath.myAgencyScreen);
      return;
    }

    // Agency was rejected / removed server-side — local agency already cleared.
    if (agency == null) {
      UserData? user;
      try {
        user = await ref.read(localUserProvider.future);
      } catch (_) {}
      if (!mounted || _didRedirect) return;
      if (!userHasAgency(user)) {
        _didRedirect = true;
        context.pushReplacement(RoutePath.allAgencies);
      }
    }
  }

  @override
  void dispose() {
    agencyTabCon.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(localUserProvider);
    final agencyDetailsAsync = ref.watch(agencyDetailsProvider);

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: TabBar(
          controller: agencyTabCon,
          dividerHeight: 0,
          indicator: UnderlineTabIndicator(
            borderSide: const BorderSide(color: Colors.green, width: 2),
            insets: EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          ),
          indicatorSize: TabBarIndicatorSize.label,
          labelStyle: TextStyles.heading3(context),
          unselectedLabelStyle: TextStyles.heading4(context),
          labelColor: Colors.black87,
          unselectedLabelColor: Colors.grey,
          tabs: const [
            Tab(text: 'Personal'),
            Tab(text: 'Agency'),
          ],
        ),
        actions: const [SizedBox(width: 50)],
        leading: AppBarBackButton(
          onTap: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(RoutePath.home);
            }
          },
        ),
      ),
      body: agencyDetailsAsync.isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: agencyTabCon,
              children: const [PersonalTabContent(), AgencyTabContent()],
            ),
      floatingActionButton: userAsync.when(
        data: (user) {
          final agency =
              agencyDetailsAsync.asData?.value ?? user?.myAgency;
          if (agency != null || (user?.agencyId ?? 0) > 0) {
            return const SizedBox.shrink();
          }
          return FloatingActionButton.extended(
            onPressed: () => context.push(RoutePath.agencyRegistration),
            label: const Text('Create Agency'),
            icon: const Icon(Icons.add_business),
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
          );
        },
        loading: () => const SizedBox.shrink(),
        error: (_, __) => FloatingActionButton.extended(
          onPressed: () => context.push(RoutePath.agencyRegistration),
          label: const Text('Create Agency'),
          icon: const Icon(Icons.add_business),
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
        ),
      ),
    );
  }
}

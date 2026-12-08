import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';

import '../../../../core/utils/color_const.dart';
import '../widgets/my_agent_tab.dart';
import '../widgets/my_personal_tab.dart';
import '../providers/agency_dashboard_provider.dart';
import '../providers/agency_details_provider.dart';

class MyAgencyScreen extends ConsumerStatefulWidget {
  const MyAgencyScreen({super.key});
  @override
  ConsumerState<MyAgencyScreen> createState() => _MyAgencyScreenState();
}

class _MyAgencyScreenState extends ConsumerState<MyAgencyScreen> {
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(agencyDetailsProvider.notifier).refresh();
      ref.read(agencyDashboardProvider.notifier).fetchDashboard();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black, size: 18),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _tabItem('Personal', 0),
            const SizedBox(width: 32),
            _tabItem('Agency', 1),
          ],
        ),
        centerTitle: true,
        titleSpacing: 0,
      ),
      body: _selectedTab == 0 ? const PersonalTab() : const AgencyTab(),
    );
  }

  Widget _tabItem(String label, int index) {
    final bool active = _selectedTab == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedTab = index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppText(
            label,
            fontSize: 16,
            fontWeight: active ? FontWeight.bold : FontWeight.normal,
            color: active ? Colors.black : Colors.grey,
          ),
          const SizedBox(height: 4),
          if (active)
            Container(
              width: 28,
              height: 3,
              decoration: BoxDecoration(
                color: AppColor.primary,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
        ],
      ),
    );
  }
}

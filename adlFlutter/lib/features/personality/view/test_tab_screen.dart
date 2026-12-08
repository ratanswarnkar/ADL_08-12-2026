import 'package:grandMastii/features/personality/view/test_options_content.dart';
import 'package:grandMastii/features/personality/view/test_results_content.dart';
import 'package:flutter/material.dart';

import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/color_const.dart';
import '../../../shared/widgets/app_bar_back_button.dart';

class TestTabScreen extends StatefulWidget {
  const TestTabScreen({super.key});

  @override
  State<TestTabScreen> createState() => _TestTabScreenState();
}

class _TestTabScreenState extends State<TestTabScreen>
    with SingleTickerProviderStateMixin {
  late TabController _filterTabController;

  @override
  void initState() {
    _filterTabController = TabController(length: 2, vsync: this);
    _filterTabController.addListener(_handleTabChange);
    super.initState();
  }

  void _handleTabChange() {
    if (!mounted) return;
    setState(() {});
  }

  @override
  void dispose() {
    _filterTabController.removeListener(_handleTabChange);
    _filterTabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Container(
            padding: EdgeInsetsGeometry.only(
              top: AppSpacing.topPad(context),
              bottom: AppSpacing.sm,
              right: AppSpacing.md,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: AlignmentGeometry.bottomCenter,
                colors: [AppColor.bottomNavDarkBg, AppColor.bottomNavDarkBg],
                tileMode: TileMode.mirror,
              ),
            ),
            child: Row(
              children: [
                AppBarBackButton(
                  btnColor: AppColor.white,
                  btnBgColor: Colors.white.withValues(alpha:.1),
                ),
                Expanded(
                  child: TabBar(
                    controller: _filterTabController,
                    indicator: UnderlineTabIndicator(
                      borderSide: const BorderSide(
                        color: Colors.transparent,
                        width: 0,
                      ),
                      insets: EdgeInsets.symmetric(horizontal: AppSpacing.md),
                    ),
                    indicatorSize: TabBarIndicatorSize.label,
                    indicatorPadding: EdgeInsetsGeometry.zero,
                    labelColor: AppColor.white,
                    dividerHeight: 0,
                    tabAlignment: TabAlignment.center,
                    isScrollable: true,
                    labelPadding: EdgeInsetsGeometry.symmetric(horizontal: 13),
                    labelStyle: TextStyles.heading4(
                      context,
                    ).copyWith(color: Colors.white),
                    dividerColor: Colors.transparent,

                    unselectedLabelColor: AppColor.white,
                    unselectedLabelStyle: TextStyle(
                      fontWeight: FontWeight.normal,
                      fontSize: TextStyles.body(context).fontSize,
                    ),
                    tabs: const [
                      Tab(text: 'Test'),
                      Tab(text: 'My results'),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.all(AppSpacing.sm + 1),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: AppColor.white.withValues(alpha:.15),
                  ),
                  child: Icon(
                    Icons.share,
                    color: AppColor.white,
                    size: AspectSize.scale(context, 15),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: AlignmentGeometry.bottomCenter,
                  colors: [
                    AppColor.bottomNavDarkBg,
                    AppColor.bottomNavDarkBg.withValues(alpha:.8),
                  ],
                ),
              ),
              child: TabBarView(
                controller: _filterTabController,
                children: [
                  TestOptionsContent(),
                  TestResultsContent(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:grandMastii/core/localization/localization.dart';
import 'package:grandMastii/features/party/view/create_sheet.dart';
import 'package:grandMastii/features/party/view/related_tab.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/color_const.dart';
import '../../../shared/widgets/app_text.dart';
import 'explore_tab_screen.dart';

class PartyScreenBottomNav extends ConsumerStatefulWidget {
  const PartyScreenBottomNav({super.key});

  @override
  ConsumerState<PartyScreenBottomNav> createState() =>
      _PartyScreenBottomNavState();
}

class _PartyScreenBottomNavState extends ConsumerState<PartyScreenBottomNav>
    with TickerProviderStateMixin {
  late TabController _topTabController;

  @override
  void initState() {
    super.initState();
    _topTabController = TabController(length: 3, vsync: this, initialIndex: 0);
  }

  @override
  void dispose() {
    _topTabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: AppColor.primary.withValues(alpha: .1),
        flexibleSpace: Container(
          padding: EdgeInsetsGeometry.only(
            top: AppSpacing.topPad(context),
            // left: AppSpacing.md,
            right: AppSpacing.md,
          ),
          child: Row(
            children: [
              Expanded(
                child: TabBar(
                  controller: _topTabController,
                  indicator: UnderlineTabIndicator(
                    borderSide: const BorderSide(
                      color: AppColor.primary,
                      width: 2,
                    ),
                    insets: EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  ),
                  indicatorSize: TabBarIndicatorSize.label,
                  labelColor: AppColor.bottomNavDarkBg,
                  dividerHeight: 0,
                  tabAlignment: TabAlignment.start,
                  isScrollable: true,
                  labelPadding: EdgeInsetsGeometry.symmetric(horizontal: 13),
                  labelStyle: TextStyles.heading4(
                    context,
                  ).copyWith(color: Colors.black),
                  dividerColor: Colors.transparent,

                  unselectedLabelColor: AppColor.bottomNavDarkBg,
                  unselectedLabelStyle: TextStyle(
                    fontWeight: FontWeight.normal,
                    fontSize: TextStyles.body(context).fontSize,
                  ),
                  tabs: [
                    Tab(text: TranslationKeys.partyRecommend.tr(ref)),
                    Tab(text: 'Latest'),
                    Tab(text: TranslationKeys.partyTabRelated.tr(ref)),
                    // Tab(text: TranslationKeys.partyTabEvent.tr(ref)),
                    // Tab(text: TranslationKeys.partyTabDiscover.tr(ref)),
                  ],
                ),
              ),
              Row(
                children: [
                  AppSpacing.sizedBoxMd,
                  // GestureDetector(
                  //   onTap: () {},
                  //   child: Container(
                  //     padding: EdgeInsets.all(5),
                  //     decoration: BoxDecoration(
                  //       border: Border.all(
                  //         color: AppColor.primary.withValues(alpha:.08),
                  //       ),
                  //       borderRadius: BorderRadius.circular(10),
                  //     ),
                  //     child: Icon(CupertinoIcons.search),
                  //   ),
                  // ),
                  AppSpacing.sizedBoxMd,
                  GestureDetector(
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        builder: (_) {
                          return CreateOptionSheet();
                        },
                      );
                    },
                    child: Container(
                      padding: EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AppColor.primary.withValues(alpha: .08),
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.add_home_work_outlined),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: NetworkImage(
              'https://t3.ftcdn.net/jpg/11/50/13/40/360_F_1150134024_Jzv7Bjx2l9x6buK0tvf15RtpVS3qwVy8.jpg',
            ),
            fit: BoxFit.contain,
            alignment: AlignmentGeometry.topCenter,
          ),
        ),

        child: TabBarView(
          controller: _topTabController,
          physics: BouncingScrollPhysics(),
          children: [
            RelatedTab(),
            ExploreTabScreen(),
            ExploreTabScreen(),
            // ExploreTabScreen(),
          ],
        ),
      ),
    );
  }

  Widget appBarIcon(BuildContext context, String leadingIcon, double lSize) {
    return Container(
      padding: EdgeInsets.only(
        left: AppSpacing.sm,
        right: 2,
        top: 2,
        bottom: 2,
      ),
      decoration: BoxDecoration(
        color: AppColor.white,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          Image.asset(leadingIcon, scale: lSize),
          AppSpacing.sizedBoxSm,
          AppText('1', style: TextStyles.viewAllBtn(context)),
          AppSpacing.sizedBoxSm,
          Icon(
            Icons.add_circle,
            color: AppColor.primary,
            size: AspectSize.scale(context, 22),
          ),
        ],
      ),
    );
  }
}

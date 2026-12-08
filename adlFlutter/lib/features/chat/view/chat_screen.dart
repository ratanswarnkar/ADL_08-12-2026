import 'package:grandMastii/core/localization/localization.dart';
import 'package:grandMastii/core/theme/back_ground_theme.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/chat/view/contacts_tab.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'chat_tab.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ScreenSize.init(context);
    final theme = Theme.of(context);
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: AppColor.white,
      appBar: AppBar(
        toolbarHeight: kToolbarHeight,
        centerTitle: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        flexibleSpace: _ChatHeroSection(
          theme: theme,
          tabController: _tabController,
        ),
      ),
      body: AppImageBackground(
        child: Container(
          // margin: EdgeInsets.only(top: kToolbarHeight * ),
          child: TabBarView(
            controller: _tabController,
            physics: const BouncingScrollPhysics(),
            children: const [ChatsTab(), ContactsTab()],
          ),
        ),
      ),
    );
  }
}

class _ChatHeroSection extends ConsumerWidget {
  const _ChatHeroSection({required this.theme, required this.tabController});

  final ThemeData theme;
  final TabController tabController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chatTabs = [
      TranslationKeys.chatTabChats.tr(ref),
      TranslationKeys.chatTabContacts.tr(ref),
    ];

    return Container(
      padding: EdgeInsetsGeometry.only(
        top: AppSpacing.topPad(context),
        left: AppSpacing.md,
        right: AppSpacing.sm,
      ),
      height: kToolbarHeight * 2,
      width: double.infinity,
      decoration: const BoxDecoration(),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: AnimatedBuilder(
              animation: tabController.animation ?? tabController,
              builder: (context, child) {
                return Row(
                  children: chatTabs.asMap().entries.map((entry) {
                    final index = entry.key;
                    final tabLabel = entry.value;
                    final currentIndex = tabController.index;
                    final isSelected = currentIndex == index;

                    return GestureDetector(
                      onTap: () {
                        tabController.animateTo(index);
                      },
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: index < chatTabs.length - 1 ? 10 : 0,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            AppGradientText(
                              tabLabel,
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              gradientType: isSelected
                                  ? AppGradientType.gold
                                  : AppGradientType.whiteGray,
                            ),
                            SizedBox(
                              height: 6,
                              child: isSelected
                                  ? Container(
                                      margin: const EdgeInsets.only(top: 4),
                                      height: 2,
                                      width: 30,
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          colors: [
                                            Color(0xFFFFE7A3),
                                            Color(0xFFFFC857),
                                            Color(0xFFFFA000),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(1),
                                      ),
                                    )
                                  : const SizedBox(),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ),
          SizedBox(width: AppSpacing.md),
          // _SearchField(theme: theme),
          // SizedBox(width: AppSpacing.md),
          // IconButton(
          //   onPressed: () {},
          //   icon: Icon(Icons.person_add_alt_1_outlined),
          // ),
        ],
      ),
    );
  }
}

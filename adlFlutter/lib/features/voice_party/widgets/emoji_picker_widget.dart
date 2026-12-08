import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/game/shared/game_emoji/game_emoji_visual.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/generated/assets.dart';

import '../../../core/utils/lottie_gif_urls.dart';

/// Emoji picker widget for voice party - shows button that opens emoji sheet.
class EmojiPickerWidget extends StatelessWidget {
  const EmojiPickerWidget({super.key, required this.onEmojiSelected});

  final ValueChanged<String> onEmojiSelected;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showEmojiSheet(context),
      child: Container(
        alignment: Alignment.center,
        height: ScreenSize.width / 10,
        width: ScreenSize.width / 10,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.blue.withValues(alpha: 0.9),
              Colors.white.withValues(alpha: 0.8),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFFFE7A3)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFFE7A3).withValues(alpha: 0.4),
              blurRadius: 3,
              spreadRadius: 1,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Image.asset(
          Assets.assets.icons.profile.emoji.path,
          height: ScreenSize.width / 12,
          width: ScreenSize.width / 12,
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  void _showEmojiSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _EmojiPickerSheet(
        onEmojiSelected: (emoji) {
          Navigator.pop(context);
          onEmojiSelected(emoji);
        },
      ),
    );
  }
}

class _EmojiTab {
  const _EmojiTab({required this.label, this.unicode, this.urls});

  final String label;
  final List<String>? unicode;
  final List<String>? urls;
}

/// Emoji picker sheet: unicode + Lottie + GIF tabs.
class _EmojiPickerSheet extends StatefulWidget {
  const _EmojiPickerSheet({required this.onEmojiSelected});

  final ValueChanged<String> onEmojiSelected;

  @override
  State<_EmojiPickerSheet> createState() => _EmojiPickerSheetState();
}

class _EmojiPickerSheetState extends State<_EmojiPickerSheet>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late final List<_EmojiTab> _tabs;

  static const Map<String, List<String>> emojiCategories = {
    'Gestures': [
      '👍',
      '👎',
      '👊',
      '✊',
      '🤛',
      '🤜',
      '🤞',
      '✌️',
      '🤟',
      '🤘',
      '👌',
      '🤌',
      '🤏',
      '👈',
      '👉',
      '👆',
      '👇',
      '☝️',
      '👋',
      '🤚',
      '🖐',
      '✋',
      '🖖',
      '👏',
      '🙌',
      '🤲',
      '🤝',
      '🙏',
      '✍️',
      '💪',
      '🦾',
      '🦿',
    ],
    'Hearts': [
      '❤️',
      '🧡',
      '💛',
      '💚',
      '💙',
      '💜',
      '🖤',
      '🤍',
      '🤎',
      '💔',
      '❣️',
      '💕',
      '💞',
      '💓',
      '💗',
      '💖',
      '💘',
      '💝',
      '💟',
      '☮️',
      '✝️',
      '☪️',
      '🕉',
      '☸️',
    ],
  };

  @override
  void initState() {
    super.initState();
    _tabs = [
      _EmojiTab(label: 'Animated', urls: LottieGif.voicePartyAndGameLotties),
      _EmojiTab(label: 'GIF', urls: LottieGif.voicePartyReactionGifs),
      _EmojiTab(label: 'Smileys', urls: LottieGif.voicePartySmileyGifs),
      ...emojiCategories.entries.map(
        (e) => _EmojiTab(label: e.key, unicode: e.value),
      ),
    ];
    _tabController = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: EdgeInsetsGeometry.only(
            bottom: AppSpacing.bottomPad(context),
          ),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.5,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColor.white.withValues(alpha: 0.95),
                AppColor.white.withValues(alpha: 0.98),
              ],
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.1),
              width: 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.only(top: 0, bottom: 8),
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const AppText(
                      'Select Emoji',
                      color: AppColor.bottomNavDarkBg,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          color: AppColor.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: TabBar(
                  controller: _tabController,
                  indicator: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColor.primary.withValues(alpha: 0.8),
                        AppColor.primary.withValues(alpha: 0.6),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  labelColor: AppColor.white,
                  unselectedLabelColor: AppColor.white.withValues(alpha: 0.6),
                  labelStyle: TextStyles.caption2(
                    context,
                  ).copyWith(fontWeight: FontWeight.bold),
                  unselectedLabelStyle: TextStyles.caption2(context),
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  tabs: _tabs
                      .map((t) => Tab(text: t.label, height: 30))
                      .toList(),
                ),
              ),
              AppSpacing.sizedBoxSm,
              Flexible(
                child: TabBarView(
                  controller: _tabController,
                  children: _tabs.map(_buildTabContent).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent(_EmojiTab tab) {
    if (tab.unicode != null) {
      return _buildUnicodeGrid(tab.unicode!);
    }
    return _buildUrlGrid(tab.urls ?? const []);
  }

  Widget _buildUnicodeGrid(List<String> emojis) {
    return GridView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 6,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 1,
      ),
      itemCount: emojis.length,
      itemBuilder: (context, index) {
        return _buildUnicodeItem(emojis[index]);
      },
    );
  }

  Widget _buildUrlGrid(List<String> urls) {
    return GridView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 5,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 1,
      ),
      itemCount: urls.length,
      itemBuilder: (context, index) {
        return _buildUrlItem(urls[index]);
      },
    );
  }

  Widget _buildUnicodeItem(String emoji) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => widget.onEmojiSelected(emoji),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.1),
                Colors.white.withValues(alpha: 0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.1),
              width: 0.5,
            ),
          ),
          child: Center(
            child: Text(
              emoji,
              style: TextStyle(fontSize: ScreenSize.width / 12),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUrlItem(String url) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => widget.onEmojiSelected(url),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.1),
                Colors.white.withValues(alpha: 0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.1),
              width: 0.5,
            ),
          ),
          child: Center(
            child: GameEmojiVisual(
              url: url,
              size: ScreenSize.width / 6,
              animate: true,
            ),
          ),
        ),
      ),
    );
  }
}

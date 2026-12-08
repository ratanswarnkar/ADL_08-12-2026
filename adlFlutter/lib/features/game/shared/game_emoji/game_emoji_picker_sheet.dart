import 'package:flutter/material.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/game/shared/game_emoji/game_emoji_models.dart';

import 'game_emoji_catalog.dart';
import 'game_emoji_controller.dart';
import 'game_emoji_visual.dart';

class GameEmojiTarget {
  const GameEmojiTarget({
    required this.userId,
    required this.displayName,
    this.avatarUrl,
  });

  final String userId;
  final String displayName;
  final String? avatarUrl;
}

/// Pick Lottie / GIF / sticker + opponent, then emit `send_game_emoji`.
Future<void> showGameEmojiPickerSheet({
  required BuildContext context,
  required List<GameEmojiTarget> targets,
  List<GameEmojiOption>? emojis,
}) {
  if (targets.isEmpty) {
    return Future.value();
  }
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: const Color(0xFF1C1C2E),
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      return _GameEmojiPickerBody(
        targets: targets,
        emojis: emojis,
        useCatalogTabs: emojis == null,
      );
    },
  );
}

class _GameEmojiPickerBody extends StatefulWidget {
  const _GameEmojiPickerBody({
    required this.targets,
    required this.emojis,
    required this.useCatalogTabs,
  });

  final List<GameEmojiTarget> targets;
  final List<GameEmojiOption>? emojis;
  final bool useCatalogTabs;

  @override
  State<_GameEmojiPickerBody> createState() => _GameEmojiPickerBodyState();
}

class _GameEmojiPickerBodyState extends State<_GameEmojiPickerBody>
    with SingleTickerProviderStateMixin {
  TabController? _tabController;
  late String _receiverId;
  late String _emojiUrl;

  late final List<_PickerTab> _tabs;

  @override
  void initState() {
    super.initState();
    if (widget.useCatalogTabs) {
      _tabs = GameEmojiCatalog.pickerTabs
          .map((t) => _PickerTab(label: t.label, options: t.options))
          .toList();
    } else {
      final emojis = widget.emojis ?? kDefaultGameEmojiOptions;
      final lottieEmojis =
          emojis.where(GameEmojiCatalog.isLottieOption).toList();
      final gifEmojis = emojis.where(GameEmojiCatalog.isGifOption).toList();
      final stickerEmojis =
          emojis.where(GameEmojiCatalog.isStickerOption).toList();

      _tabs = [
        if (lottieEmojis.isNotEmpty)
          _PickerTab(label: 'Lottie', options: lottieEmojis),
        if (gifEmojis.isNotEmpty) _PickerTab(label: 'GIF', options: gifEmojis),
        if (stickerEmojis.isNotEmpty)
          _PickerTab(label: 'Stickers', options: stickerEmojis),
      ];
    }

    if (_tabs.length > 1) {
      _tabController = TabController(length: _tabs.length, vsync: this);
    }

    _receiverId = widget.targets.first.userId;
    final first = _tabs.first.options.first;
    _emojiUrl = first.emojiUrl;
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  void _send() {
    GameEmojiController.instance.sendEmoji(
      receiverId: _receiverId,
      emojiUrl: _emojiUrl,
    );
    Navigator.of(context).pop();
  }

  Widget _emojiGrid(List<GameEmojiOption> list) {
    return GridView.builder(
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 5,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 0.85,
      ),
      itemCount: list.length,
      itemBuilder: (context, i) {
        final e = list[i];
        final selected = e.emojiUrl == _emojiUrl;
        return GestureDetector(
          onTap: () => setState(() => _emojiUrl = e.emojiUrl),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: selected
                  ? AppColor.primary.withValues(alpha: 0.25)
                  : Colors.white10,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected ? AppColor.primary : Colors.white24,
                width: selected ? 2 : 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: GameEmojiVisual(
                    url: e.emojiUrl,
                    size: 44,
                    animate: e.mediaType != GameEmojiMediaType.raster,
                    mediaType: e.mediaType,
                  ),
                ),
                Text(
                  e.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, color: Colors.white70),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final showTabs = _tabs.length > 1;
    final maxH = MediaQuery.of(context).size.height * 0.55;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Send emoji',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Send to',
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: widget.targets.map((t) {
                final selected = t.userId == _receiverId;
                return ChoiceChip(
                  label: Text(t.displayName),
                  selected: selected,
                  selectedColor: AppColor.primary.withValues(alpha: 0.35),
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : Colors.white70,
                  ),
                  onSelected: (_) => setState(() => _receiverId = t.userId),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            if (showTabs) ...[
              TabBar(
                controller: _tabController,
                indicatorColor: AppColor.primary,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white54,
                tabs: _tabs.map((t) => Tab(text: t.label)).toList(),
              ),
              const SizedBox(height: 8),
            ] else
              Text(
                _tabs.first.label,
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxH * 0.45),
              child: showTabs
                  ? TabBarView(
                      controller: _tabController,
                      children: _tabs.map((t) => _emojiGrid(t.options)).toList(),
                    )
                  : _emojiGrid(_tabs.first.options),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: _send,
              style: FilledButton.styleFrom(
                backgroundColor: AppColor.primary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Send',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PickerTab {
  const _PickerTab({required this.label, required this.options});

  final String label;
  final List<GameEmojiOption> options;
}

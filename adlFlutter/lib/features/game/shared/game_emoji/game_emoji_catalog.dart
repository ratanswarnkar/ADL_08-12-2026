import 'package:grandMastii/core/utils/lottie_gif_urls.dart';

import 'game_emoji_models.dart';
import 'game_emoji_urls.dart';

/// Shared emoji list for voice room reactions and in-game (Ludo / Chess) picker.
class GameEmojiCatalog {
  GameEmojiCatalog._();

  static String _labelForUrl(String url, int index) {
    if (GameEmojiUrls.isGif(url)) {
      const gifLabels = ['👍', '😂', '🔥', '❤️', '😮', '🎉', '💃', '😘', '👏', '😤', '✨', '🙌'];
      return gifLabels[index % gifLabels.length];
    }
    if (url.contains('slippers-shoes')) return '👟';
    if (url.contains('1f606')) return '😆';
    if (url.contains('1f642')) return '🙂';
    if (url.contains('1f979')) return '🥹';
    if (url.contains('1f604')) return '😄';
    if (url.contains('1f618')) return '😘';
    if (url.contains('1f970')) return '🥰';
    if (url.contains('1f60d')) return '😍';
    if (url.contains('1f97a')) return '🥺';
    if (url.contains('1f62f')) return '😯';
    if (url.contains('1f44f')) return '👏';
    if (url.contains('1f92c')) return '🤬';
    if (url.contains('1f624')) return '😤';
    if (url.contains('1f44b')) return '👋';
    if (url.contains('1f91e')) return '🤞';
    if (url.contains('1f483')) return '💃';
    const fallbacks = ['😀', '👍', '❤️', '🔥', '🎉', '✨'];
    return fallbacks[index % fallbacks.length];
  }

  static GameEmojiOption _lottieOption(String url, int index) {
    return GameEmojiOption(
      id: 'lottie_$index',
      label: _labelForUrl(url, index),
      emojiUrl: url,
      isLottie: true,
    );
  }

  static GameEmojiOption _gifOption(String url, int index) {
    return GameEmojiOption(
      id: 'gif_$index',
      label: _labelForUrl(url, index),
      emojiUrl: url,
      isGif: true,
    );
  }

  /// Same animated set as voice room (+ slippers shoes dotLottie).
  static List<GameEmojiOption> get lottieOptions {
    final urls = LottieGif.voicePartyAndGameLotties;
    return List.generate(urls.length, (i) => _lottieOption(urls[i], i));
  }

  /// Tiger kitty GIFs (GIF tab).
  static List<GameEmojiOption> get tigerGifOptions {
    final urls = LottieGif.voicePartyTigerGifs;
    return List.generate(urls.length, (i) => _gifOption(urls[i], i));
  }

  /// Smiley GIFs (Smileys tab).
  static List<GameEmojiOption> get smileyGifOptions {
    final urls = LottieGif.voicePartySmileyGifs;
    return List.generate(urls.length, (i) => _gifOption(urls[i], i));
  }

  /// All GIF options (tiger + smiley) — for legacy single-tab filtering.
  static List<GameEmojiOption> get gifOptions => [
        ...tigerGifOptions,
        ...smileyGifOptions,
      ];

  /// Legacy PNG stickers (optional alongside Lottie / GIF).
  static const List<GameEmojiOption> stickerOptions = [
    GameEmojiOption(
      id: 'laugh',
      label: '😂',
      emojiUrl: 'https://cdn-icons-png.flaticon.com/512/742/742751.png',
    ),
    GameEmojiOption(
      id: 'heart',
      label: '❤️',
      emojiUrl: 'https://cdn-icons-png.flaticon.com/512/833/833472.png',
    ),
    GameEmojiOption(
      id: 'fire',
      label: '🔥',
      emojiUrl: 'https://cdn-icons-png.flaticon.com/512/565/565654.png',
    ),
    GameEmojiOption(
      id: 'thumbs',
      label: '👍',
      emojiUrl: 'https://cdn-icons-png.flaticon.com/512/1077/1077114.png',
    ),
  ];

  static List<GameEmojiOption> get allOptions => [
        ...lottieOptions,
        ...tigerGifOptions,
        ...smileyGifOptions,
        ...stickerOptions,
      ];

  /// Tab layout aligned with voice room picker (Lottie / GIF / Smileys / Stickers).
  static List<({String label, List<GameEmojiOption> options})> get pickerTabs => [
        if (lottieOptions.isNotEmpty)
          (label: 'Lottie', options: lottieOptions),
        if (tigerGifOptions.isNotEmpty)
          (label: 'GIF', options: tigerGifOptions),
        if (smileyGifOptions.isNotEmpty)
          (label: 'Smileys', options: smileyGifOptions),
        if (stickerOptions.isNotEmpty)
          (label: 'Stickers', options: stickerOptions),
      ];

  static bool isLottieOption(GameEmojiOption option) =>
      option.isLottie || GameEmojiUrls.isLottie(option.emojiUrl);

  static bool isGifOption(GameEmojiOption option) =>
      option.isGif || GameEmojiUrls.isGif(option.emojiUrl);

  static bool isStickerOption(GameEmojiOption option) =>
      !isLottieOption(option) && !isGifOption(option);
}

/// Default picker list (Lottie + GIF + optional PNG stickers).
List<GameEmojiOption> get kDefaultGameEmojiOptions => GameEmojiCatalog.allOptions;

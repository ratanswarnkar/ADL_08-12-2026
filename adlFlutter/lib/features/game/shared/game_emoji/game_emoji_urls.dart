import 'game_emoji_models.dart';

/// Detects Lottie / GIF / raster URLs (voice room + game use the same payloads).
class GameEmojiUrls {
  GameEmojiUrls._();

  static bool isLottie(String url) {
    final u = url.trim().toLowerCase();
    if (u.isEmpty) return false;
    if (isGif(url)) return false;
    return u.endsWith('.lottie') ||
        (u.endsWith('.json') && u.contains('lottie')) ||
        (u.contains('/notoemoji/') && u.endsWith('.json')) ||
        (u.contains('cloudinary.com') && u.endsWith('.json'));
  }

  static bool isGif(String url) {
    final u = url.trim().toLowerCase();
    if (u.isEmpty) return false;
    return u.endsWith('.gif') ||
        u.contains('.gif?') ||
        u.contains('/giphy/') && u.contains('gif');
  }

  static GameEmojiMediaType mediaTypeFor(String url) {
    if (isLottie(url)) return GameEmojiMediaType.lottie;
    if (isGif(url)) return GameEmojiMediaType.gif;
    return GameEmojiMediaType.raster;
  }
}

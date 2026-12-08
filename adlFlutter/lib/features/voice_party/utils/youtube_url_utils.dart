import 'package:youtube_player_flutter/youtube_player_flutter.dart';

/// Shared YouTube URL helpers for room video playback.
class YoutubeUrlUtils {
  YoutubeUrlUtils._();

  /// Extract an 11-char video id from common YouTube URL shapes
  /// (watch, shorts, embed, youtu.be, bare id). Returns null if not YouTube.
  static String? extractVideoId(String? raw) {
    if (raw == null) return null;
    var url = raw.trim();
    if (url.isEmpty || url == '0') return null;

    // Numeric playlist/track ids are not playable YouTube URLs.
    if (int.tryParse(url) != null) return null;

    // Bare video id
    if (!url.contains('http') && RegExp(r'^[\w-]{11}$').hasMatch(url)) {
      return url;
    }

    // Normalize http + missing scheme so package regex can match.
    if (url.startsWith('http://')) {
      url = 'https://${url.substring(7)}';
    } else if (url.startsWith('www.') ||
        url.startsWith('m.') ||
        url.startsWith('youtu.be') ||
        url.startsWith('youtube.com') ||
        url.startsWith('music.youtube.com')) {
      url = 'https://$url';
    }

    final fromPackage = YoutubePlayer.convertUrlToId(url);
    if (fromPackage != null && fromPackage.isNotEmpty) return fromPackage;

    // Extra fallbacks the package may miss (live/, /v/, query-heavy URLs).
    final uri = Uri.tryParse(url);
    if (uri == null) return null;
    final host = uri.host.toLowerCase();
    if (host == 'youtu.be') {
      return uri.pathSegments.isNotEmpty ? uri.pathSegments.first : null;
    }
    if (!host.contains('youtube.com')) return null;

    final v = uri.queryParameters['v'];
    if (v != null && v.isNotEmpty) return v;

    final segments = uri.pathSegments;
    for (var i = 0; i < segments.length - 1; i++) {
      final marker = segments[i];
      if (marker == 'embed' ||
          marker == 'shorts' ||
          marker == 'live' ||
          marker == 'v') {
        final id = segments[i + 1];
        if (RegExp(r'^[\w-]{11}$').hasMatch(id)) return id;
      }
    }
    return null;
  }

  static bool isYouTubeUrl(String? raw) => extractVideoId(raw) != null;

  /// Prefer a playable YouTube URL when backend sends both music_url + media_url
  /// (media_url is sometimes a numeric track id).
  /// Never returns Cloudinary/audio URLs as a fallback — that caused the video
  /// player to flicker (set m4a URL → invalid → hide WebView → show again).
  static String? pickPlayableYouTubeUrl(Iterable<dynamic> candidates) {
    for (final raw in candidates) {
      if (raw == null) continue;
      final url = raw.toString().trim();
      if (url.isEmpty || url == '0') continue;
      if (int.tryParse(url) != null) continue;
      if (isYouTubeUrl(url)) return url;
    }
    return null;
  }

  /// Resolve a playable http(s) media URL for audio (Cloudinary/mp3/m4a).
  /// Skips numeric track ids and YouTube URLs.
  static String? pickPlayableAudioUrl(Iterable<dynamic> candidates) {
    for (final raw in candidates) {
      if (raw == null) continue;
      final url = raw.toString().trim();
      if (url.isEmpty || url == '0') continue;
      if (int.tryParse(url) != null) continue;
      if (isYouTubeUrl(url)) continue;
      if (url.startsWith('http://') || url.startsWith('https://')) return url;
    }
    return null;
  }
}

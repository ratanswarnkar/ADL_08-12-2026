/// How [GameEmojiVisual] renders [GameEmojiOption.emojiUrl].
enum GameEmojiMediaType { lottie, gif, raster }

/// Preset emoji assets for in-game reactions (Ludo / Chess only).
class GameEmojiOption {
  const GameEmojiOption({
    required this.id,
    required this.label,
    required this.emojiUrl,
    this.isLottie = false,
    this.isGif = false,
  });

  final String id;
  final String label;
  final String emojiUrl;
  final bool isLottie;
  final bool isGif;

  GameEmojiMediaType get mediaType {
    if (isGif) return GameEmojiMediaType.gif;
    if (isLottie) return GameEmojiMediaType.lottie;
    return GameEmojiMediaType.raster;
  }
}

class GameEmojiFlight {
  const GameEmojiFlight({
    required this.gameId,
    required this.senderId,
    required this.receiverId,
    required this.emojiUrl,
    this.createdAt,
    this.expireAt,
  });

  final String gameId;
  final String senderId;
  final String receiverId;
  final String emojiUrl;
  final DateTime? createdAt;
  final DateTime? expireAt;

  factory GameEmojiFlight.fromMap(Map<String, dynamic> map) {
    DateTime? parseDt(dynamic v) {
      if (v == null) return null;
      return DateTime.tryParse(v.toString());
    }

    return GameEmojiFlight(
      gameId: map['gameId']?.toString() ?? map['game_id']?.toString() ?? '',
      senderId: map['senderId']?.toString() ?? map['sender_id']?.toString() ?? '',
      receiverId:
          map['receiverId']?.toString() ?? map['receiver_id']?.toString() ?? '',
      emojiUrl: map['emojiUrl']?.toString() ?? map['emoji_url']?.toString() ?? '',
      createdAt: parseDt(map['createdAt'] ?? map['created_at']),
      expireAt: parseDt(map['expireAt'] ?? map['expire_at']),
    );
  }
}

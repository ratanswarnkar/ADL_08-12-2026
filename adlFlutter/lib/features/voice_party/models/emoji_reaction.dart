class EmojiReaction {
  final int userId;
  final int? position; // micPosition where user is sitting
  final String emoji;
  final DateTime timestamp;
  final Duration duration; // How long to show (default 5 seconds)

  const EmojiReaction({
    required this.userId,
    this.position,
    required this.emoji,
    required this.timestamp,
    this.duration = const Duration(seconds: 5),
  });

  bool get isExpired {
    return DateTime.now().difference(timestamp) > duration;
  }

  factory EmojiReaction.fromJson(Map<String, dynamic> json) {
    return EmojiReaction(
      userId: json['user_id'] as int,
      position: json['position'] as int?,
      emoji: json['emoji'] as String,
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : DateTime.now(),
      duration: const Duration(seconds: 5),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'position': position,
      'emoji': emoji,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}


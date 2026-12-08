/// Model for leaderboard entry
class LeaderboardEntry {
  final int userId;
  final String name;
  final String? avatarUrl;
  final double score; // Score in coins/gifts
  final int rank;
  final String? badge; // Badge icon/name (e.g., crown, medal, heart)
  final String? countryFlag; // Country flag emoji or code
  final String? username; // Additional username/display name

  const LeaderboardEntry({
    required this.userId,
    required this.name,
    this.avatarUrl,
    required this.score,
    required this.rank,
    this.badge,
    this.countryFlag,
    this.username,
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      userId: json['user_id'] as int? ?? json['userId'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      avatarUrl: json['avatar_url'] as String? ?? json['avatarUrl'] as String?,
      score: (json['score'] as num?)?.toDouble() ?? 
             (json['coins'] as num?)?.toDouble() ?? 
             (json['gifts'] as num?)?.toDouble() ?? 0.0,
      rank: json['rank'] as int? ?? 0,
      badge: json['badge'] as String?,
      countryFlag: json['country_flag'] as String? ?? json['countryFlag'] as String?,
      username: json['username'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'name': name,
      'avatar_url': avatarUrl,
      'score': score,
      'rank': rank,
      'badge': badge,
      'country_flag': countryFlag,
      'username': username,
    };
  }
}

class LeaderboardUser {
  final int userId;
  final String name;
  final String avatarUrl;
  final String userid;
  final int totalWins;
  final int totalLosses;
  final int totalMatches;
  final double winPercentage;
  final int ranking;

  LeaderboardUser({
    required this.userId,
    required this.name,
    required this.avatarUrl,
    required this.userid,
    required this.totalWins,
    required this.totalLosses,
    required this.totalMatches,
    required this.winPercentage,
    required this.ranking,
  });

  factory LeaderboardUser.fromJson(Map<String, dynamic> json) {
    return LeaderboardUser(
      userId: json['user_id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      avatarUrl: json['avatar_url'] as String? ?? '',
      userid: json['userid'] as String? ?? '',
      totalWins: int.tryParse(json['total_wins'].toString()) ?? 0,
      totalLosses: int.tryParse(json['total_losses'].toString()) ?? 0,
      totalMatches: json['total_matches'] as int? ?? 0,
      winPercentage: double.tryParse(json['win_percentage'].toString()) ?? 0.0,
      ranking: json['ranking'] as int? ?? 0,
    );
  }
}

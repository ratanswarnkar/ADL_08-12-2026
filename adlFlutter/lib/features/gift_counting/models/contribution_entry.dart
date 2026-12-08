/// Model for contribution list entry
class ContributionEntry {
  final int userId;
  final String name;
  final String? avatarUrl;
  final int giftCount; // Number of gifts sent
  final double totalValue; // Total value in coins
  final String? username; // Additional username/display name

  const ContributionEntry({
    required this.userId,
    required this.name,
    this.avatarUrl,
    required this.giftCount,
    required this.totalValue,
    this.username,
  });

  factory ContributionEntry.fromJson(Map<String, dynamic> json) {
    return ContributionEntry(
      userId: json['user_id'] as int? ?? json['userId'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      avatarUrl: json['avatar_url'] as String? ?? json['avatarUrl'] as String?,
      giftCount: json['gift_count'] as int? ?? json['giftCount'] as int? ?? 0,
      totalValue: (json['total_value'] as num?)?.toDouble() ?? 
                  (json['totalValue'] as num?)?.toDouble() ?? 0.0,
      username: json['username'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'name': name,
      'avatar_url': avatarUrl,
      'gift_count': giftCount,
      'total_value': totalValue,
      'username': username,
    };
  }
}

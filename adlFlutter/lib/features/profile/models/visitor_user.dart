/// Model representing a visitor user in the followers/following response
class VisitorUser {
  final int visitorId;
  final String username;
  final String avatarUrl;
  final String lastVisited;

  VisitorUser({
    required this.visitorId,
    required this.username,
    required this.avatarUrl,
    required this.lastVisited,
  });

  factory VisitorUser.fromJson(Map<String, dynamic> json) {
    return VisitorUser(
      visitorId: json['visitor_id'] as int,
      username: json['username'] as String,
      avatarUrl: json['avatar_url'] as String,
      lastVisited: json['last_visited'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'visitor_id': visitorId,
      'username': username,
      'avatar_url': avatarUrl,
      'last_visited': lastVisited,
    };
  }
}

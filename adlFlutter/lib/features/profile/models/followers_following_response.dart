import 'follower_user.dart';
import 'visitor_user.dart';

/// Response model for the get-followers-following API endpoint
class FollowersFollowingResponse {
  final bool status;
  final String message;
  final List<FollowerUser> followers;
  final List<FollowerUser> followings;
  final List<FollowerUser> friends;
  final List<VisitorUser> visitors;

  FollowersFollowingResponse({
    required this.status,
    required this.message,
    required this.followers,
    required this.followings,
    required this.friends,
    required this.visitors,
  });

  factory FollowersFollowingResponse.fromJson(Map<String, dynamic> json) {
    final followersList = (json['followers'] as List<dynamic>? ?? [])
        .map((follower) => FollowerUser.fromJson(follower as Map<String, dynamic>))
        .toList();

    final followingsList = (json['followings'] as List<dynamic>? ?? [])
        .map((following) => FollowerUser.fromJson(following as Map<String, dynamic>))
        .toList();

    final friendsList = (json['friends'] as List<dynamic>? ?? [])
        .map((friend) => FollowerUser.fromJson(friend as Map<String, dynamic>))
        .toList();

    final visitorsList = (json['visitors'] as List<dynamic>? ?? [])
        .map((visitor) => VisitorUser.fromJson(visitor as Map<String, dynamic>))
        .toList();

    return FollowersFollowingResponse(
      status: json['status'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      followers: followersList,
      followings: followingsList,
      friends: friendsList,
      visitors: visitorsList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
      'followers': followers.map((follower) => follower.toJson()).toList(),
      'followings': followings.map((following) => following.toJson()).toList(),
      'friends': friends.map((friend) => friend.toJson()).toList(),
      'visitors': visitors.map((visitor) => visitor.toJson()).toList(),
    };
  }

  @override
  String toString() {
    return 'FollowersFollowingResponse('
        'status: $status, '
        'message: $message, '
        'followers: ${followers.length}, '
        'followings: ${followings.length}, '
        'friends: ${friends.length})';
  }
}

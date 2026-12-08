/// Model representing a user in followers/following lists
class FollowerUser {
  final int id;
  final String name;
  final String age;
  final String gender;
  final String username;
  final String avatarUrl;

  FollowerUser({
    required this.id,
    required this.name,
    required this.age,
    required this.gender,
    required this.username,
    required this.avatarUrl,
  });

  factory FollowerUser.fromJson(Map<String, dynamic> json) {
    return FollowerUser(
      id: json['id'] as int,
      name: json['name'] as String,
      age: json['age'] as String,
      gender: json['gender'] as String,
      username: json['username'] as String,
      avatarUrl: json['avatar_url'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'age': age,
      'gender': gender,
      'username': username,
      'avatar_url': avatarUrl,
    };
  }

  @override
  String toString() {
    return 'FollowerUser(id: $id, name: $name, username: $username)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FollowerUser && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

class UserItem {
  final int id;
  final String name;
  final String avatarUrl;

  UserItem({
    required this.id,
    required this.name,
    required this.avatarUrl,
  });

  factory UserItem.fromJson(Map<String, dynamic> json) {
    return UserItem(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      avatarUrl: json['avatar_url'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'avatar_url': avatarUrl,
    };
  }
}

class UserListResponse {
  final bool status;
  final String message;
  final List<UserItem> userlist;

  UserListResponse({
    required this.status,
    required this.message,
    required this.userlist,
  });

  factory UserListResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? {};
    final userlistData = data['userlist'] as List<dynamic>? ?? [];

    return UserListResponse(
      status: json['status'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      userlist: userlistData
          .map((item) => UserItem.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
      'data': {
        'userlist': userlist.map((user) => user.toJson()).toList(),
      },
    };
  }
}
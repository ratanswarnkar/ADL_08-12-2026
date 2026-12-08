class GetAllUserModel {
  final int id;
  final int userId;
  final String name;
  final String avatarUrl;

  const GetAllUserModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.avatarUrl,
  });

  static int _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  factory GetAllUserModel.fromJson(Map<String, dynamic> json) {
    final id = _asInt(json['id']);
    final userId = _asInt(json['user_id']);
    return GetAllUserModel(
      id: id,
      userId: userId > 0 ? userId : id,
      name: json['name'] ?? '',
      avatarUrl: json['avatar_url'] ?? '',
    );
  }

  int get displayUserId => userId > 0 ? userId : id;

  @override
  String toString() {
    return name; // ya "${name} ($displayUserId)"
  }
}
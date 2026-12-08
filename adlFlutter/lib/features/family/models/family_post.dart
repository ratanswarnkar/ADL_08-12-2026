class FamilyPost {
  final int id;
  final int familyId;
  final int userId;
  final String postType;
  final String content;
  final String? mediaUrl;
  final List<String> mediaUrls;
  final int likesCount;
  final int commentsCount;
  final DateTime? createdAt;
  final String username;
  final String avatarUrl;
  final bool isLiked;

  FamilyPost({
    required this.id,
    required this.familyId,
    required this.userId,
    required this.postType,
    required this.content,
    this.mediaUrl,
    this.mediaUrls = const [],
    required this.likesCount,
    required this.commentsCount,
    this.createdAt,
    required this.username,
    required this.avatarUrl,
    this.isLiked = false,
  });

  factory FamilyPost.fromJson(Map<String, dynamic> json) {
    final dynamic mediaUrlsRaw = json['media_urls'];
    List<String> mediaUrls = const [];
    if (mediaUrlsRaw is List) {
      mediaUrls = mediaUrlsRaw
          .where((e) => e is String && e.isNotEmpty)
          .cast<String>()
          .toList();
    }

    final singleMediaUrl = json['media_url'] as String?;

    return FamilyPost(
      id: _parseInt(json['id'], 0),
      familyId: _parseInt(json['family_id'], 0),
      userId: _parseInt(json['user_id'], 0),
      postType: (json['post_type'] as String? ?? '').trim(),
      content: (json['content'] as String? ?? '').trim(),
      mediaUrl: singleMediaUrl,
      mediaUrls: mediaUrls,
      likesCount: _parseInt(json['likes_count'], 0),
      commentsCount: _parseInt(json['comments_count'], 0),
      createdAt: _parseDate(json['created_at'] as String?),
      username: (json['username'] as String? ?? '').trim(),
      avatarUrl: json['avatar_url'] as String? ?? '',
      isLiked: json['is_liked'] as bool? ?? false,
    );
  }
}

class FamilyPostsResponse {
  final bool success;
  final List<FamilyPost> posts;

  FamilyPostsResponse({
    required this.success,
    required this.posts,
  });

  factory FamilyPostsResponse.fromJson(Map<String, dynamic> json) {
    final success = json['success'] as bool? ?? false;
    final dataRaw = json['data'];
    final List<dynamic> list = dataRaw is List ? dataRaw : const [];

    return FamilyPostsResponse(
      success: success,
      posts: list
          .whereType<Map<String, dynamic>>()
          .map(FamilyPost.fromJson)
          .toList(),
    );
  }
}

int _parseInt(dynamic value, int fallback) {
  if (value == null) return fallback;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

DateTime? _parseDate(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  return DateTime.tryParse(raw);
}


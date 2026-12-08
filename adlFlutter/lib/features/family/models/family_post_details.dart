class FamilyPostDetail {
  final int id;
  final int familyId;
  final int userId;
  final String content;
  final String postType;
  final int likesCount;
  final int commentsCount;
  final DateTime? createdAt;
  final String username;
  final String avatarUrl;
  final List<FamilyPostMedia> media;

  FamilyPostDetail({
    required this.id,
    required this.familyId,
    required this.userId,
    required this.content,
    required this.postType,
    required this.likesCount,
    required this.commentsCount,
    this.createdAt,
    required this.username,
    required this.avatarUrl,
    this.media = const [],
  });

  factory FamilyPostDetail.fromJson(Map<String, dynamic> json) {
    final mediaRaw = json['media'];
    List<FamilyPostMedia> mediaList = const [];
    if (mediaRaw is List) {
      mediaList = mediaRaw
          .whereType<Map<String, dynamic>>()
          .map(FamilyPostMedia.fromJson)
          .toList();
    }

    return FamilyPostDetail(
      id: _parseInt(json['id'], 0),
      familyId: _parseInt(json['family_id'], 0),
      userId: _parseInt(json['user_id'], 0),
      content: (json['content'] as String? ?? '').trim(),
      postType: (json['post_type'] as String? ?? '').trim(),
      likesCount: _parseInt(json['likes_count'], 0),
      commentsCount: _parseInt(json['comments_count'], 0),
      createdAt: _parseDate(json['created_at'] as String?),
      username: (json['username'] as String? ?? '').trim(),
      avatarUrl: json['avatar_url'] as String? ?? '',
      media: mediaList,
    );
  }
}

class FamilyPostMedia {
  final String mediaUrl;

  FamilyPostMedia({required this.mediaUrl});

  factory FamilyPostMedia.fromJson(Map<String, dynamic> json) {
    return FamilyPostMedia(
      mediaUrl: json['media_url'] as String? ?? '',
    );
  }
}

class FamilyPostLike {
  final int? id;
  final int? userId;
  final String? username;
  final String? avatarUrl;

  FamilyPostLike({
    this.id,
    this.userId,
    this.username,
    this.avatarUrl,
  });

  factory FamilyPostLike.fromJson(Map<String, dynamic> json) {
    return FamilyPostLike(
      id: _parseInt(json['id'], 0) != 0 ? _parseInt(json['id'], 0) : null,
      userId: _parseInt(json['user_id'], 0) != 0
          ? _parseInt(json['user_id'], 0)
          : null,
      username: json['username'] as String?,
      avatarUrl: json['avatar_url'] as String?,
    );
  }
}

class FamilyPostComment {
  final int id;
  final int? userId;
  final String? username;
  final String? avatarUrl;
  final String content;
  final DateTime? createdAt;
  final int likesCount;

  FamilyPostComment({
    required this.id,
    this.userId,
    this.username,
    this.avatarUrl,
    required this.content,
    this.createdAt,
    this.likesCount = 0,
  });

  factory FamilyPostComment.fromJson(Map<String, dynamic> json) {
    final contentRaw = json['content'] ?? json['comment'];
    final content = (contentRaw as String? ?? '').trim();
    final usernameRaw = json['username'] ?? json['user_name'];
    final avatarRaw = json['avatar_url'] ?? json['avatar'];

    return FamilyPostComment(
      id: _parseInt(json['id'], 0),
      userId: json['user_id'] != null ? _parseInt(json['user_id'], 0) : null,
      username: usernameRaw as String?,
      avatarUrl: avatarRaw as String?,
      content: content,
      createdAt: _parseDate(json['created_at'] as String?),
      likesCount: _parseInt(json['likes_count'], 0),
    );
  }
}

class FamilyPostDetailsResponse {
  final bool success;
  final FamilyPostDetail? post;
  final List<FamilyPostLike> likes;
  final List<FamilyPostComment> comments;

  FamilyPostDetailsResponse({
    required this.success,
    this.post,
    this.likes = const [],
    this.comments = const [],
  });

  factory FamilyPostDetailsResponse.fromJson(Map<String, dynamic> json) {
    final success = json['success'] as bool? ?? false;
    final data = json['data'] as Map<String, dynamic>?;
    if (data == null) {
      return FamilyPostDetailsResponse(success: success);
    }

    FamilyPostDetail? post;
    if (data['post'] is Map<String, dynamic>) {
      post = FamilyPostDetail.fromJson(data['post'] as Map<String, dynamic>);
    }

    List<FamilyPostLike> likesList = [];
    if (data['likes'] is List) {
      likesList = (data['likes'] as List)
          .whereType<Map<String, dynamic>>()
          .map(FamilyPostLike.fromJson)
          .toList();
    }

    List<FamilyPostComment> commentsList = [];
    if (data['comments'] is List) {
      commentsList = (data['comments'] as List)
          .whereType<Map<String, dynamic>>()
          .map(FamilyPostComment.fromJson)
          .toList();
    }

    return FamilyPostDetailsResponse(
      success: success,
      post: post,
      likes: likesList,
      comments: commentsList,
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

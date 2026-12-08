class UserMomentMedia {
  const UserMomentMedia({
    required this.id,
    required this.url,
    required this.type,
    this.thumbnailUrl,
    this.position,
  });

  final int id;
  final String url;
  final String type;
  final String? thumbnailUrl;
  final int? position;

  factory UserMomentMedia.fromJson(Map<String, dynamic> json) {
    return UserMomentMedia(
      id: json['id'] as int? ?? 0,
      url: json['media_url'] as String? ?? '',
      type: json['media_type'] as String? ?? 'image',
      thumbnailUrl: json['thumbnail_url'] as String?,
      position: json['position'] as int?,
    );
  }
}

class UserMoment {
  const UserMoment({
    required this.id,
    required this.description,
    required this.visibility,
    required this.isCommentEnabled,
    required this.isLikedCountVisible,
    required this.isLiked,
    required this.likeCount,
    required this.commentCount,
    required this.createdAt,
    required this.updatedAt,
    required this.media,
    required this.tags,
    required this.location,
  });

  final int id;
  final String description;
  final String visibility;
  final bool isCommentEnabled;
  final bool isLikedCountVisible;
  final bool isLiked;
  final int likeCount;
  final int commentCount;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<UserMomentMedia> media;
  final List<String> tags;
  final String? location;

  List<UserMomentMedia> get imageMedia =>
      media.where((m) => m.type == 'image').toList();

  List<UserMomentMedia> get audioMedia =>
      media.where((m) => m.type == 'audio').toList();

  factory UserMoment.fromJson(Map<String, dynamic> json) {
    final rawMedia = json['images'] as List<dynamic>? ?? const [];
    final rawTags = json['tags'] as List<dynamic>? ?? const [];

    return UserMoment(
      id: json['id'] as int? ?? 0,
      description: (json['description'] as String? ?? '').trim(),
      visibility: json['visibity'] as String? ??
          json['visibility'] as String? ??
          'public',
      isCommentEnabled: (json['is_comment_enabled'] as int? ?? 1) == 1,
      isLikedCountVisible: (json['is_liked_count_visible'] as int? ?? 0) == 1,
      isLiked: json['is_liked'] as bool? ?? false,
      likeCount: json['like_count'] is int
          ? json['like_count'] as int
          : int.tryParse(json['like_count']?.toString() ?? '') ?? 0,
      commentCount: json['comment_count'] is int
          ? json['comment_count'] as int
          : int.tryParse(json['comment_count']?.toString() ?? '') ?? 0,
      createdAt: _parseDate(json['created_at'] as String?),
      updatedAt: _parseDate(json['updated_at'] as String?),
      media: rawMedia
          .map((e) => UserMomentMedia.fromJson(
                Map<String, dynamic>.from(e as Map),
              ))
          .toList(),
      tags: rawTags
          .map((tag) => tag.toString())
          .where((tag) => tag.isNotEmpty)
          .toList(),
      location: json['location'] as String?,
    );
  }
}

DateTime? _parseDate(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  return DateTime.tryParse(raw);
}


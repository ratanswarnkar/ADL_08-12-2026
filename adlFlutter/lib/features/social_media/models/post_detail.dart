import 'package:grandMastii/features/profile/models/user_moment.dart';

class PostDetailResponse {
  const PostDetailResponse({
    required this.post,
    required this.comments,
  });

  final PostDetail post;
  final List<PostThreadComment> comments;

  factory PostDetailResponse.fromJson(Map<String, dynamic> json) {
    final postJson = Map<String, dynamic>.from(json['post'] as Map? ?? {});
    final dynamic commentsSource =
        json['comments'] ?? postJson['comments'] ?? const [];
    final List<dynamic> commentsJson = commentsSource is List
        ? commentsSource
        : const [];

    return PostDetailResponse(
      post: PostDetail.fromJson(postJson),
      comments: commentsJson
          .map(
            (raw) => PostThreadComment.fromJson(
              Map<String, dynamic>.from(raw as Map),
            ),
          )
          .toList(),
    );
  }
}

class PostDetail {
  const PostDetail({
    required this.id,
    required this.userId,
    required this.description,
    required this.location,
    required this.visibility,
    required this.isCommentEnabled,
    required this.isLikedCountVisible,
    required this.isPinned,
    required this.createdAt,
    required this.updatedAt,
    required this.isLiked,
    required this.likeCount,
    required this.commentCount,
    required this.tags,
    required this.media,
    required this.likes,
    required this.inlineComments,
    required this.user,
    this.isFollowing = false,
  });

  final int id;
  final int userId;
  final String description;
  final String? location;
  final String visibility;
  final bool isCommentEnabled;
  final bool isLikedCountVisible;
  final bool isPinned;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool isLiked;
  final int likeCount;
  final int commentCount;
  final List<String> tags;
  final List<UserMomentMedia> media;
  final List<PostLike> likes;
  final List<PostInlineComment> inlineComments;
  final PostDetailUser user;
  final bool isFollowing;

  List<UserMomentMedia> get imageMedia =>
      media.where((m) => m.type == 'image').toList();

  List<UserMomentMedia> get audioMedia =>
      media.where((m) => m.type == 'audio').toList();

  factory PostDetail.fromJson(Map<String, dynamic> json) {
    final mediaRaw = json['images'] as List<dynamic>? ?? const [];
    final likesRaw = json['likes'] as List<dynamic>? ?? const [];
    final commentsRaw = json['comments'] as List<dynamic>? ?? const [];

    return PostDetail(
      id: json['id'] as int? ?? 0,
      userId: json['user_id'] as int? ?? 0,
      description: (json['description'] as String? ?? '').trim(),
      location: json['location'] as String?,
      visibility: json['visibity'] as String? ??
          json['visibility'] as String? ??
          'public',
      isCommentEnabled: (json['is_comment_enabled'] as int? ?? 1) == 1,
      isLikedCountVisible: (json['is_liked_count_visible'] as int? ?? 0) == 1,
      isPinned: (json['is_pinned'] as int? ?? 0) == 1,
      createdAt: _parseDate(json['created_at'] as String?),
      updatedAt: _parseDate(json['updated_at'] as String?),
      isLiked: json['is_liked'] as bool? ?? false,
      likeCount: _parseCount(json['like_count']),
      commentCount: _parseCount(json['comment_count']),
      tags: (json['tags'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .where((e) => e.isNotEmpty)
          .toList(),
      media: mediaRaw
          .map(
            (raw) => UserMomentMedia.fromJson(
              Map<String, dynamic>.from(raw as Map),
            ),
          )
          .toList(),
      likes: likesRaw
          .map((raw) => PostLike.fromJson(Map<String, dynamic>.from(raw as Map)))
          .toList(),
      inlineComments: commentsRaw
          .map(
            (raw) =>
                PostInlineComment.fromJson(Map<String, dynamic>.from(raw as Map)),
          )
          .toList(),
      user: PostDetailUser.fromJson(
        Map<String, dynamic>.from(json['userDetail'] as Map? ?? {}),
      ),
      isFollowing: json['is_following'] as bool? ?? false,
    );
  }

  factory PostDetail.fromFallback(Map<String, dynamic> data) {
    final imageMedia = _mapStringMedia(data['images'], mediaType: 'image');
    final audioMedia = _mapStringMedia(data['audio'], mediaType: 'audio');
    final tags = (data['tags'] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .where((e) => e.isNotEmpty)
        .toList();

    return PostDetail(
      id: data['postId'] as int? ?? data['id'] as int? ?? 0,
      userId: data['user_id'] as int? ?? 0,
      description: (data['text'] ?? data['description'] ?? '').toString(),
      location: data['location'] as String?,
      visibility: data['visibility'] as String? ??
          data['visibity'] as String? ??
          'public',
      isCommentEnabled:
          (data['is_comment_enabled'] as bool? ?? true) ? 1 == 1 : false,
      isLikedCountVisible:
          (data['is_liked_count_visible'] as bool? ?? false) ? 1 == 1 : false,
      isPinned: false,
      createdAt: _parseDate(data['created_at'] as String?),
      updatedAt: _parseDate(data['updated_at'] as String?),
      isLiked: data['hasLiked'] as bool? ?? data['is_liked'] as bool? ?? false,
      likeCount: _parseCount(data['likes']),
      commentCount: _parseCount(data['comments']),
      tags: tags,
      media: [...imageMedia, ...audioMedia],
      likes: const [],
      inlineComments: const [],
      user: PostDetailUser(
        id: data['user_id'] as int? ?? 0,
        username: data['username'] as String? ?? '',
        avatarUrl: data['profilePic'] as String? ?? '',
        displayName: data['username'] as String? ?? '',
      ),
      isFollowing: data['is_following'] as bool? ?? data['isFollowing'] as bool? ?? false,
    );
  }

  static List<UserMomentMedia> _mapStringMedia(
    dynamic raw, {
    required String mediaType,
  }) {
    if (raw is! List) return const [];

    return raw
        .whereType<String>()
        .where((url) => url.isNotEmpty)
        .map(
          (url) => UserMomentMedia(
            id: url.hashCode,
            url: url,
            type: mediaType,
          ),
        )
        .toList();
  }
}

class PostDetailUser {
  const PostDetailUser({
    required this.id,
    required this.username,
    required this.avatarUrl,
    required this.displayName,
  });

  final int id;
  final String username;
  final String avatarUrl;
  final String displayName;

  factory PostDetailUser.fromJson(Map<String, dynamic> json) {
    if (json.isEmpty) {
      return const PostDetailUser(id: 0, username: '', avatarUrl: '', displayName: '');
    }
    final username = json['username'] as String? ?? '';
    final firstName = json['first_name'] as String? ?? '';
    final lastName = json['last_name'] as String? ?? '';
    final displayName = json['name'] as String? ??
        [firstName, lastName].where((value) => value.isNotEmpty).join(' ').trim();

    return PostDetailUser(
      id: json['id'] as int? ?? 0,
      username: username,
      avatarUrl: json['avatar_url'] as String? ?? '',
      displayName: displayName.isNotEmpty ? displayName : username,
    );
  }
}

class PostLike {
  const PostLike({
    required this.userId,
    required this.userName,
    required this.userProfile,
  });

  final int userId;
  final String userName;
  final String userProfile;

  factory PostLike.fromJson(Map<String, dynamic> json) {
    return PostLike(
      userId: json['user_id'] as int? ?? 0,
      userName: json['user_name'] as String? ?? '',
      userProfile: json['user_profile'] as String? ?? '',
    );
  }
}

class PostInlineComment {
  const PostInlineComment({
    required this.id,
    required this.userId,
    required this.comment,
    required this.userName,
    required this.userProfile,
    required this.createdAt,
  });

  final int id;
  final int userId;
  final String comment;
  final String userName;
  final String userProfile;
  final DateTime? createdAt;

  factory PostInlineComment.fromJson(Map<String, dynamic> json) {
    return PostInlineComment(
      id: json['id'] as int? ?? 0,
      userId: json['user_id'] as int? ?? 0,
      comment: json['comment'] as String? ?? '',
      userName: json['user_name'] as String? ?? '',
      userProfile: json['user_profile'] as String? ?? '',
      createdAt: _parseDate(json['created_at'] as String?),
    );
  }
}

class PostThreadComment {
  const PostThreadComment({
    required this.id,
    required this.userId,
    required this.comment,
    required this.username,
    required this.avatarUrl,
    required this.createdAt,
    required this.subComments,
  });

  final int id;
  final int userId;
  final String comment;
  final String username;
  final String avatarUrl;
  final DateTime? createdAt;
  final List<PostSubComment> subComments;

  factory PostThreadComment.fromJson(Map<String, dynamic> json) {
    final subRaw = json['subcomments'] as List<dynamic>? ?? const [];
    return PostThreadComment(
      id: json['id'] as int? ?? 0,
      userId: json['user_id'] as int? ?? 0,
      comment: json['comment'] as String? ?? '',
      username:
          json['username'] as String? ?? json['user_name'] as String? ?? '',
      avatarUrl: json['avatar_url'] as String? ??
          json['user_profile'] as String? ??
          '',
      createdAt: _parseDate(json['created_at'] as String?),
      subComments: subRaw
          .map(
            (raw) =>
                PostSubComment.fromJson(Map<String, dynamic>.from(raw as Map)),
          )
          .toList(),
    );
  }
}

class PostSubComment {
  const PostSubComment({
    required this.id,
    required this.userId,
    required this.comment,
    required this.replyUser,
    required this.tagUser,
  });

  final int id;
  final int userId;
  final String comment;
  final PostCommentUser? replyUser;
  final PostCommentUser? tagUser;

  factory PostSubComment.fromJson(Map<String, dynamic> json) {
    return PostSubComment(
      id: json['id'] as int? ?? 0,
      userId: json['user_id'] as int? ?? 0,
      comment: json['comment'] as String? ?? '',
      replyUser: json['reply_user'] != null
          ? PostCommentUser.fromJson(
              Map<String, dynamic>.from(json['reply_user'] as Map),
            )
          : null,
      tagUser: json['tag_user'] != null
          ? PostCommentUser.fromJson(
              Map<String, dynamic>.from(json['tag_user'] as Map),
            )
          : null,
    );
  }
}

class PostCommentUser {
  const PostCommentUser({
    required this.id,
    required this.username,
    required this.avatarUrl,
  });

  final int id;
  final String username;
  final String avatarUrl;

  factory PostCommentUser.fromJson(Map<String, dynamic> json) {
    return PostCommentUser(
      id: json['id'] as int? ?? 0,
      username: json['username'] as String? ?? '',
      avatarUrl: json['avatar_url'] as String? ?? '',
    );
  }
}

DateTime? _parseDate(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  return DateTime.tryParse(raw);
}

int _parseCount(dynamic raw) {
  if (raw is int) return raw;
  if (raw is List) return raw.length;
  return int.tryParse(raw?.toString() ?? '') ?? 0;
}


class HomeFeedTabResponse {
  const HomeFeedTabResponse({
    required this.tab,
    required this.page,
    required this.posts,
  });

  final String tab;
  final int page;
  final List<HomePost> posts;

  factory HomeFeedTabResponse.fromJson(Map<String, dynamic> json) {
    return HomeFeedTabResponse(
      tab: json['tab']?.toString() ?? '',
      page: (json['page'] as num?)?.toInt() ?? 1,
      posts: (json['posts'] as List<dynamic>? ?? [])
          .map((item) => HomePost.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'tab': tab,
        'page': page,
        'posts': posts.map((post) => post.toJson()).toList(),
      };

  HomeFeedTabResponse copyWith({
    String? tab,
    int? page,
    List<HomePost>? posts,
  }) {
    return HomeFeedTabResponse(
      tab: tab ?? this.tab,
      page: page ?? this.page,
      posts: posts ?? this.posts,
    );
  }
}

class HomePost {
  const HomePost({
    required this.id,
    required this.userId,
    this.description,
    this.location,
    this.isCommentEnabled = true,
    this.isLikedCountVisible = true,
    this.visibility,
    this.isPinned = false,
    this.createdAt,
    this.updatedAt,
    this.user,
    this.images = const [],
    this.tags = const [],
    this.comments = const [],
    this.commentCount = 0,
    this.likes = const [],
    this.likeCount = 0,
    this.isLiked = false,
    this.isFollowing = false,
  });

  final int id;
  final int userId;
  final String? description;
  final String? location;
  final bool isCommentEnabled;
  final bool isLikedCountVisible;
  final String? visibility;
  final bool isPinned;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final HomePostUser? user;
  final List<HomePostMedia> images;
  final List<String> tags;
  final List<HomePostComment> comments;
  final int commentCount;
  final List<HomePostLike> likes;
  final int likeCount;
  final bool isLiked;
  final bool isFollowing;

  factory HomePost.fromJson(Map<String, dynamic> json) {
    return HomePost(
      id: (json['id'] as num?)?.toInt() ?? 0,
      userId: (json['user_id'] as num?)?.toInt() ?? 0,
      description: json['description']?.toString(),
      location: json['location']?.toString(),
      isCommentEnabled: (json['is_comment_enabled'] as num?)?.toInt() == 1,
      isLikedCountVisible:
          (json['is_liked_count_visible'] as num?)?.toInt() != 0,
      visibility: json['visibity']?.toString(),
      isPinned: (json['is_pinned'] as num?)?.toInt() == 1,
      createdAt: _parseDate(json['created_at']),
      updatedAt: _parseDate(json['updated_at']),
      user: json['user'] is Map<String, dynamic>
          ? HomePostUser.fromJson(json['user'] as Map<String, dynamic>)
          : null,
      images: (json['images'] as List<dynamic>? ?? [])
          .map((item) => HomePostMedia.fromJson(item as Map<String, dynamic>))
          .toList(),
      tags: (json['tags'] as List<dynamic>? ?? [])
          .map((tag) => tag.toString())
          .toList(),
      comments: (json['comments'] as List<dynamic>? ?? [])
          .map(
            (item) => HomePostComment.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
      commentCount: (json['comment_count'] as num?)?.toInt() ??
          (json['comments'] as List<dynamic>? ?? []).length,
      likes: (json['likes'] as List<dynamic>? ?? [])
          .map((item) => HomePostLike.fromJson(item as Map<String, dynamic>))
          .toList(),
      likeCount: (json['like_count'] as num?)?.toInt() ??
          (json['likes'] as List<dynamic>? ?? []).length,
      isLiked: json['is_liked'] == true,
      isFollowing: json['is_following'] == true,
    );
  }

  HomePost copyWith({
    int? id,
    int? userId,
    String? description,
    String? location,
    bool? isCommentEnabled,
    bool? isLikedCountVisible,
    String? visibility,
    bool? isPinned,
    DateTime? createdAt,
    DateTime? updatedAt,
    HomePostUser? user,
    List<HomePostMedia>? images,
    List<String>? tags,
    List<HomePostComment>? comments,
    int? commentCount,
    List<HomePostLike>? likes,
    int? likeCount,
    bool? isLiked,
    bool? isFollowing,
  }) {
    return HomePost(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      description: description ?? this.description,
      location: location ?? this.location,
      isCommentEnabled: isCommentEnabled ?? this.isCommentEnabled,
      isLikedCountVisible: isLikedCountVisible ?? this.isLikedCountVisible,
      visibility: visibility ?? this.visibility,
      isPinned: isPinned ?? this.isPinned,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      user: user ?? this.user,
      images: images ?? this.images,
      tags: tags ?? this.tags,
      comments: comments ?? this.comments,
      commentCount: commentCount ?? this.commentCount,
      likes: likes ?? this.likes,
      likeCount: likeCount ?? this.likeCount,
      isLiked: isLiked ?? this.isLiked,
      isFollowing: isFollowing ?? this.isFollowing,
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString());
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'description': description,
        'location': location,
        'is_comment_enabled': isCommentEnabled ? 1 : 0,
        'is_liked_count_visible': isLikedCountVisible ? 1 : 0,
        'visibity': visibility,
        'is_pinned': isPinned ? 1 : 0,
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
        'user': user?.toJson(),
        'images': images.map((media) => media.toJson()).toList(),
        'tags': tags,
        'comments': comments.map((comment) => comment.toJson()).toList(),
        'comment_count': commentCount,
        'likes': likes.map((like) => like.toJson()).toList(),
        'like_count': likeCount,
        'is_liked': isLiked,
        'is_following': isFollowing,
      };
}

class HomePostUser {
  const HomePostUser({
    required this.id,
    required this.name,
    this.avatarUrl,
  });

  final int id;
  final String name;
  final String? avatarUrl;

  factory HomePostUser.fromJson(Map<String, dynamic> json) {
    return HomePostUser(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      avatarUrl: json['avatar_url']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'avatar_url': avatarUrl,
      };
}

class HomePostMedia {
  const HomePostMedia({
    required this.id,
    required this.mediaUrl,
    this.mediaType,
    this.thumbnailUrl,
    this.position,
  });

  final int id;
  final String mediaUrl;
  final String? mediaType;
  final String? thumbnailUrl;
  final int? position;

  factory HomePostMedia.fromJson(Map<String, dynamic> json) {
    return HomePostMedia(
      id: (json['id'] as num?)?.toInt() ?? 0,
      mediaUrl: json['media_url']?.toString() ?? '',
      mediaType: json['media_type']?.toString(),
      thumbnailUrl: json['thumbnail_url']?.toString(),
      position: (json['position'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'media_url': mediaUrl,
        'media_type': mediaType,
        'thumbnail_url': thumbnailUrl,
        'position': position,
      };
}

class HomePostComment {
  const HomePostComment({
    required this.id,
    required this.userId,
    required this.comment,
    this.createdAt,
    this.userName,
    this.userProfile,
  });

  final int id;
  final int userId;
  final String comment;
  final DateTime? createdAt;
  final String? userName;
  final String? userProfile;

  factory HomePostComment.fromJson(Map<String, dynamic> json) {
    return HomePostComment(
      id: (json['id'] as num?)?.toInt() ?? 0,
      userId: (json['user_id'] as num?)?.toInt() ?? 0,
      comment: json['comment']?.toString() ?? '',
      createdAt: HomePost._parseDate(json['created_at']),
      userName: json['user_name']?.toString(),
      userProfile: json['user_profile']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'comment': comment,
        'created_at': createdAt?.toIso8601String(),
        'user_name': userName,
        'user_profile': userProfile,
      };
}

class HomePostLike {
  const HomePostLike({
    required this.userId,
    required this.userName,
    this.userProfile,
  });

  final int userId;
  final String userName;
  final String? userProfile;

  factory HomePostLike.fromJson(Map<String, dynamic> json) {
    return HomePostLike(
      userId: (json['user_id'] as num?)?.toInt() ?? 0,
      userName: json['user_name']?.toString() ?? '',
      userProfile: json['user_profile']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'user_name': userName,
        'user_profile': userProfile,
      };
}

class HomeActiveUser {
  const HomeActiveUser({
    required this.id,
    required this.name,
    this.avatarUrl,
  });

  final int id;
  final String name;
  final String? avatarUrl;

  factory HomeActiveUser.fromJson(Map<String, dynamic> json) {
    return HomeActiveUser(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      avatarUrl: json['avatar_url']?.toString(),
    );
  }
}

class HomeActiveUsersResponse {
  const HomeActiveUsersResponse({
    required this.userCount,
    required this.userList,
  });

  final int userCount;
  final List<HomeActiveUser> userList;

  factory HomeActiveUsersResponse.fromJson(Map<String, dynamic> json) {
    final list = (json['userlist'] as List<dynamic>? ?? [])
        .map(
          (item) => HomeActiveUser.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();

    return HomeActiveUsersResponse(
      userCount: (json['usercount'] as num?)?.toInt() ?? list.length,
      userList: list,
    );
  }
}


class CreateFamilyPostRequest {
  final int familyId;
  final int userId;
  final String postType;
  final String content;
  final List<String> mediaUrls;

  CreateFamilyPostRequest({
    required this.familyId,
    required this.userId,
    required this.postType,
    required this.content,
    this.mediaUrls = const [],
  });

  Map<String, dynamic> toJson() {
    return {
      'family_id': familyId,
      'user_id': userId,
      'post_type': postType,
      'content': content,
      'media_urls': mediaUrls,
    };
  }
}

class CreateFamilyPostResponse {
  final bool success;
  final String message;
  final int? postId;

  CreateFamilyPostResponse({
    required this.success,
    required this.message,
    this.postId,
  });

  factory CreateFamilyPostResponse.fromJson(Map<String, dynamic> json) {
    return CreateFamilyPostResponse(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      postId: json['post_id'] is int ? json['post_id'] as int? : null,
    );
  }
}


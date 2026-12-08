class FamilyPostCommentRequest {
  final int postId;
  final int userId;
  final String comment;

  FamilyPostCommentRequest({
    required this.postId,
    required this.userId,
    required this.comment,
  });

  Map<String, dynamic> toJson() => {
        'post_id': postId,
        'user_id': userId,
        'comment': comment,
      };
}

class FamilyPostCommentResponse {
  final bool success;
  final int? commentId;

  FamilyPostCommentResponse({
    required this.success,
    this.commentId,
  });

  factory FamilyPostCommentResponse.fromJson(Map<String, dynamic> json) =>
      FamilyPostCommentResponse(
        success: json['success'] as bool? ?? false,
        commentId: json['comment_id'] is int ? json['comment_id'] as int? : null,
      );
}

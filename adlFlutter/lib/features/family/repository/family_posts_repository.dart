import 'package:grandMastii/core/api/models/api_response.dart';
import 'package:grandMastii/features/family/data_source/family_posts_remote_data_source.dart';
import 'package:grandMastii/features/family/models/family_post.dart';
import 'package:grandMastii/features/family/models/create_family_post.dart';
import 'package:grandMastii/features/family/models/family_post_like_toggle.dart';
import 'package:grandMastii/features/family/models/family_post_details.dart';
import 'package:grandMastii/features/family/models/family_post_comment_request.dart';

class FamilyPostsRepository {
  final FamilyPostsRemoteDataSource _remoteDataSource =
      FamilyPostsRemoteDataSource();

  Future<ApiResponse<FamilyPostsResponse>> fetchFamilyPosts(int familyId) {
    return _remoteDataSource.getFamilyPosts(familyId);
  }

  Future<ApiResponse<CreateFamilyPostResponse>> createFamilyPost({
    required int familyId,
    required int userId,
    required String postType,
    required String content,
    List<String> mediaUrls = const [],
  }) {
    final request = CreateFamilyPostRequest(
      familyId: familyId,
      userId: userId,
      postType: postType,
      content: content,
      mediaUrls: mediaUrls,
    );
    return _remoteDataSource.createFamilyPost(request);
  }

  Future<ApiResponse<FamilyPostLikeToggleResponse>> toggleLike({
    required int postId,
    required int userId,
  }) {
    return _remoteDataSource.toggleLike(postId: postId, userId: userId);
  }

  Future<ApiResponse<FamilyPostDetailsResponse>> fetchPostDetails(
    int postId,
  ) {
    return _remoteDataSource.getPostDetails(postId);
  }

  Future<ApiResponse<FamilyPostCommentResponse>> addComment({
    required int postId,
    required int userId,
    required String comment,
  }) {
    final request = FamilyPostCommentRequest(
      postId: postId,
      userId: userId,
      comment: comment,
    );
    return _remoteDataSource.addComment(request);
  }
}


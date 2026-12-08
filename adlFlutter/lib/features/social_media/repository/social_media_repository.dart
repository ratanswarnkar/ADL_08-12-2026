import 'package:grandMastii/core/api/models/api_response.dart';
import 'package:grandMastii/core/api/services/subscription_manager.dart';
import 'package:grandMastii/core/utils/cloudinary_service.dart';
import 'package:grandMastii/features/social_media/models/post_detail.dart';
import 'package:image_picker/image_picker.dart';
import '../data_source/social_media_remote_data_source.dart';

class SocialMediaRepository {
  final SocialMediaRemoteDataSource _remoteDataSource =
      SocialMediaRemoteDataSource();

  /// Upload images to Cloudinary with organized folder structure
  /// 
  /// Structure: posts/{userId}/{year}/{month}/images/{uniqueFilename}
  Future<List<String>> uploadImages({
    required List<XFile> images,
    required int userId,
  }) async {
    final imagePaths = images.map((file) => file.path).toList();
    return await CloudinaryService.uploadPostImages(
      imagePaths: imagePaths,
      userId: userId,
    );
  }

  /// Upload recorded audio clips to Cloudinary with organized folder structure
  /// 
  /// Structure: posts/{userId}/{year}/{month}/audio/{uniqueFilename}
  Future<List<String>> uploadAudios({
    required List<String> audioPaths,
    required int userId,
  }) async {
    return await CloudinaryService.uploadPostAudios(
      audioPaths: audioPaths,
      userId: userId,
    );
  }

  /// Create a new post
  Future<ApiResponse<Map<String, dynamic>>> createPost({
    required int userId,
    required String description,
    String? location,
    required bool isCommentEnabled,
    required bool isLikedCountVisible,
    required List<String> imageUrls,
    required List<String> audioUrls,
    required List<String> tags,
    required String visibility,
  }) async {
    // Convert image URLs to the required format
    final imageMedia = imageUrls
        .map((url) => {
              'media_url': url,
              'media_type': 'image',
            })
        .toList();

    final audioMedia = audioUrls
        .map((url) => {
              'media_url': url,
              'media_type': 'audio',
            })
        .toList();

    final mediaPayload = [...imageMedia, ...audioMedia];

    return await _remoteDataSource.createPost(
      userId: userId,
      description: description,
      location: location,
      isCommentEnabled: isCommentEnabled,
      isLikedCountVisible: isLikedCountVisible,
      media: mediaPayload,
      tags: tags,
      visibility: visibility,
    );
  }

  Future<ApiResponse<Map<String, dynamic>>> likePost({
    required int userId,
    required int postId,
  }) {
    return _remoteDataSource.likePost(userId: userId, postId: postId);
  }

  Future<ApiResponse<Map<String, dynamic>>> deletePost({
    required int userId,
    required int postId,
  }) {
    return _remoteDataSource.deletePost(userId: userId, postId: postId);
  }

  Future<PostDetailResponse?> fetchPostDetails({
    required int postId,
    required int userId,
  }) async {
    final response =
        await _remoteDataSource.fetchPostDetails(postId: postId, userId: userId);
    if (!response.isSuccess || response.data == null) return null;
    
    final data = response.data;
    if (data is! Map<String, dynamic>) return null;
    
    // Check API response status
    final status = data['status'] as bool? ?? false;
    if (!status) return null;
    
    // Extract post and comments from response
    return PostDetailResponse.fromJson(data);
  }

  Future<ApiResponse<Map<String, dynamic>>> addComment({
    required int userId,
    required int postId,
    required String comment,
    int? parentId,
    int? taggedUserId,
  }) {
    return _remoteDataSource.addComment(
      userId: userId,
      postId: postId,
      comment: comment,
      parentId: parentId,
      taggedUserId: taggedUserId,
    );
  }

  Future<ApiResponse<Map<String, dynamic>>> followUser({
    required int userId,
    required int followerId,
    int? postId,
  }) async {
    final response = await _remoteDataSource.followUser(
      userId: userId,
      followerId: followerId,
      postId: postId,
    );

    // Subscribe to topic on successful follow using SubscriptionManager
    if (response.isSuccess) {
      try {
        await SubscriptionManager.instance.subscribeToUserTopic(userId);
      } catch (e) {
        // Log error but don't fail the follow operation
        print('[SocialMediaRepository] Failed to subscribe to user topic: $e');
      }
    }

    return response;
  }


  Future<ApiResponse<Map<String, dynamic>>> unfollowUser({
    required int userId,
    required int followerId,
  }) async {
    final response = await _remoteDataSource.unfollowUser(
      userId: userId,
      followerId: followerId,
    );

    // Unsubscribe from topic on successful unfollow using SubscriptionManager
    if (response.isSuccess) {
      try {
        await SubscriptionManager.instance.unsubscribeFromUserTopic(userId);
      } catch (e) {
        // Log error but don't fail the unfollow operation
        print('[SocialMediaRepository] Failed to unsubscribe from user topic: $e');
      }
    }

    return response;
  }
}


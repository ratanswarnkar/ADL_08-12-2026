import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/features/family/models/family_post.dart';
import 'package:grandMastii/features/family/models/family_post_details.dart';
import 'package:grandMastii/features/family/repository/family_posts_repository.dart';

final _familyPostsRepositoryProvider = Provider<FamilyPostsRepository>((ref) {
  return FamilyPostsRepository();
});

final familyPostsProvider =
    FutureProvider.family<List<FamilyPost>, int>((ref, familyId) async {
  final repository = ref.read(_familyPostsRepositoryProvider);
  final response = await repository.fetchFamilyPosts(familyId);

  if (!response.isSuccess || response.data == null) {
    throw response.error ??
        Exception('Failed to load family posts for familyId=$familyId');
  }

  final parsed = response.data!;
  return parsed.posts;
});

final familyPostDetailsProvider =
    FutureProvider.family<FamilyPostDetailsResponse?, int>((ref, postId) async {
  final repository = ref.read(_familyPostsRepositoryProvider);
  final response = await repository.fetchPostDetails(postId);

  if (!response.isSuccess || response.data == null) {
    return null;
  }

  return response.data!;
});


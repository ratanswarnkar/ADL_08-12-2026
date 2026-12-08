import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/chat/utils/conversation_utils.dart';
import 'package:grandMastii/features/family/models/family_post_details.dart';
import 'package:grandMastii/features/family/providers/family_posts_provider.dart';
import 'package:grandMastii/features/family/repository/family_posts_repository.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/social_media/providers/post_interaction_provider.dart';
import 'package:grandMastii/generated/assets.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';

class FamilyPostDetailsScreen extends ConsumerStatefulWidget {
  const FamilyPostDetailsScreen({super.key, required this.postId});

  final int postId;

  @override
  ConsumerState<FamilyPostDetailsScreen> createState() =>
      _FamilyPostDetailsScreenState();
}

class _FamilyPostDetailsScreenState
    extends ConsumerState<FamilyPostDetailsScreen> {
  final _commentController = TextEditingController();
  final FamilyPostsRepository _repository = FamilyPostsRepository();
  final Set<int> _locallyLikedPostIds = {};
  final Set<int> _locallyFollowedUserIds = {};
  bool _isCommentSubmitting = false;
  final List<FamilyPostComment> _optimisticComments = [];

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  bool _isLiked(FamilyPostDetail post) {
    return _locallyLikedPostIds.contains(post.id);
  }

  int _displayLikes(FamilyPostDetail post) {
    return post.likesCount + (_isLiked(post) ? 1 : 0);
  }

  Future<void> _onToggleLike(FamilyPostDetail post) async {
    final user = ref.read(localUserProvider).value;
    if (user == null) return;

    final already = _locallyLikedPostIds.contains(post.id);
    setState(() {
      if (already) {
        _locallyLikedPostIds.remove(post.id);
      } else {
        _locallyLikedPostIds.add(post.id);
      }
    });

    final res = await _repository.toggleLike(postId: post.id, userId: user.id);
    if (!res.isSuccess) {
      setState(() {
        if (already) {
          _locallyLikedPostIds.add(post.id);
        } else {
          _locallyLikedPostIds.remove(post.id);
        }
      });
    }
  }

  String _formatTime(DateTime? dt) {
    if (dt == null) return '';
    final local = dt.toLocal();
    final h = local.hour.toString().padLeft(2, '0');
    final m = local.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Future<void> _submitComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty || _isCommentSubmitting) return;

    final user = ref.read(localUserProvider).value;
    if (user == null) {
      showErrorMessage(context, 'Please login to comment');
      return;
    }

    setState(() => _isCommentSubmitting = true);

    final response = await _repository.addComment(
      postId: widget.postId,
      userId: user.id,
      comment: text,
    );

    if (!mounted) return;
    setState(() => _isCommentSubmitting = false);

    if (response.isSuccess) {
      final optimistic = FamilyPostComment(
        id: response.data?.commentId ?? -1,
        userId: user.id,
        username: user.name ?? user.username,
        avatarUrl: user.avatarUrl,
        content: text,
        createdAt: DateTime.now(),
        likesCount: 0,
      );
      setState(() {
        _commentController.clear();
        _optimisticComments.add(optimistic);
      });
      ref.invalidate(familyPostDetailsProvider(widget.postId));
      await ref.read(familyPostDetailsProvider(widget.postId).future);
      if (!mounted) return;
      setState(() => _optimisticComments.remove(optimistic));
      showSuccessMessage(context, 'Comment posted');
    } else {
      showErrorMessage(
        context,
        response.error?.message ?? 'Failed to post comment',
      );
    }
  }

  bool _isFollowing(FamilyPostDetail post) {
    return _locallyFollowedUserIds.contains(post.userId);
  }

  bool _isCurrentUserPost(FamilyPostDetail post) {
    final currentUser = ref.read(localUserProvider).value;
    return currentUser != null && currentUser.id == post.userId;
  }

  Future<void> _handleFollowTap(FamilyPostDetail post) async {
    final user = ref.read(localUserProvider).value;
    if (user == null) {
      showErrorMessage(context, 'Please login to follow');
      return;
    }
    if (user.id == post.userId) {
      showErrorMessage(context, 'You cannot follow yourself');
      return;
    }

    final isCurrentlyFollowing = _isFollowing(post);
    final success = isCurrentlyFollowing
        ? await ref
              .read(postInteractionProvider.notifier)
              .unfollowUser(userId: post.userId)
        : await ref
              .read(postInteractionProvider.notifier)
              .followUser(userId: post.userId);

    if (!mounted) return;

    if (success) {
      setState(() {
        if (isCurrentlyFollowing) {
          _locallyFollowedUserIds.remove(post.userId);
        } else {
          _locallyFollowedUserIds.add(post.userId);
        }
      });
      showSuccessMessage(
        context,
        isCurrentlyFollowing
            ? 'You unfollowed this user'
            : 'You are now following this user',
      );
    } else {
      final error =
          ref.read(postInteractionProvider).errorMessage ??
          'Failed to ${isCurrentlyFollowing ? 'unfollow' : 'follow'} user';
      showErrorMessage(context, error);
    }
  }

  void _openChat(FamilyPostDetail post) {
    final currentUser = ref.read(localUserProvider).value;
    if (currentUser == null) {
      showErrorMessage(context, 'Please sign in to start a chat');
      return;
    }
    if (currentUser.id == post.userId) {
      showErrorMessage(context, 'You cannot chat with yourself');
      return;
    }
    final conversationId = ConversationUtils.generateConversationId(
      currentUser.id,
      post.userId,
    );
    context.push(
      RoutePath.chatDetail,
      extra: {
        'conversationId': conversationId,
        'otherUserId': post.userId,
        'contactName': post.username.isNotEmpty
            ? post.username
            : 'Family member',
        'contactAvatarUrl': post.avatarUrl,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    ScreenSize.init(context);
    final detailsAsync = ref.watch(familyPostDetailsProvider(widget.postId));

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black87),
          onPressed: () => context.pop(),
        ),
        centerTitle: true,
        title: const Text(
          'Details',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: detailsAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColor.primary),
        ),
        error: (_, __) => const Center(child: Text('Failed to load post')),
        data: (response) {
          if (response == null || response.post == null) {
            return const Center(child: Text('Post not found'));
          }

          final post = response.post!;
          final comments = [...response.comments, ..._optimisticComments];

          return Column(
            children: [
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(familyPostDetailsProvider(widget.postId));
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Flexible(
                        flex: 2,
                        child: SingleChildScrollView(
                          physics: const ClampingScrollPhysics(),
                          padding: EdgeInsets.only(
                            left: AppSpacing.md,
                            right: AppSpacing.md,
                            bottom: AppSpacing.sm,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildPostHeader(post),
                              SizedBox(height: AppSpacing.sm),
                              AppText(
                                post.content,
                                fontSize: 12,
                                color: Colors.black87,
                              ),
                              if (post.media.isNotEmpty) ...[
                                SizedBox(height: AppSpacing.xs),
                                _buildMediaGrid(post.media),
                              ],
                              // SizedBox(height: AppSpacing.sm),
                              _buildActions(post),
                              Divider(),
                              // SizedBox(height: AppSpacing.md),
                              // _buildGiftList(),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(
                          left: AppSpacing.md,
                          right: AppSpacing.md,
                          top: AppSpacing.sm,
                        ),
                        child: _buildCommentSectionHeader(
                          comments.length,
                          post.commentsCount + _optimisticComments.length,
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: ListView.builder(
                          physics: const ClampingScrollPhysics(
                            parent: AlwaysScrollableScrollPhysics(),
                          ),
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          padding: EdgeInsets.only(
                            left: AppSpacing.md,
                            right: AppSpacing.md,
                            top: AppSpacing.sm,
                            bottom: AppSpacing.md,
                          ),
                          itemCount: comments.isEmpty ? 1 : comments.length,
                          itemBuilder: (context, index) {
                            if (comments.isEmpty) {
                              return Padding(
                                padding: EdgeInsets.symmetric(
                                  vertical: AppSpacing.lg,
                                ),
                                child: Center(
                                  child: AppText(
                                    'No comments yet',
                                    fontSize: 13,
                                    color: Colors.black54,
                                  ),
                                ),
                              );
                            }
                            return _buildCommentItem(comments[index]);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              _buildCommentInput(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPostHeader(FamilyPostDetail post) {
    return Row(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColor.gold.withValues(alpha: 0.8),
                  width: 2,
                ),
              ),
              child: ClipOval(
                child: post.avatarUrl.isNotEmpty
                    ? CachedImage(imageUrl: post.avatarUrl, fit: BoxFit.cover)
                    : Container(
                        color: Colors.grey.shade300,
                        child: const Icon(Icons.person),
                      ),
              ),
            ),
            Positioned.fill(
              child: Image.asset(
                Assets.assets.images.userProfile.avtarfram.path,
                fit: BoxFit.contain,
              ),
            ),
          ],
        ),
        SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                post.username.isNotEmpty ? post.username : 'Family member',
                fontSize: 12,
                color: Colors.black87,
                fontWeight: FontWeight.w600,
              ),
              if (post.createdAt != null)
                AppText(
                  _formatTime(post.createdAt),
                  fontSize: 11,
                  color: Colors.black54,
                ),
            ],
          ),
        ),
        if (!_isCurrentUserPost(post))
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              side: BorderSide(
                color: AppColor.gold.withValues(alpha: 0.8),
                width: 1,
              ),
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: 6,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            onPressed: () => _handleFollowTap(post),
            child: AppText(
              _isFollowing(post) ? 'Following' : 'Follow',
              fontSize: 12,
              color: Colors.black87,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );
  }

  Widget _buildMediaGrid(List<FamilyPostMedia> media) {
    final urls = media
        .map((m) => m.mediaUrl)
        .where((u) => u.isNotEmpty)
        .toList();
    if (urls.isEmpty) return const SizedBox.shrink();

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 4,
        mainAxisSpacing: 4,
        childAspectRatio: 0.9,
      ),
      itemCount: urls.length,
      itemBuilder: (context, index) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: CachedImage(imageUrl: urls[index], fit: BoxFit.cover),
        );
      },
    );
  }

  Widget _buildActions(FamilyPostDetail post) {
    return Row(
      children: [
        GestureDetector(
          onTap: () => _onToggleLike(post),
          child: Row(
            children: [
              Icon(
                Icons.thumb_up_alt_outlined,
                size: 18,
                color: _isLiked(post) ? Colors.blue : Colors.black54,
              ),
              SizedBox(width: 4),
              AppText(
                _displayLikes(post).toString(),
                fontSize: 12,
                color: Colors.black87,
              ),
            ],
          ),
        ),
        SizedBox(width: 16),
        Row(
          children: [
            Icon(Icons.chat_bubble_outline, size: 18, color: Colors.black54),
            SizedBox(width: 4),
            AppText(
              post.commentsCount.toString(),
              fontSize: 12,
              color: Colors.black87,
            ),
          ],
        ),
        const Spacer(),
        if (!_isCurrentUserPost(post))
          GestureDetector(
            onTap: () => _openChat(post),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF4CAF50),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.bolt, size: 14, color: Colors.white),
                  SizedBox(width: 2),
                  AppText(
                    'Chat',
                    fontSize: 11,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildGiftList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            AppText(
              'Gift list',
              fontSize: 13,
              color: Colors.black87,
              fontWeight: FontWeight.w600,
            ),
            GestureDetector(
              onTap: () {},
              child: AppText(
                '0 people send gifts >',
                fontSize: 11,
                color: Colors.black54,
              ),
            ),
          ],
        ),
        SizedBox(height: AppSpacing.xs),
        Container(
          padding: EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Icon(Icons.card_giftcard, size: 32, color: Colors.grey.shade600),
              SizedBox(width: AppSpacing.sm),
              AppText('Gift list', fontSize: 12, color: Colors.black54),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCommentSectionHeader(int commentCount, int totalCount) {
    return Row(
      children: [
        AppText(
          'Comment $commentCount',
          fontSize: 13,
          color: Colors.black87,
          fontWeight: FontWeight.w600,
        ),
        Container(
          margin: const EdgeInsets.only(left: 6),
          width: 32,
          height: 1.5,
          color: AppColor.gold,
        ),
        const SizedBox(width: 8),
        AppText('$totalCount likes', fontSize: 12, color: Colors.black54),
      ],
    );
  }

  Widget _buildCommentItem(FamilyPostComment comment) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: Colors.grey.shade300,
            backgroundImage:
                comment.avatarUrl != null && comment.avatarUrl!.isNotEmpty
                ? NetworkImage(comment.avatarUrl!)
                : null,
            child: comment.avatarUrl == null || comment.avatarUrl!.isEmpty
                ? const Icon(Icons.person, color: Colors.grey)
                : null,
          ),
          SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AppText(
                      comment.username ?? 'User',
                      fontSize: 12,
                      color: Colors.black87,
                      fontWeight: FontWeight.w600,
                    ),
                    if (comment.createdAt != null) ...[
                      SizedBox(width: 6),
                      AppText(
                        _formatTime(comment.createdAt),
                        fontSize: 11,
                        color: Colors.black54,
                      ),
                    ],
                  ],
                ),
                AppText(comment.content, fontSize: 12, color: Colors.black87),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentInput() {
    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.sm,
        AppSpacing.xs,
        AppSpacing.sm,
        AppSpacing.xs + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: 6,
              ),
              // decoration: BoxDecoration(
              //   color: Colors.grey.shade200,
              //   borderRadius: BorderRadius.circular(20),
              // ),
              child: TextField(
                controller: _commentController,
                enabled: !_isCommentSubmitting,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _submitComment(),
                decoration: InputDecoration(
                  hintText: 'Comment and make friends',
                  hintStyle: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                  border: InputBorder.none,
                  isDense: true,
                ),
              ),
            ),
          ),
          SizedBox(width: AppSpacing.sm),
          Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: IconButton(
              onPressed: _isCommentSubmitting ? null : _submitComment,
              icon: _isCommentSubmitting
                  ? SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColor.gold,
                      ),
                    )
                  : Icon(Icons.send_rounded, color: AppColor.gold, size: 22),
            ),
          ),
          // IconButton(
          //   onPressed: () {},
          //   icon: Icon(Icons.card_giftcard, color: AppColor.gold, size: 24),
          // ),
        ],
      ),
    );
  }
}

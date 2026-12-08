import 'dart:async';

import 'package:grandMastii/core/localization/extensions/translation_extension.dart';
import 'package:grandMastii/core/localization/models/translation_keys.dart';
import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/theme/back_ground_theme.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/core/utils/audio_playback_coordinator.dart';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/shared/widgets/app_bar_back_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';

import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/home/providers/home_posts_provider.dart';
import 'package:grandMastii/features/social_media/models/post_detail.dart';
import 'package:grandMastii/features/social_media/providers/post_details_provider.dart';
import 'package:grandMastii/features/social_media/providers/post_details_state.dart';
import 'package:grandMastii/features/social_media/providers/post_state_cache_provider.dart';
import 'package:grandMastii/features/social_media/widgets/animated_like_button.dart';
import '../providers/post_interaction_provider.dart';

class PostDetailsScreen extends ConsumerStatefulWidget {
  const PostDetailsScreen({super.key, required this.post});

  final Map<String, dynamic> post;

  @override
  ConsumerState<PostDetailsScreen> createState() => _PostDetailsScreenState();
}

class _PostDetailsScreenState extends ConsumerState<PostDetailsScreen> {
  late final PageController _pageController;
  late final ScrollController _scrollController;
  late final FocusNode _commentFocusNode;
  int _currentPage = 0;
  bool _isLiking = false;
  late final int _postId;
  PostDetail? _initialDetail;
  late final bool _hasInitialPayload;
  int? _replyParentId;
  int? _replyTaggedUserId;
  String? _replyUsername;
  String? _replyTaggedAvatarUrl;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      initialPage: widget.post['image_index'] ?? 0,
    );
    _scrollController = ScrollController();
    _commentFocusNode = FocusNode();
    _currentPage = widget.post['image_index'] ?? 0;
    final payload = widget.post;
    _hasInitialPayload = _payloadHasContent(payload);
    _initialDetail = _hasInitialPayload
        ? PostDetail.fromFallback(payload)
        : null;

    final passedPostId =
        _extractId(payload['postId']) ?? _extractId(payload['id']);
    _postId = passedPostId ?? _initialDetail?.id ?? 0;

    if (_initialDetail != null && _initialDetail!.id > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(postStateCacheProvider.notifier)
            .updatePostState(
              postId: _initialDetail!.id,
              isLiked: _initialDetail!.isLiked,
              likeCount: _initialDetail!.likeCount,
              commentCount: _initialDetail!.commentCount,
              isOptimistic: false,
            );
      });
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _scrollController.dispose();
    _commentFocusNode.dispose();
    super.dispose();
  }

  final _searchCon = TextEditingController();
  @override
  Widget build(BuildContext context) {
    ScreenSize.init(context);

    ref.listen<Set<int>>(deletedPostIdsProvider, (previous, next) {
      if (next.contains(_postId) && context.canPop()) {
        context.pop();
      }
    });

    final userAsync = ref.watch(localUserProvider);

    return userAsync.when(
      loading: () => const Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            backgroundColor: AppColor.white,
            strokeWidth: 2,
          ),
        ),
      ),
      error: (_, __) =>
          const Scaffold(body: Center(child: AppText('Unable to load user'))),
      data: (user) {
        if (user == null) {
          return const Scaffold(
            body: Center(child: AppText('User not available')),
          );
        }

        final args = PostDetailsArgs(
          postId: _postId,
          userId: user.id,
          initialPayload: _hasInitialPayload ? widget.post : null,
        );
        final detailsState = ref.watch(postDetailsProvider(args));
        final interactionState = ref.watch(postInteractionProvider);
        final cachedPostState = ref.watch(postStateProvider(_postId));
        final hasRemoteData = detailsState.hasRemoteData;
        final attemptedFetch = detailsState.hasAttemptedFetch;

        final showLoading =
            !hasRemoteData && (detailsState.isLoading || !attemptedFetch);
        if (showLoading) {
          return _buildStatusScaffold(
            context,
            const CircularProgressIndicator(
              color: AppColor.white,
              strokeWidth: 2,
            ),
          );
        }

        final showUnavailable = attemptedFetch && !hasRemoteData;
        if (showUnavailable) {
          final message =
              detailsState.errorMessage ?? 'Post is no longer available.';
          return _buildStatusScaffold(
            context,
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppText(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyles.body(
                    context,
                  ).copyWith(color: Colors.redAccent),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () =>
                      ref.read(postDetailsProvider(args).notifier).refresh(),
                  child: const Text('Retry'),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  child: const Text('Go back'),
                ),
              ],
            ),
          );
        }

        final showErrorBanner =
            detailsState.errorMessage != null && hasRemoteData;
        if (showErrorBanner && detailsState.post == null) {
          return _buildStatusScaffold(
            context,
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppText(
                  detailsState.errorMessage!,
                  textAlign: TextAlign.center,
                  style: TextStyles.body(
                    context,
                  ).copyWith(color: Colors.redAccent),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () =>
                      ref.read(postDetailsProvider(args).notifier).refresh(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        final hasDataOrFallback =
            (hasRemoteData && detailsState.post != null) ||
            (attemptedFetch && !hasRemoteData && _initialDetail != null);
        if (!hasDataOrFallback) {
          return _buildStatusScaffold(
            context,
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppText(
                  'Post not available.',
                  style: TextStyles.body(
                    context,
                  ).copyWith(color: AppColor.white.withValues(alpha: .8)),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  child: const Text('Go back'),
                ),
              ],
            ),
          );
        }

        final postDetail = hasRemoteData ? detailsState.post! : _initialDetail!;

        // Initialize cache if not already set
        if (cachedPostState == null && postDetail.id > 0) {
          Future.microtask(() {
            ref
                .read(postStateCacheProvider.notifier)
                .updatePostState(
                  postId: postDetail.id,
                  isLiked: postDetail.isLiked,
                  likeCount: postDetail.likeCount,
                  commentCount: postDetail.commentCount,
                  isOptimistic: false,
                );
          });
        }

        final images = postDetail.imageMedia
            .map((m) => _ensureHttps(m.url))
            .toList();
        final audioClips = postDetail.audioMedia
            .map((m) => _ensureHttps(m.url))
            .toList();

        // Use cached state if available (for immediate updates), otherwise use provider state
        final likeCount =
            cachedPostState?.likeCount ??
            detailsState.post?.likeCount ??
            _initialDetail?.likeCount ??
            0;
        final hasLiked =
            cachedPostState?.isLiked ??
            detailsState.post?.isLiked ??
            _initialDetail?.isLiked ??
            false;
        final tags = postDetail.tags;

        // final scaffold =
        return Scaffold(
          extendBodyBehindAppBar: true,
          backgroundColor: Colors.transparent,
          appBar: _buildAppBar(context),
          body: AppImageBackground(
            child: SafeArea(
              bottom: true,
              child: Padding(
                padding: EdgeInsets.only(top: kToolbarHeight*0.3),
                child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showErrorBanner)
                  Padding(
                    padding: EdgeInsets.all(AppSpacing.md),
                    child: AppText(
                      detailsState.errorMessage!,
                      style: TextStyles.body(
                        context,
                      ).copyWith(color: Colors.redAccent),
                    ),
                  )
                else ...[
                  Expanded(
                    child: SingleChildScrollView(
                      controller: _scrollController,
                      padding: EdgeInsets.only(
                        bottom: AppSpacing.bottomPad(context) + AppSpacing.lg,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // SizedBox(height: AppSpacing.md),
                          if (images.isNotEmpty) ...[
                            _buildMediaCarousel(
                              images,
                              postDetail.user.displayName,
                              hasLiked: hasLiked,
                              likeCount: likeCount,
                            ),
                            SizedBox(height: AppSpacing.lg),
                          ],
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildAuthorRow(
                                  context,
                                  profilePic: postDetail.user.avatarUrl,
                                  username: postDetail.user.displayName,
                                  isFollowed: postDetail.isFollowing,
                                  postTime: _formatTimestamp(
                                    postDetail.createdAt,
                                  ),
                                  userId: postDetail.userId > 0
                                      ? postDetail.userId
                                      : postDetail.user.id,
                                  isCurrentUserPost:
                                      user.id == postDetail.userId,
                                  postId: postDetail.id,
                                ),
                                if (postDetail.description.isNotEmpty) ...[
                                  SizedBox(height: AppSpacing.md),
                                  AppText(
                                    postDetail.description,
                                    style: TextStyles.body1(context).copyWith(
                                      color: AppColor.white.withValues(
                                        alpha: .8,
                                      ),
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                                if (tags.isNotEmpty) ...[
                                  SizedBox(height: AppSpacing.sm),
                                  Wrap(
                                    spacing: AppSpacing.sm,
                                    runSpacing: AppSpacing.xs,
                                    children: tags
                                        .map(
                                          (tag) => Container(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: AppSpacing.sm,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.white.withValues(
                                                alpha: .1,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                            child: AppText(
                                              tag.startsWith('#')
                                                  ? tag
                                                  : '#$tag',
                                              style: TextStyles.caption(
                                                context,
                                              ).copyWith(color: AppColor.white),
                                            ),
                                          ),
                                        )
                                        .toList(),
                                  ),
                                ],
                                if (audioClips.isNotEmpty) ...[
                                  SizedBox(height: AppSpacing.sm),
                                  _DetailVoiceList(audioUrls: audioClips),
                                ],
                                SizedBox(height: AppSpacing.sm),
                                if (images.isEmpty) ...[
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: _buildLikeButton(
                                      context,
                                      hasLiked: hasLiked,
                                      likeCount: likeCount,
                                    ),
                                  ),
                                  SizedBox(height: AppSpacing.sm),
                                ],
                                Divider(
                                  color: Colors.grey.shade100,
                                  thickness: .2,
                                ),
                                AppText(
                                  'Comments: ${cachedPostState?.commentCount ?? postDetail.commentCount}',
                                  style: TextStyles.body(context).copyWith(
                                    color: AppColor.white.withValues(
                                      alpha: .85,
                                    ),
                                  ),
                                ),
                                AppSpacing.sizedBoxMd,
                                _CommentsSection(
                                  comments: detailsState.comments,
                                  onReply:
                                      ({
                                        required int parentId,
                                        required String username,
                                        int? taggedUserId,
                                        String? taggedAvatarUrl,
                                      }) {
                                        _startReply(
                                          parentId: parentId,
                                          username: username,
                                          taggedUserId: taggedUserId,
                                          taggedAvatarUrl: taggedAvatarUrl,
                                        );
                                      },
                                ),
                                SizedBox(height: ScreenSize.height / 15),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
        bottomSheet: Container(
            padding: EdgeInsets.only(
              left: AppSpacing.md,
              right: AppSpacing.md,
              top: AppSpacing.sm,
              bottom: AppSpacing.bottomPad(context),
            ),
            decoration: BoxDecoration(
              color: const Color(0xFF001a3d).withValues(alpha: 0.95),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _CommentInputField(
                    controller: _searchCon,
                    focusNode: _commentFocusNode,
                    onSubmitted: (comment) => _handleAddComment(comment),
                    isSubmitting: interactionState.isProcessing,
                    replyingTo: _replyUsername,
                    onCancelReply: _clearReplyTarget,
                  ),
                ),
                AppSpacing.sizedBoxLg,
                if (interactionState.isProcessing)
                  Container(
                    width: AspectSize.scale(context, 35),
                    height: AspectSize.scale(context, 35),
                    padding: const EdgeInsets.all(8),
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(AppColor.white),
                    ),
                  )
                else
                  GestureDetector(
                    onTap: () {
                      final comment = _searchCon.text.trim();
                      if (comment.isNotEmpty &&
                          !interactionState.isProcessing) {
                        _handleAddComment(comment);
                      }
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColor.white,
                      ),
                      child: Icon(
                        CupertinoIcons.arrow_right_circle_fill,
                        color: Colors.purple,
                        size: AspectSize.scale(context, 35),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMediaCarousel(
    List<String> images,
    String username, {
    required bool hasLiked,
    required int likeCount,
  }) {
    final height = ScreenSize.height * 0.5;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: SizedBox(
          height: height,
          child: Stack(
            children: [
              PageView.builder(
                controller: _pageController,
                itemCount: images.length,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                itemBuilder: (_, index) {
                  return GestureDetector(
                    onTap: () {
                      context.push(
                        RoutePath.viewPostImage,
                        extra: {'img': images[index], 'name': username},
                      );
                    },
                    child: CachedImage(
                      imageUrl: images[index],
                      fit: BoxFit.contain,
                      // width: double.infinity,
                    ),
                  );
                },
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: .35),
                          Colors.transparent,
                          Colors.black.withValues(alpha: .35),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: AppSpacing.lg,
                right: AppSpacing.lg,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: .4),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: AppText(
                    '${_currentPage + 1}/${images.length}',
                    style: TextStyles.caption(
                      context,
                    ).copyWith(color: AppColor.white),
                  ),
                ),
              ),
              Positioned(
                bottom: AppSpacing.md,
                left: 0,
                right: 0,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ...List.generate(
                        images.length,
                        (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: EdgeInsets.symmetric(
                            horizontal: AppSpacing.xs,
                          ),
                          height: 8,
                          width: _currentPage == index ? 16 : 8,
                          decoration: BoxDecoration(
                            color: _currentPage == index
                                ? AppColor.primary
                                : Colors.white.withValues(alpha: .4),
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      Spacer(),
                      _buildLikeButton(
                        context,
                        hasLiked: hasLiked,
                        likeCount: likeCount,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAuthorRow(
    BuildContext context, {
    required String profilePic,
    required String username,
    required bool isFollowed,
    required String postTime,
    int? userId,
    bool isCurrentUserPost = false,
    int? postId,
  }) {
    return Row(
      children: [
        GestureDetector(
          onTap: userId != null && userId > 0
              ? () {
                  context.push(
                    RoutePath.userProfileVisit,
                    extra: {'userId': userId},
                  );
                }
              : null,
          child: CachedCircleAvatar(imageUrl: profilePic, radius: 28),
        ),
        SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: userId != null && userId > 0
                    ? () {
                        context.push(
                          RoutePath.userProfileVisit,
                          extra: {'userId': userId},
                        );
                      }
                    : null,
                child: AppText(
                  username,
                  style: TextStyles.heading4(context).copyWith(
                    color: AppColor.white,
                    // decoration: userId != null && userId > 0
                    //     ? TextDecoration.underline
                    //     : null,
                    decorationColor: AppColor.white.withValues(alpha: 0.5),
                  ),
                ),
              ),
              SizedBox(height: AppSpacing.xs),
              AppText(
                postTime,
                style: TextStyles.caption(
                  context,
                ).copyWith(color: AppColor.white.withValues(alpha: .55)),
              ),
            ],
          ),
        ),
        // Only show follow button if it's not the current user's post
        if (!isCurrentUserPost && userId != null && userId > 0)
          GestureDetector(
            onTap: postId != null && postId > 0
                ? () => _handleFollowTap(userId, postId)
                : null,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: isFollowed
                    ? Colors.white.withValues(alpha: .12)
                    : AppColor.activeBlue,
                borderRadius: BorderRadius.circular(20),
              ),
              child: AppText(
                isFollowed ? 'Following' : 'Follow',
                style: TextStyles.viewAllBtn(
                  context,
                ).copyWith(color: AppColor.white, fontWeight: FontWeight.w600),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildLikeButton(
    BuildContext context, {
    required bool hasLiked,
    required int likeCount,
  }) {
    return AnimatedLikeButton(
      hasLiked: hasLiked,
      likeCount: likeCount,
      onTap: _handleLike,
      icon: CupertinoIcons.hand_thumbsup,
      likedIcon: CupertinoIcons.hand_thumbsup_fill,
      size: 22,
      color: Colors.grey,
      likedColor: AppColor.primary,
      backgroundColor: Colors.white,
      borderRadius: BorderRadius.circular(7),
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      labelStyle: TextStyles.body1(
        context,
      ).copyWith(color: Colors.black, fontWeight: FontWeight.w600),
    );
  }

  Future<void> _handleLike() async {
    if (_isLiking || _postId == 0) return;

    final interactionState = ref.read(postInteractionProvider);
    if (interactionState.isProcessing) {
      return; // Prevent multiple simultaneous requests
    }

    setState(() => _isLiking = true);

    final userAsync = ref.read(localUserProvider);
    final user = userAsync.hasValue ? userAsync.value : null;
    if (user == null) {
      setState(() => _isLiking = false);
      return;
    }

    // The toggleLike method in postInteractionProvider now handles:
    // 1. Optimistic cache update
    // 2. API call
    // 3. Cache update with server response or revert on error
    // No need for manual state updates here - the cache will trigger UI rebuild
    final liked = await ref
        .read(postInteractionProvider.notifier)
        .toggleLike(_postId);

    if (!mounted) return;

    if (liked == null) {
      final error =
          ref.read(postInteractionProvider).errorMessage ??
          'Unable to update like';
      showErrorMessage(context, error);
    }
    // Socket will automatically update the like state via PostDetailsController
    // No need to call REST API refresh()

    setState(() => _isLiking = false);
  }

  Future<void> _handleFollowTap(int userId, int postId) async {
    final interactionState = ref.read(postInteractionProvider);
    if (interactionState.isProcessing) {
      return; // Prevent multiple simultaneous requests
    }

    final success = await ref
        .read(postInteractionProvider.notifier)
        .followUser(userId: userId, postId: postId);

    if (!mounted) return;

    if (!success) {
      final error =
          ref.read(postInteractionProvider).errorMessage ??
          'Failed to follow user';
      showErrorMessage(context, error);
    } else {
      // Socket will automatically update the isFollowing status when it receives the new_post event
      // The post details will be refreshed via socket updates
    }
  }

  Future<void> _handleAddComment(String comment) async {
    if (comment.trim().isEmpty || _postId == 0) return;

    final userAsync = ref.read(localUserProvider);
    final user = userAsync.hasValue ? userAsync.value : null;
    if (user == null) {
      showErrorMessage(context, 'User not available');
      return;
    }

    final args = PostDetailsArgs(
      postId: _postId,
      userId: user.id,
      initialPayload: _hasInitialPayload ? widget.post : null,
    );

    // Save reply parameters before clearing (needed for API call)
    final savedParentId = _replyParentId;
    final savedTaggedUserId = _replyTaggedUserId;
    final savedTaggedUsername = _replyUsername;
    final savedTaggedAvatarUrl = _replyTaggedAvatarUrl;

    // Add optimistic comment immediately for instant UI feedback
    // This provides smooth transition and immediate visual feedback
    ref
        .read(postDetailsProvider(args).notifier)
        .addOptimisticComment(
          comment: comment.trim(),
          userId: user.id,
          username: user.name ?? user.username ?? 'You',
          avatarUrl: user.avatarUrl ?? '',
          parentId: savedParentId,
          taggedUserId: savedTaggedUserId,
          taggedUsername: savedTaggedUsername,
          taggedAvatarUrl: savedTaggedAvatarUrl,
        );

    // Clear input immediately for better UX
    _searchCon.clear();
    _clearReplyTarget();

    // Scroll to bottom immediately to show the optimistic comment
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await _scrollToBottomReliable();

    // Make API call in background using saved values
    final success = await ref
        .read(postInteractionProvider.notifier)
        .addComment(
          postId: _postId,
          comment: comment,
          parentId: savedParentId,
          taggedUserId: savedTaggedUserId,
        );

    if (!mounted) return;

    if (!success) {
      // Remove optimistic comment on error
      ref.read(postDetailsProvider(args).notifier).removeOptimisticComment();

      final error =
          ref.read(postInteractionProvider).errorMessage ??
          'Failed to add comment';
      showErrorMessage(context, error);
    }
    // If success: socket will replace optimistic comment with real one
    // No need to wait or refresh - socket handles it automatically
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: AppBarBackButton(
        btnColor: AppColor.white,
        btnBgColor: Colors.white.withValues(alpha: 0.15),
      ),
      title: AppText(
        'Moment',
        style: TextStyles.heading2(context).copyWith(color: Colors.white),
      ),
    );
  }

  Widget _buildStatusScaffold(BuildContext context, Widget child) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: _buildAppBar(context),
      body: AppImageBackground(
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: EdgeInsets.only(
                top: kToolbarHeight + 24,
                left: 24,
                right: 24,
                bottom: 24,
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }

  bool _payloadHasContent(Map<String, dynamic> payload) {
    if (payload.isEmpty) return false;
    if (payload.length == 1 && payload.containsKey('postId')) return false;

    return payload.entries.any(
      (entry) => entry.key != 'postId' && entry.value != null,
    );
  }

  int? _extractId(dynamic raw) {
    if (raw is int) return raw;
    if (raw is String) return int.tryParse(raw);
    return null;
  }

  void _startReply({
    required int parentId,
    required String username,
    int? taggedUserId,
    String? taggedAvatarUrl,
  }) {
    setState(() {
      _replyParentId = parentId;
      _replyTaggedUserId = taggedUserId;
      _replyUsername = username;
      _replyTaggedAvatarUrl = taggedAvatarUrl;
    });
    FocusScope.of(context).requestFocus(_commentFocusNode);
  }

  void _clearReplyTarget() {
    if (_replyParentId == null &&
        _replyTaggedUserId == null &&
        _replyUsername == null &&
        _replyTaggedAvatarUrl == null) {
      return;
    }
    setState(() {
      _replyParentId = null;
      _replyTaggedUserId = null;
      _replyUsername = null;
      _replyTaggedAvatarUrl = null;
    });
  }

  /// Reliably scrolls to the bottom of the comments section
  Future<void> _scrollToBottomReliable() async {
    if (!mounted) return;
    if (!_scrollController.hasClients) return;

    // Wait for the next frame to ensure UI has updated
    await Future<void>.delayed(const Duration(milliseconds: 100));

    if (!mounted || !_scrollController.hasClients) return;

    try {
      final maxExtent = _scrollController.position.maxScrollExtent;

      // Add extra padding to ensure we scroll past the bottom
      final targetOffset = maxExtent + 100;

      await _scrollController.animateTo(
        targetOffset,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
      );
    } catch (e) {
      // Silently handle scroll errors (e.g., if controller is disposed)
    }
  }
}

class _DetailVoiceList extends ConsumerWidget {
  const _DetailVoiceList({required this.audioUrls});

  final List<String> audioUrls;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final label = TranslationKeys.socialVoiceAttachmentTitle.tr(ref);
    return Column(
      children: audioUrls
          .map((url) => _NetworkAudioTile(url: url, label: label))
          .toList(),
    );
  }
}

class _NetworkAudioTile extends StatefulWidget {
  const _NetworkAudioTile({required this.url, required this.label});

  final String url;
  final String label;

  @override
  State<_NetworkAudioTile> createState() => _NetworkAudioTileState();
}

class _NetworkAudioTileState extends State<_NetworkAudioTile> {
  late final AudioPlayer _player;
  bool _isPlaying = false;
  StreamSubscription<PlayerState>? _stateSubscription;
  final AudioPlaybackCoordinator _playbackCoordinator =
      AudioPlaybackCoordinator.instance;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _stateSubscription = _player.playerStateStream.listen((playerState) {
      if (!mounted) return;
      setState(() => _isPlaying = playerState.playing);
    });
    _player.setUrl(widget.url);
  }

  Future<void> _toggle() async {
    if (_player.playerState.playing) {
      await _player.pause();
      _playbackCoordinator.release(_player);
    } else {
      await _playbackCoordinator.activate(_player);
      await _player.seek(Duration.zero);
      await _player.play();
    }
  }

  @override
  void dispose() {
    _stateSubscription?.cancel();
    _playbackCoordinator.release(_player);
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: AppSpacing.sm),
      padding: EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .05),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: _toggle,
            icon: Icon(
              _isPlaying ? Icons.pause_circle : Icons.play_circle_fill,
              color: AppColor.primary,
            ),
          ),
          Expanded(
            child: AppText(
              widget.label,
              style: TextStyles.body(context).copyWith(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

typedef CommentReplyCallback =
    void Function({
      required int parentId,
      required String username,
      int? taggedUserId,
      String? taggedAvatarUrl,
    });

class _CommentsSection extends StatelessWidget {
  const _CommentsSection({required this.comments, required this.onReply});

  final List<PostThreadComment> comments;
  final CommentReplyCallback onReply;

  @override
  Widget build(BuildContext context) {
    if (comments.isEmpty) {
      return AppText(
        'No comments yet',
        style: TextStyles.body(
          context,
        ).copyWith(color: AppColor.white.withValues(alpha: .6)),
      );
    }

    return ListView.separated(
      itemCount: comments.length,
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      separatorBuilder: (_, __) =>
          Divider(color: Colors.white.withValues(alpha: .1)),
      itemBuilder: (context, index) {
        final comment = comments[index];
        return _CommentTile(comment: comment, onReply: onReply);
      },
    );
  }
}

class _CommentTile extends StatefulWidget {
  const _CommentTile({required this.comment, required this.onReply});

  final PostThreadComment comment;
  final CommentReplyCallback onReply;

  @override
  State<_CommentTile> createState() => _CommentTileState();
}

class _CommentTileState extends State<_CommentTile> {
  bool _showReplies = false;

  @override
  Widget build(BuildContext context) {
    final comment = widget.comment;
    final onReply = widget.onReply;
    final hasReplies = comment.subComments.isNotEmpty;
    final replyCount = comment.subComments.length;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CachedCircleAvatar(
          imageUrl: _ensureHttps(comment.avatarUrl),
          radius: AspectSize.scale(context, 16),
        ),
        SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppSpacing.sizedBoxSm,
              Row(
                // crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  GestureDetector(
                    onTap: () {
                      if (comment.userId > 0) {
                        context.push(
                          RoutePath.userProfileVisit,
                          extra: {'userId': comment.userId},
                        );
                      }
                    },
                    child: AppText(
                      comment.username,
                      style: TextStyles.body1(context).copyWith(
                        color: AppColor.white,
                        height: 0,
                        fontSize: AspectSize.scale(context, 12),
                        // decoration: TextDecoration.underline,
                        // decorationColor: AppColor.white.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                  if (comment.createdAt != null) ...[
                    AppSpacing.sizedBoxXs,
                    AppText(
                      '(${_formatTimestamp(comment.createdAt)})',
                      style: TextStyles.caption(context).copyWith(
                        color: Colors.white.withValues(alpha: .8),
                        height: 0,
                      ),
                    ),
                  ],
                ],
              ),
              AppSpacing.sizedBoxSm,
              AppText(
                comment.comment,
                style: TextStyles.body1(
                  context,
                ).copyWith(color: AppColor.white, height: 1.3),
              ),
              if (hasReplies) ...[
                AppSpacing.sizedBoxXs,
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _showReplies = !_showReplies;
                    });
                  },
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 1.5,
                          height: 1.5,
                          margin: EdgeInsets.only(right: AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .4),
                            shape: BoxShape.circle,
                          ),
                        ),
                        AppText(
                          _showReplies
                              ? 'Hide $replyCount ${replyCount == 1 ? 'reply' : 'replies'}'
                              : 'View $replyCount ${replyCount == 1 ? 'reply' : 'replies'}',
                          style: TextStyles.caption(context).copyWith(
                            color: Colors.white.withValues(alpha: .8),
                            fontWeight: FontWeight.w600,
                            fontSize: AspectSize.scale(context, 11),
                          ),
                        ),
                        SizedBox(width: AppSpacing.xs),
                        Icon(
                          _showReplies
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                          size: 14,
                          color: Colors.white.withValues(alpha: .8),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_showReplies) ...[
                  AppSpacing.sizedBoxXs,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: comment.subComments.map((sub) {
                      final subAuthor = sub.replyUser?.username ?? 'User';
                      final subReply = sub.replyUser;
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: AppSpacing.xs,
                          top: AppSpacing.sm,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GestureDetector(
                              onTap: () {
                                final userId = sub.replyUser?.id ?? sub.userId;
                                if (userId > 0) {
                                  context.push(
                                    RoutePath.userProfileVisit,
                                    extra: {'userId': userId},
                                  );
                                }
                              },
                              child: CachedCircleAvatar(
                                imageUrl: _ensureHttps(subReply!.avatarUrl),
                                radius: AspectSize.scale(context, 12),
                              ),
                            ),
                            AppSpacing.sizedBoxSm,
                            Expanded(
                              flex: 2,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      GestureDetector(
                                        onTap: () {
                                          final userId =
                                              sub.replyUser?.id ?? sub.userId;
                                          if (userId > 0) {
                                            context.push(
                                              RoutePath.userProfileVisit,
                                              extra: {'userId': userId},
                                            );
                                          }
                                        },
                                        child: AppText(
                                          subAuthor,
                                          style: TextStyles.body(context)
                                              .copyWith(
                                                fontSize: AspectSize.scale(
                                                  context,
                                                  12,
                                                ),
                                                color: AppColor.white,
                                                // decoration:
                                                //     TextDecoration.underline,
                                                // decorationColor: AppColor
                                                //     .white
                                                //     .withValues(alpha: 0.5),
                                              ),
                                        ),
                                      ),
                                      // if (subReply. != null) ...[
                                      //   AppSpacing.sizedBoxXs,
                                      //   AppText(
                                      //     '(${_formatTimestamp(comment.createdAt)})',
                                      //     style: TextStyles.caption(
                                      //       context,
                                      //     ).copyWith(color: Colors.white.withValues(alpha: .8), height: 0),
                                      //   ),
                                      // ],
                                    ],
                                  ),
                                  // Row(
                                  //   children: [
                                  //     AppText(
                                  //       '@${sub.tagUser!.username}  ',
                                  //       style: TextStyles.body(
                                  //         context,
                                  //       ).copyWith(color: AppColor.activeBlue,fontSize: AppFontSize.scale(context, 11)),
                                  //     ),
                                  //     AppText(
                                  //        sub.comment,
                                  //       maxLines: 10,
                                  //       overflow: TextOverflow.ellipsis,
                                  //       style: TextStyles.body(
                                  //         context,
                                  //       ).copyWith(color: AppColor.white, fontSize: AppFontSize.scale(context, 11)),
                                  //     ),
                                  //   ],
                                  // ),
                                  RichText(
                                    softWrap: true,
                                    text: TextSpan(
                                      style: TextStyles.body1(
                                        context,
                                      ).copyWith(color: Colors.white70),
                                      children: [
                                        TextSpan(
                                          text: '@${sub.tagUser!.username}  ',
                                          style: TextStyles.caption(context)
                                              .copyWith(
                                                color: AppColor.activeBlue,
                                                // decoration:
                                                //     TextDecoration.underline,
                                                // decorationColor: AppColor
                                                //     .activeBlue
                                                //     .withValues(alpha: 0.7),
                                              ),
                                          recognizer: TapGestureRecognizer()
                                            ..onTap = () {
                                              if (sub.tagUser != null &&
                                                  sub.tagUser!.id > 0) {
                                                context.push(
                                                  RoutePath.userProfileVisit,
                                                  extra: {
                                                    'userId': sub.tagUser!.id,
                                                  },
                                                );
                                              }
                                            },
                                        ),
                                        TextSpan(
                                          text: sub.comment,
                                          style: TextStyles.body(context)
                                              .copyWith(
                                                color: AppColor.white,
                                                fontSize: AspectSize.scale(
                                                  context,
                                                  11,
                                                ),
                                                height: 1.4,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            AppSpacing.sizedBoxMd,
                            // Spacer(),
                            GestureDetector(
                              onTap: () => onReply(
                                parentId: comment.id,
                                username: subAuthor,
                                taggedUserId: sub.replyUser?.id ?? sub.userId,
                                taggedAvatarUrl: sub.replyUser?.avatarUrl,
                              ),
                              child: AppText(
                                'Reply',
                                style: TextStyles.caption(context).copyWith(
                                  color: CupertinoColors.systemBlue,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ],
          ),
        ),
        GestureDetector(
          onTap: () => onReply(
            parentId: comment.id,
            username: comment.username,
            taggedUserId: comment.userId,
            taggedAvatarUrl: comment.avatarUrl,
          ),
          child: AppText(
            'Reply',
            style: TextStyles.viewAllBtn(
              context,
            ).copyWith(color: CupertinoColors.systemBlue),
          ),
        ),
      ],
    );
  }
}

String _ensureHttps(String url) {
  if (url.isEmpty) return url;
  if (url.startsWith('https://')) return url;
  if (url.startsWith('http://')) {
    return url.replaceFirst('http://', 'https://');
  }
  return 'https://$url';
}

String _formatTimestamp(DateTime? timestamp) {
  if (timestamp == null) return '';
  final now = DateTime.now();
  final diff = now.difference(timestamp);
  if (diff.inSeconds < 60) return '${diff.inSeconds}s ago';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
}

class _CommentInputField extends StatelessWidget {
  const _CommentInputField({
    required this.controller,
    required this.focusNode,
    required this.onSubmitted,
    this.isSubmitting = false,
    this.replyingTo,
    this.onCancelReply,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final void Function(String) onSubmitted;
  final bool isSubmitting;
  final String? replyingTo;
  final VoidCallback? onCancelReply;

  @override
  Widget build(BuildContext context) {
    final borderStyle = OutlineInputBorder(
      borderRadius: BorderRadius.circular(50),
      borderSide: BorderSide.none,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (replyingTo != null)
          Container(
            width: double.infinity,
            margin: EdgeInsets.only(
              bottom: AppSpacing.sm,
              left: AppSpacing.sm,
              right: AppSpacing.sm,
            ),
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: AppColor.white.withValues(alpha: .08),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: TextStyles.body1(
                        context,
                      ).copyWith(color: Colors.white70),
                      children: [
                        TextSpan(
                          text: 'Replying to: ',
                          style: TextStyles.caption(context),
                        ),
                        TextSpan(
                          text: '@$replyingTo ',
                          style: TextStyles.caption(
                            context,
                          ).copyWith(color: AppColor.activeBlue),
                        ),
                      ],
                    ),
                  ),
                ),
                if (onCancelReply != null)
                  GestureDetector(
                    onTap: onCancelReply,
                    child: const Icon(
                      Icons.close,
                      size: 16,
                      color: Colors.white70,
                    ),
                  ),
              ],
            ),
          ),
        TextField(
          controller: controller,
          focusNode: focusNode,
          maxLength: 500,
          enabled: !isSubmitting,
          onSubmitted: onSubmitted,
          textInputAction: TextInputAction.send,
          style: TextStyles.body(
            context,
          ).copyWith(color: AppColor.white, fontWeight: FontWeight.w500),
          decoration: InputDecoration(
            counterText: '',
            fillColor: Colors.grey.withValues(alpha: .2),
            suffixIcon: Icon(
              Icons.emoji_emotions_outlined,
              color: AppColor.white,
            ),
            hintText: replyingTo != null
                ? 'Replying to $replyingTo'
                : 'Say something',
            border: borderStyle,
            enabledBorder: borderStyle,
            focusedBorder: borderStyle,
            disabledBorder: borderStyle,
            contentPadding: EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            hintStyle: TextStyles.body(context).copyWith(
              color: AppColor.white.withValues(alpha: .6),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

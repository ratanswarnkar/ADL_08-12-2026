import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/features/home/models/home_feed_models.dart';
import 'package:grandMastii/features/home/providers/home_posts_provider.dart';
import 'package:grandMastii/features/home/providers/home_socket_provider.dart';
import 'package:grandMastii/features/home/providers/home_socket_state.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/social_media/providers/post_interaction_provider.dart';
import 'package:grandMastii/features/social_media/widgets/online_post_tile.dart';
import 'package:grandMastii/features/chat/utils/conversation_utils.dart';
import 'package:grandMastii/shared/widgets/app_app_bar.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class OnlineUsersScreen extends ConsumerStatefulWidget {
  const OnlineUsersScreen({super.key});

  @override
  ConsumerState<OnlineUsersScreen> createState() => _OnlineUsersScreenState();
}

class _OnlineUsersScreenState extends ConsumerState<OnlineUsersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(homeSocketControllerProvider.notifier)
          .initialize(tab: HomeSocketState.defaultTab);

      // Also load initial posts for the default tab
      ref
          .read(homeTabPostsProvider(HomeSocketState.defaultTab).notifier)
          .loadInitialBatch();
    });
  }

  @override
  Widget build(BuildContext context) {
    final socketState = ref.watch(homeSocketControllerProvider);
    final localUser = ref.watch(localUserProvider).value;
    final activeTab = socketState.activeTab ?? HomeSocketState.defaultTab;
    final postsState = ref.watch(homeTabPostsProvider(activeTab));

    final activeUsers = socketState.activeUsers;
    final activeUserIds = activeUsers.map((user) => user.id).toSet();
    final posts = postsState.posts;
    final onlinePosts = posts
        .where((post) => activeUserIds.contains(post.userId))
        .toList(growable: false);
    final isLoadingPosts = postsState.isLoading && onlinePosts.isEmpty;
    final isLoadingActiveUsers =
        socketState.isFetchingActiveUsers && activeUsers.isEmpty;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppAppBar(
        title: 'Online Users',
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
      ),
      body: RefreshIndicator(
        onRefresh: _handleRefresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ActiveUsersStrip(
                      users: activeUsers,
                      isLoading: isLoadingActiveUsers,
                    ),
                    SizedBox(height: AppSpacing.lg),
                    AppText(
                      'Recent posts from online friends',
                      style: TextStyles.heading4(
                        context,
                      ).copyWith(color: Colors.black),
                    ),
                  ],
                ),
              ),
            ),
            if (isLoadingPosts)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator.adaptive()),
              )
            else if (onlinePosts.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                    child: AppText(
                      'No recent activity from online users. Pull to refresh or invite friends to share updates.',
                      textAlign: TextAlign.center,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: Colors.black54),
                    ),
                  ),
                ),
              )
            else
              SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final post = onlinePosts[index];
                  final username = post.user?.name ?? 'User';
                  final profilePic =
                      post.user?.avatarUrl ?? _initialsAvatar(username);
                  final isCurrentUserPost =
                      localUser != null && localUser.id == post.userId;
                  final mediaUrls = post.images
                      .map((media) => media.mediaUrl)
                      .where((url) => url.isNotEmpty)
                      .toList();

                  return Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    child: OnlinePostTile(
                      username: username,
                      profilePic: profilePic,
                      isFollowed: post.isFollowing,
                      postTime: _formatPostTime(post.createdAt),
                      text: post.description ?? '',
                      images: mediaUrls,
                      tags: post.tags,
                      location: post.location,
                      visibility: isCurrentUserPost ? post.visibility : null,
                      likes: post.likeCount,
                      comments: post.commentCount,
                      hasLiked: post.isLiked,
                      isCurrentUserPost: isCurrentUserPost,
                      isUserActive: true,
                      useLightTheme: true,
                      userId: post.userId,
                      postId: post.id,
                      onTap: () => _openPost(context, post.id),
                      onDoubleTap: () => _handleLike(post.id),
                      onImageTap: (imageIndex) =>
                          _openPost(context, post.id, imageIndex),
                      onLikeTap: () => _handleLike(post.id),
                      onFollowTap: isCurrentUserPost
                          ? null
                          : () => _handleFollow(post.userId, post.id),
                      onChatTap: isCurrentUserPost
                          ? null
                          : () => _handleChat(
                              context,
                              post.userId,
                              username,
                              profilePic,
                            ),
                    ),
                  );
                }, childCount: onlinePosts.length),
              ),
            SliverToBoxAdapter(
              child: SizedBox(height: AppSpacing.bottomPad(context)),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleRefresh() async {
    final controller = ref.read(homeSocketControllerProvider.notifier);
    final state = ref.read(homeSocketControllerProvider);
    final activeTab = state.activeTab ?? HomeSocketState.defaultTab;
    await Future.wait([
      controller.refreshActiveUsers(),
      controller.fetchTab(tab: activeTab, page: 1),
    ]);
  }

  void _handleLike(int postId) {
    ref.read(postInteractionProvider.notifier).toggleLike(postId);
  }

  void _handleFollow(int userId, int postId) {
    ref
        .read(postInteractionProvider.notifier)
        .followUser(userId: userId, postId: postId);
  }

  void _openPost(BuildContext context, int postId, [int? imageIndex]) {
    final extra = {'postId': postId};
    if (imageIndex != null) {
      extra['image_index'] = imageIndex;
    }
    context.push(RoutePath.postDetails, extra: extra);
  }

  void _handleChat(
    BuildContext context,
    int userId,
    String username,
    String avatarUrl,
  ) {
    final currentUser = ref.read(localUserProvider).value;
    if (currentUser == null) return;

    // Generate conversation ID using utility function
    final conversationId = ConversationUtils.generateConversationId(
      currentUser.id,
      userId,
    );

    // Navigate to enhanced chat screen
    context.push(
      RoutePath.chatDetail,
      extra: {
        'conversationId': conversationId,
        'otherUserId': userId,
        'contactName': username,
        'contactAvatarUrl': avatarUrl,
      },
    );
  }
}

class _ActiveUsersStrip extends StatelessWidget {
  const _ActiveUsersStrip({required this.users, required this.isLoading});

  final List<HomeActiveUser> users;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    if (isLoading && users.isEmpty) {
      return SizedBox(
        height: 90,
        child: Row(
          children: List.generate(
            4,
            (index) => Expanded(
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.white12,
                  ),
                  SizedBox(height: AppSpacing.xs),
                  Container(
                    height: 10,
                    width: 40,
                    decoration: BoxDecoration(
                      color: Colors.white12,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    if (users.isEmpty) {
      return AppText(
        'No friends online right now.',
        style: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(color: Colors.black54),
      );
    }
    final avtarSize = ScreenSize.width/12;
    return SizedBox(
      height: ScreenSize.height/8,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: users.length,
        padding: EdgeInsets.only(right: AppSpacing.md),
        separatorBuilder: (_, __) => SizedBox(width: AppSpacing.md),
        itemBuilder: (context, index) {
          final user = users[index];
          final avatar = user.avatarUrl?.isNotEmpty == true
              ? user.avatarUrl!
              : _initialsAvatar(user.name);
          return Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md),
            child: Column(
              children: [
                CachedCircleAvatar(imageUrl: avatar, radius: avtarSize),
                SizedBox(height: AppSpacing.xs),
                AppText(
                  user.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.caption(context).copyWith(color: Colors.black),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

String _formatPostTime(DateTime? date) {
  if (date == null) return 'Just now';
  final now = DateTime.now();
  final diff = now.difference(date);
  if (diff.inSeconds < 60) return 'Just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  return '${date.day}/${date.month}/${date.year}';
}

String _initialsAvatar(String name) {
  final encoded = Uri.encodeComponent(name.isNotEmpty ? name : 'User');
  return 'https://ui-avatars.com/api/?name=$encoded&background=3F51B5&color=fff';
}

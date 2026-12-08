import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../chat/providers/conversations_provider.dart';
import '../../home/providers/home_posts_provider.dart';
import '../../home/providers/home_socket_provider.dart';
import '../../party/providers/live_room_provider.dart';
import '../../profile/providers/followers_following_provider.dart';
import '../../profile/providers/local_user_provider.dart';
import '../../profile/repository/profile_repository.dart';
import '../../settings/providers/wallet_provider.dart';
import '../../user_level/providers/user_list_provider.dart';
import '../../user_level/repository/user_level_repository.dart';

/// Clears in-memory user/session providers so a new login does not show the
/// previous account until app restart.
void invalidateUserSessionCaches(WidgetRef ref) {
  UserLevelRepository.clearCache();
  ProfileRepository.clearSessionCaches();
  ref.invalidate(localUserProvider);
  ref.invalidate(userLevelProvider);
  ref.invalidate(followersFollowingProvider);
  ref.invalidate(conversationsProvider);
  ref.invalidate(walletControllerProvider);
  ref.invalidate(homeSocketControllerProvider);
  ref.invalidate(homePostRepositoryProvider);
  ref.invalidate(liveRoomsProvider);
}

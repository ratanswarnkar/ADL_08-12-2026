// core/api/api_config.dart
import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:grandMastii/core/utils/app_labels.dart';

class ApiConfig {
  static const String connectionTimeout =
      'Slow connection detected. Please try again.';
  static const String requestTimeout =
      'Request took too long. Please try again.';
  static const String networkError =
      'Network issue detected. Please check your connection.';
  static const String serverError =
      'Server is busy right now. Please try again in a moment.';
  static const String offline =
      'You\'re offline. Please check your internet connection.';
  static const String serverNotRespond =
      'Connection timeout.\nThe server is taking too long to respond, please try again.';

  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 10);
  static const Duration sendTimeout = Duration(seconds: 10);
  static const Duration socketConnectTimeout = Duration(seconds: 20);
  static const Duration socketAckTimeout = Duration(seconds: 10);

  // Retry Configuration
  static const int maxRetries = 3;
  static const Duration retryDelay = Duration(seconds: 2);

  static const Map<String, String> defaultHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    'User-Agent': '${Label.appName}/1.0.0',
  };

  // Feature flags
  static const bool enableCaching = true;
  static const bool enableRetry = true;
  static const bool enableLogging = true;
  static const bool enableMetrics = true;

  // Base URLs
  static const String prodBaseUrl = '$_prodDomain/api/';
  static const String devBaseUrl = '$_stagingDomain/api/';
  // Local laptop backend on the Wi-Fi LAN (override with
  // --dart-define=LOCAL_API_HOST=http://<ip>:6656 if the IP changes).
  static const String _localHost = String.fromEnvironment(
    'LOCAL_API_HOST',
    defaultValue: 'http://192.0.2.10:6656',
  );
  static const String localBaseUrl = '$_localHost/api/';
  static const String prodSocketUrl = _prodDomain;
  static const String devSocketUrl = _stagingDomain;
  static const String localSocketUrl = _localHost;

  // Explicit --dart-define=ENVIRONMENT=... wins. Otherwise release builds use
  // 'prod' and debug/profile builds use 'local' so test APKs never hit production.
  static const String _environmentOverride = String.fromEnvironment(
    'ENVIRONMENT',
  );
  static String get environment => _environmentOverride.isNotEmpty
      ? _environmentOverride
      : (kReleaseMode ? 'prod' : 'local');

  static String get baseUrlByEnvironment {
    switch (environment) {
      case 'local':
        return localBaseUrl;
      case 'prod':
        return prodBaseUrl;
      case 'dev':
      default:
        return devBaseUrl;
    }
  }

  static String get socketUrlByEnvironment {
    switch (environment) {
      case 'local':
        return localSocketUrl;
      case 'prod':
        return prodSocketUrl;
      case 'dev':
      default:
        return devSocketUrl;
    }
  }

  static const String _prodDomain =
      'https://api.example.com';
  // static const String _prodDomain = 'https://api.example.com';
  static const String _stagingDomain =
      "https://staging-api.example.com";

  /// Base URL for profile background images (when image is filename like "bg1.png")
  static String get profileBackgroundStorageUrl =>
      '$_prodDomain/storage/profile_backgrounds/';
  // Socket configuration
  static const String homeSubscribeEvent = 'home:subscribe';
  static const String homeFetchTabEvent = 'home:fetch_tab';
  static const String homeTabDataEvent = 'home:tab_data';
  static const String homeGetActiveUsersEvent = 'home:get_active_users';
  static const String homeActiveUsersEvent = 'home:active_users';
  static const String homeNewPostEvent = 'home:new_post';
  static const String homePostDeletedEvent = 'home:post_deleted';
  static const String postDetailsSubscribeEvent = 'home:postIdwise';
  static const String postDetailsDataEvent = 'home:postIdwise';

  // Room socket events
  static const String roomJoinEvent = 'room:join';
  static const String roomMicEvent = 'room:mic';
  static const String roomKickEvent = 'room:kick';
  static const String roomLeaveEvent = 'room:leave';
  static const String roomRejoinEvent = 'room:rejoin';
  static const String roomMemberConnectionEvent = 'room:member_connection';
  static const String roomUpdateEvent = 'room:update';
  static const String roomLockPositionEvent = 'room:lock_position';
  static const String roomLockUpdateEvent = 'room:lock_update';
  static const String roomLockUnlockEvent = 'room:lock_unlock';
  static const String roomMicRequestEvent = 'roommic:request';
  static const String roomMicRequestReceivedEvent = 'mic:request';
  static const String roomNewUserJoinEvent = 'roomnewuser:join';
  static const String roomUpdateMaxUsersEvent = 'room:update_max_users';
  static const String roomMaxUsersUpdatedEvent = 'room:max_users_updated';
  static const String roomUpdateThemeEvent = 'room:update_theme';
  static const String roomThemeUpdatedEvent = 'room:theme_updated';
  static const String roomEmojiReactionEvent = 'room:emoji_reaction';
  static const String roomEmojiReactionReceivedEvent =
      'room:emoji_reaction_received';
  static const String roomToggleChatStatusEvent = 'room:toggle_chat_status';
  static const String roomChatStatusUpdateEvent = 'room:chat_status_update';
  static const String roomToggleQueueModeEvent = 'room:toggle_queue_mode';
  static const String roomQueueModeUpdateEvent = 'room:queue_mode_update';
  static const String roomQueueEvent = 'room:queu';
  static const String roomBlockUnblockUserEvent = 'room:block_unblock_user';
  static const String roomUpdateRoleEvent = 'room:update_role';
  static const String roomUpdateGameStatusEvent = 'room:update_game_staus';
  static const String roomRoleUpdatedEvent = 'room:role_updated';
  static const String roomToggleChrismaModeEvent = 'room:toggle_chrisma_mode';
  static const String roomChrismaModeUpdateEvent = 'room:chrisma_mode_update';

  // Gift events
  static const String giftSendEvent = 'gift:send';
  static const String giftReceivedEvent = 'gift:received';
  static const String giftErrorEvent = 'gift:error';
  static const String roomGiftUpdateEvent = 'room-gift-update';
  static const String pkInviteEvent = 'pk:invite';
  static const String pkStartEvent = 'pk:start';
  static const String pkScoreUpdateEvent = 'pk:score_update';

  /// Some builds also broadcast `pk:score` with { red, blue }
  static const String pkScoreEvent = 'pk:score';
  static const String pkEndEvent = 'pk:end';
  static const String pkForceStoppedEvent = 'pk:force_stopped';
  static const String pkWaitTickEvent = 'pk:wait_tick';
  static const String pkRunningTickEvent = 'pk:running_tick';
  static const String pkTimeoutEvent = 'pk:timeout';
  static const String pkRejectEvent = 'pk:reject';
  static const String pkRejectedEvent = 'pk:rejected';
  static const String pkRequest1v1Event = 'pk:request_1v1';
  static const String pkRequestLiveEvent = 'pk:request_live';
  static const String pkAcceptEvent = 'pk:accept';
  static const String pkAcceptLiveEvent = 'pk:accept_live';
  static const String pkRejectLiveEvent = 'pk:reject_live';
  static const String pkGiftLiveEvent = 'pk:gift_live';
  static const String pkGiftHistoryEvent = 'pk:gift_history';
  static const String pkStart4v4Event = 'pk:start_4v4';
  static const String pkCancelEvent = 'pk:cancel';
  static const String pkCancelledEvent = 'pk:cancelled';

  // Room music events
  static const String roomFetchMusicEvent = 'room:fetch_tab';
  static const String roomGetMusicEvent = 'room:get-music';
  static const String roomNewMusicEvent = 'room:new-music';
  static const String roomDeleteMusicEvent = 'room:delete-music';

  // Media events (for synchronized playback)
  static const String mediaSyncEvent = 'media:sync';
  static const String mediaPlayEvent = 'media:play';
  static const String mediaPauseEvent = 'media:pause';
  static const String mediaSeekEvent = 'media:seek';
  static const String mediaStopEvent = 'media:stop';

  // Live rooms socket events
  static const String roomGetActiveRoomsEvent = 'room:getActiveRooms';
  static const String roomActiveRoomsEvent = 'room:activeRooms';
  static const String roomNewRoomEvent = 'room:new_room';
  static const String roomUpdateNewRoomEvent = 'room:update_new_room';

  // Room chat events
  static const String groupChatSendEvent = 'groupchat:send';
  // Backend emits received messages on the same event name 'groupchat:send'
  static const String groupChatReceiveEvent = 'groupchat:send';

  static const String groupChatClearEvent = 'groupchat:clear';
  static const String groupChatClearedEvent = 'groupchat:cleared';

  // Private Chat Socket Events
  static const String chatJoinConversationEvent = 'join_conversation';
  static const String chatLeaveConversationEvent = 'leave_conversation';
  static const String chatSendMessageEvent = 'send_message';
  static const String chatReceiveMessagePrefix =
      'receive_message_'; // append conversationId
  static const String chatPreviousMessagesPrefix =
      'previous_messages_'; // append conversationId
  static const String chatMessageDeliveredPrefix =
      'message_delivered_'; // append conversationId
  static const String chatMessagesReadPrefix =
      'messages_read_'; // append conversationId
  static const String chatTypingEvent = 'typing';
  static const String chatStopTypingEvent = 'stop_typing';
  static const String chatTypingIndicatorPrefix =
      'typing_'; // append conversationId
  static const String chatStopTypingIndicatorPrefix =
      'stop_typing_'; // append conversationId
  static const String chatUpdatePresenceEvent = 'update_presence';
  static const String chatPresenceUpdatePrefix =
      'presence_update_'; // append conversationId
  static const String chatConversationMetadataPrefix =
      'conversation_metadata_'; // append conversationId
  static const String chatConversationDeletedEvent = 'conversation_deleted';
  static const String chatConversationUpdatedEvent =
      'conversation_updated'; //conversation_updated

  // Voice call socket events
  static const String voiceMatchRequestEvent = 'voice_match:request';
  static const String voiceMatchFoundEvent = 'voice_match:found';
  static const String voiceMatchConnectedEvent = 'voice_match:connected';
  static const String voiceMatchEndedEvent = 'voice_match:ended';
  static const String voiceMatchCancelEvent = 'voice_match:cancel';
  static const String voiceMatchTimeoutEvent = 'voice_match:timeout';
  static const String onTimerStartEvent = 'voice_match:timer';

  //live stream
  static const String getLiveStreams = 'get_all_lives';
  static const String liveStreamList = 'live_streame_list';

  static const String joinLive = 'join_live';
  static const String liveUsers = 'live_users';
  static const String getLiveUsers = 'get_live_users';
  static const String requestLiveJoin = 'request_live_join';
  // live stream (Naye events)
  static const String liveGiftSentEvent = 'live_gift_sent'; // 🔥 Emit ke liye
  static const String liveGiftReceivedEvent =
      'live_gift_received'; // 🔥 Receive ke liye
  /// Live camera color filter sync (host/co-host → room). Server should broadcast.
  static const String liveVideoFilterEvent = 'live_video_filter';

  // Live Chat Events
  static const String liveChatSendEvent = 'livechat:send';
  static const String liveChatJoinEvent = 'livechat:join';
  static const String liveChatClearEvent = 'livechat:clear';

  // Live Join Request Events
  static const String liveJoinRequestEvent = 'live_join_request';
  static const String liveApproveRequestEvent = 'approve_live_request';
  static const String liveRejectRequestEvent = 'reject_request';
  static const String liveCancelRequestEvent = 'cancel_live_request';
  static const String inviteJoinPkEvent = 'invite_join_pk'; // 🔥 Emit ke liye
  static const String pkJoinInviteEvent = 'pk_join_invite'; // 🔥 Listen ke liye
  static const String pkAcceptedEvent = 'pk:accepted';

  // In-game emoji (Ludo / Chess only)
  static const String sendGameEmojiEvent = 'send_game_emoji';
  static const String receiveGameEmojiEvent = 'receive_game_emoji';

  /// Backend test page + production: `socket.emit("register_user", userId)` so `io.to(userId)` works.
  static const String registerUserEvent = 'register_user';

  /// Server-initiated logout: `{ status, logout, user_id, reason }`.
  static const String authForceLogoutEvent = 'auth:force_logout';

  // API Endpoints
  static const String refreshToken = 'auth/refresh-token';
  static const String googleSigning = 'google-signin';
  // Verified sign-in endpoints (identity checked server-side)
  static const String authProviders = 'auth/providers';
  static const String authGoogle = 'auth/google';
  static const String authFacebook = 'auth/facebook';
  static const String authWhatsappRequestOtp = 'auth/whatsapp/request-otp';
  static const String authWhatsappVerifyOtp = 'auth/whatsapp/verify-otp';
  static const String userRegister = 'user-register';
  static const String sendOTP = 'send-otp';
  static const String login = 'login';
  static const String roomMusicAdd = 'room-music-add';
  static String roomMusicDelete(int musicId) => 'room-music-delete/$musicId';
  static const String verifyOTP = 'verify-otp';
  static const String config = 'config';
  static String currentUserData(int id, int userId) =>
      'user-profile/$id/$userId';
  static String updateCurrentUserData(int id) => 'users-update/$id';
  static String getFollowersFollowing(int userId) =>
      'get-followers-following/$userId';
  static const String createPost = 'post/create';
  static const String deletePost = 'post/delete-post';
  static const String likePost = 'post-like';
  static const String addComment = 'comment-add';
  static const String followUser = 'follow-user';
  static const String createFollow = 'create-follow';
  static const String voiceQuestionCreate = 'voice-question-create';
  static String getUserQuestion(int userId) => 'get-user-question/$userId';
  static String getMatchProfile(int userId1, int userId2) =>
      'get-match-profile/$userId1/$userId2';
  static String updateUserSetting(int settingId) =>
      'update-user-setting/$settingId';
  static String postDetails(int postId, int userId) => 'posts/$postId/$userId';
  static const String createRoom = 'create-room';
  static const String getRandomRoom = 'get-random-room';
  static String getMatchList(int userId) => 'get-match-list/$userId';
  static const String voiceMatchStore = 'voice-match-store';
  static const String getTest = 'get-test';
  static const String testSubmit = 'test-submit';
  static String getTestResults(int userId) => 'result-with-test/$userId';
  static String getConversationUsersList(int userId) => 'conversations/$userId';
  static String getConversationMessages(String conversationId) =>
      'conversation-chat/$conversationId';
  static String getUserRooms(int userId) => 'user-rooms/$userId';
  static const String visitorAdd = 'visitor-add';
  static const String purchaseDiamond = 'diamond-package-purchase';
  static const String purchaseGold = 'gold-package-purchase';
  static const String exchangeDiamondToGold = 'convert-diamond-to-gold';
  static const String purchaseGift = 'gift-purchase';
  static const String applyEffect = 'effect-apply';
  static const String vipLevelPurchase = 'vip-level-purchase';
  static const String searchRoom = 'user/search';
  static const String registerAgency = 'register-agency';
  static const String fetchAllAgencies = 'agencies';
  static const String joinAgency = 'agency-join';
  static const String quitAgency = 'leave-agency';
  static const String agencyDashboard = 'agency-dashboard';
  static const String agencyLeaderboard = 'agency-leaderboard';
  static String agencyDetails(int agencyId) => 'agency/$agencyId';
  static String agencyLevel(int agencyId) => 'agency-level/$agencyId';
  static String agencyMembers(int agencyId) => 'agency-members/$agencyId';
  static const String agencyApproveJoin = 'agency/approve-join';
  static const String agencyRemoveMember = 'agency/remove-member';
  static const String sellerRequest = 'seller-request';
  static const String sellerTopup = 'seller-topup';
  static const String sellerTransfer = 'seller-transfer';
  static String sellerHistory(int sellerId) => 'seller-history/$sellerId';
  static String roomRewardHistory(int roomId) => 'room-reward-history/$roomId';
  static String getUserLevel(int userId) => 'user-level/$userId';
  static String getUserSuperBeans(int userId) => 'get-user-superbeans/$userId';
  static const String withdrawSuperBeans = 'withdraw-superbeans';
  static String superbeansHistory(int userId) => 'superbeans-history/$userId';
  static const String withdrawalRequest = 'withdrawal/request';
  static String withdrawalHistory(int userId) => 'withdrawal/history/$userId';
  static String bankAccounts(int userId) => 'bank-accounts/$userId';
  static const String addBankAccount = 'add-bank-account';
  static const String deleteBankAccount = 'delete-bank-account';
  static const String giftHistory = 'gift-history';
  static const String getAllUsers = 'get-all-user';
  static const String sellerList = 'seller-list';
  static const String createFamily = 'create-family';
  static String familyUpdate(int familyId) => 'family-update/$familyId';
  static const String familyList = 'family-list';
  static const String addFamilyMember = 'add-family-member';
  static const String quitFamily = 'family/quit';
  static String walletHistory(int userId) => 'wallet-history/$userId';
  static String familyPosts(int familyId) => 'family-posts/$familyId';
  static String familyMembers(int familyId) => 'family-members/$familyId';
  static const String familyChangeRole = 'family/change-role';
  static const String familyRemoveMember = 'family-remove-member';
  static String familyHistory(int familyId) => 'family-history/$familyId';
  static const String createFamilyPost = 'family/post';
  static const String familyPostLikeToggle = 'family/post/like-toggle';
  static String familyPostDetails(int postId) => 'family/post-details/$postId';
  static const String familyPostComment = 'family/post/comment';
  static const String userAddProfileBackgrounds =
      'user-add-profile-backgrounds';
  static const String submitReport = 'report/submit';
  static const String myReports = 'report/my';
  static const String gameLeaderboard = 'gameleaderboard';

  // E-Commerce
  static const String eComConfig = 'ecommerce/config';
  static const String eComProducts = 'ecommerce/products';
  static const String eComAddToCart = 'ecommerce/add-to-cart';
  static const String eComAddEditAddress = 'ecommerce/add-edit-address';
  static const String eComDeleteAddress = 'ecommerce/delete-address';
  static const String eComPlaceOrder = 'ecommerce/place-order';
  static String eComOrdersHistory(int userId) =>
      'ecommerce/orders-history/$userId';
  static String eComGetAllAddresses(int userId) =>
      'ecommerce/get-all-addresses/$userId';
  static String eComProductDetails(int id, {int? userId}) =>
      userId != null && userId > 0
      ? 'ecommerce/product-details/$id?userId=$userId'
      : 'ecommerce/product-details/$id';
  static String eComOrderDetails(int orderId, int userId) =>
      'ecommerce/order-details/$orderId?userId=$userId';
  static const String eComAddReview = 'ecommerce/add-review';
  static const String eComAddFavourite = 'ecommerce/add-favourite';
  static String eComGetFavourite(int userId) =>
      'ecommerce/get-favourite/$userId';
  static const String startLive = 'live/start-live';
  static const String endLive = 'live/end-live';

  // ===== CHESS ONLINE GAME SOCKET EVENTS =====
  // Emit
  static const String chessFindOrCreateGameEvent = 'findOrCreateGame';

  /// Join existing chess room by code (backend matches createGame / share flow).
  static const String chessJoinByRoomIdEvent = 'joinByRoomId';
  static const String chessMakeMoveEvent = 'makeMove';
  static const String chessResignEvent = 'resignGame';
  static const String chessLeaveRoomEvent = 'leaveChessRoom';
  // Listen
  static const String chessRoomJoinedEvent = 'roomJoined';
  static const String chessMoveMadeEvent = 'moveMade';
  static const String chessMoveUpdateEvent = 'moveUpdate';
  static const String chessGameOverEvent = 'chess_game_over';

  /// Server emits when checkmate resolves; same room receives broadcast.
  static const String chessCheckmateEvent = 'checkmate';
  static const String chessDrawEvent = 'draw';
  static const String chessCheckEvent = 'check';
  static const String chessOpponentLeftEvent = 'opponentLeft';
  static const String chessWaitingForOpponentEvent = 'waitingForOpponent';

  // ===== LIVE GAMING API ENDPOINTS =====
  static const String cardGameGetConfig = 'game/getGameConfig';
  static const String cardGameGetLastTen = 'game/getLastTenGame';
  static const String cardGameGetTodayHistory = 'game/getTodayGameHistory';
  static String cardGameGetUserHistory(int userId) => 'game/getGameHistory/$userId';

  static const String greedyGetConfig = 'greedy/getConfig';
  static const String greedyGetAll = 'greedy/getAll';
  static String greedyGetUserHistory(int userId) => 'greedy/getUserHistory/$userId';

  static String spinGetItems(int tier) => 'game/spin/items/$tier';
  static const String spinPlay = 'game/spin';
  static String spinGetUserHistory(int userId) => 'game/spin/history/$userId';

  static const String dicePlayGame = 'dice/playDiceGame';
  static const String diceGetAllHistory = 'dice/getAllDiceHistory';
  static String diceGetUserHistory(int userId) => 'dice/getDiceHistoryByUserId/$userId';

  // ===== LIVE GAMING SOCKET EVENTS =====
  // Card Game (Teen Patti Lucky 3)
  static const String cardGameJoinEvent = 'join_card_game';
  static const String cardGameLeaveEvent = 'leave_card_game';
  static const String cardGameApplySeatEvent = 'apply_card_game_seat';
  static const String cardGameNewStartedEvent = 'newGame_started';
  static const String cardGameUpdateEvent = 'update_game';
  static const String cardGameDeclareEvent = 'declareGame';
  static const String cardGameSyncEvent = 'sync_card_game';
  static const String cardGameOverEvent = 'game_over';

  // Greedy Roulette (8-Slot Fruit/Car)
  static const String greedyJoinEvent = 'join_greedy_game';
  static const String greedyLeaveEvent = 'leave_greedy_game';
  static const String greedyApplyEvent = 'apply_greedy';
  static const String greedyStartedEvent = 'greedy_started';
  static const String greedyUpdateEvent = 'update_greedy';
  static const String greedyDeclaredEvent = 'greedy_declared';
}


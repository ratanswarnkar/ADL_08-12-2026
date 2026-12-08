import 'package:flutter/material.dart';

class RoutePath {
  static final GlobalKey<NavigatorState> rootNavigatorKey =
      GlobalKey<NavigatorState>();
  // Common routes
  static const String splash = '/';
  static const String intro = '/intro';
  static const String feedback = '/feedback';
  static const String serverDown = '/server-down';
  static const String login = '/login';
  static const String whatsappLogin = '/whatsapp-login';
  static const String selectCountry = '/select-country';
  static const String otp = '/otp';
  static const String register = '/register';
  static const String home = '/home';
  static const String homeScreen = '/homeScreen';
  static const String postDetails = '/postDetails';
  static const String viewPostImage = '/viewPostImage';
  static const String voicePartyScreen = '/voicePartyScreen';
  static const String voicePartyMusic = '/voice-party/music';
  static const String voiceVerification = '/voiceVerification';
  static const String voiceMatchScreen = '/voiceMatchScreen';
  static const String settingScreen = '/settingScreen';
  static const String htmlContentView = '/htmlContentView';
  static const String accountScreen = '/accountScreen';
  static const String personalInformationScreen = '/personal-information';
  static const String editName = '/edit-name';
  static const String editAvatar = '/edit-avatar';
  static const String uploadPicture = '/upload-picture';
  static const String uploadGif = '/upload-gif';
  static const String avatarHistory = '/avatar-history';
  static const String editEducation = '/edit-education';
  static const String editSpokenLanguage = '/edit-spoken-language';
  static const String editInterests = '/edit-interests';
  static const String editOccupation = '/edit-occupation';
  static const String editSchool = '/edit-school';
  static const String editQuestionAnswer = '/edit-question-answer';
  static const String editAboutMe = '/edit-about-me';
  static const String createPost = '/create-post';
  static const String systemLanguageScreen = '/system-language';
  static const String chatDetail = '/chat-detail';
  static const String diamondGoldScreen = '/diamond-gold';
  static const String goldRechargeRecordsScreen = '/gold-recharge-records';
  static const String voiceTestScreen = '/voice-test-screen';
  static const String personalityTestTabScreen = '/personality-test-tab-screen';
  static const String personalityTestQuesScreen =
      '/personality-test-ques-screen';
  static const String callMatchScreen = '/call-match-screen';
  static const String callingScreen = '/calling-screen';
  static const String voiceCallScreen = '/voice-call-screen';
  static const String friendSpecisScreen = '/friend-specis-screen';
  static const String findFriendScreen = '/find-friend-screen';
  static const String onlineUserScreen = '/online-user-screen';
  static const String userProfileVisit = '/user-profile-visit';
  static const String followersFollowingScreen = '/followers-following';
  static const String recordQuestionInfo = '/record-ques-info';
  static const String findVoiceTestMatch = '/find-voice-test-match';
  static const String youtubeTestScreen = '/youtube-test-screen';
  static const String youtubeIFrameTestScreen = '/youtube-iframe-test-screen';
  static const String simplePlayerTestScreen = '/simple-player-test-screen';
  static const String storeScreen = '/store';
  static const String giftScreen = '/gift';
  static const String homeSearchScreen = '/home-search';
  static const String createRoom = '/create-room';
  static const String agencySection = '/agency-section';
  static const String agencyRegistration = '/agency-registration';
  static const String allAgencies = '/allAgencies';
  static const String agencyTopup = '/agency-topup';
  static const String joinAgencyPage = '/join-Agency';
  static const String myAgencyScreen = '/my-Agency-Screen';
  static const String agencyRankingScreen = '/agency-ranking-screen';
  static const String agencyMembersScreen = '/agency-members-screen';
  static const String agencyLevelScreen = '/agency-level-screen';

  static const String familyScreen = '/familyScreen';
  static const String createFamilyScreen = '/create-family';
  static const String joinFamilyScreen = '/join-family';
  static const String familyDetailScreen = '/family-detail';
  static const String createFamilyPostScreen = '/family-post-create';
  static const String familyPostDetailsScreen = '/family-post-details';
  static const String familyManagementScreen = '/family-management';
  static const String memberManagementDetailScreen =
      '/member-management-detail';
  static const String memberManagementRecordsScreen =
      '/member-management-records';
  static const String familyRankingScreen = '/family-ranking';
  static const String topFamiliesOfMonthScreen = '/top-families-of-month';
  static const String inviteFriendScreen = '/inviteFriendScreen';
  static const String rewardRecordsScreen = '/rewardRecordsScreen';
  static const String vipScreen = '/vipScreen';
  static const String activateVipScreen = '/activateVipScreen';
  static const String userLevelScreen = '/user-level';
  static const String currentSuperBeanScreen = '/current-super-bean';
  static const String userDetailedHistoryScreen = '/user-detailed-history';
  static const String giftCountingScreen = '/gift-counting';
  static const String sellerListScreen = '/seller-list';
  static const String productScreen = '/product-list';
  static const String gameLeaderboardPage = '/gameLeaderboardPage';

  ///game
  static const String waitingScreen = '/waitingScreen';

  /// Legacy Firebase chess board (uses [GameController] passed via `extra`).
  static const String chessLegacyDashBoard = '/chess-legacy-dash-board';

  /// Live Games
  static const String gameLobby = '/game-lobby';
  static const String cardGameScreen = '/card-game';
  static const String greedyGameScreen = '/greedy-game';
  static const String spinGameScreen = '/spin-game';
  static const String diceGameScreen = '/dice-game';
}


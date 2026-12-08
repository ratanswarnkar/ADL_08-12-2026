import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/features/agency/my_agency/view/join_agency_screen.dart';
import 'package:grandMastii/features/agency/my_agency/view/my_agency_screen.dart';
import 'package:grandMastii/features/agency/my_agency/view/agency_ranking_screen.dart';
import 'package:grandMastii/features/agency/my_agency/view/agency_members_screen.dart';
import 'package:grandMastii/features/agency/my_agency/view/agency_level_screen.dart';
import 'package:grandMastii/features/find_friends/view/friend_specification.dart';
import 'package:grandMastii/features/invite_friend/view/invite_friend_screen.dart';
import 'package:grandMastii/features/profile/view/account_screen.dart';
import 'package:grandMastii/features/profile/view/personal_information_screen.dart';
import 'package:grandMastii/features/profile/view/edit_interests_screen.dart';
import 'package:grandMastii/features/profile/view/edit_occupation_screen.dart';
import 'package:grandMastii/features/profile/view/edit_question_answer_screen.dart';
import 'package:grandMastii/features/profile/view/edit_about_me_screen.dart';
import 'package:grandMastii/features/profile/view/edit_school_screen.dart';
import 'package:grandMastii/features/reward_records/view/reward_records_screen.dart';
import 'package:grandMastii/features/settings/models/personality_test.dart';
import 'package:grandMastii/features/social_media/view/create_post_screen.dart';
import 'package:grandMastii/features/settings/view/diamond_gold.dart';
import 'package:grandMastii/features/settings/view/gold_recharge_records_screen.dart';
import 'package:grandMastii/features/profile/view/edit_avatar_screen.dart';
import 'package:grandMastii/features/profile/view/upload_picture_screen.dart';
import 'package:grandMastii/features/profile/view/upload_gif_screen.dart';
import 'package:grandMastii/features/profile/view/avatar_history_screen.dart';
import 'package:grandMastii/features/profile/view/edit_education_screen.dart';
import 'package:grandMastii/features/profile/view/edit_name_screen.dart';
import 'package:grandMastii/features/profile/view/edit_spoken_language_screen.dart';
import 'package:grandMastii/features/settings/view/settings_screen.dart';
import 'package:grandMastii/features/settings/view/system_language_screen.dart';
import 'package:grandMastii/features/social_media/view/post_details_screen.dart';
import 'package:grandMastii/features/social_media/widgets/view_post_image.dart';
import 'package:grandMastii/features/vip/view/activate_vip_screen.dart';
import 'package:grandMastii/features/user_level/view/user_level_screen.dart';
import 'package:grandMastii/features/voice_call/view/call_match_filter_screen.dart';
import 'package:grandMastii/features/voice_call/view/call_match_screen.dart';
import 'package:grandMastii/features/voice_match/view/voice_match_screen.dart';
import 'package:grandMastii/features/voice_party/models/room.dart';
import 'package:grandMastii/features/voice_party/models/room_member.dart';
import 'package:grandMastii/features/voice_party/view/voice_party_screen.dart';
import 'package:grandMastii/features/gift_counting/view/gift_counting_screen.dart';
import 'package:grandMastii/features/voice_party/view/current_super_bean.dart';
import 'package:grandMastii/features/voice_party/view/music_list_screen.dart';
import 'package:grandMastii/features/voice_party/view/user_detailed_history.dart';
import 'package:grandMastii/features/profile/view/voice_verification_screen.dart';
import 'package:grandMastii/features/voice_test/view/ques_screen.dart';
import 'package:grandMastii/features/voice_test/widgets/record_question_info.dart';
import 'package:grandMastii/features/agency/my_agency/models/agency.dart';
import 'package:grandMastii/shared/widgets/app_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/agency/my_agency/view/agency_registration_screen.dart';
import '../../features/agency/my_agency/view/agency_screen.dart';
import '../../features/agency/my_agency/view/all_agencies_screen.dart';
import '../../features/bottom_navigation/view/bottom_navigation_screen.dart';
import '../../features/chat/view/chat_detail_screen.dart';
import '../../features/e-commerce/view/all_product_screen.dart';
import '../../features/family/view/create_family_screen.dart';
import '../../features/family/view/family_management_screen.dart';
import '../../features/family/view/member_management_detail_screen.dart';
import '../../features/family/view/member_management_records_screen.dart';
import '../../features/family/view/family_screen.dart';
import '../../features/family/view/family_detail_screen.dart';
import '../../features/family/view/family_ranking_screen.dart';
import '../../features/family/view/join_family_screen.dart';
import '../../features/family/view/top_families_of_month_screen.dart';
import '../../features/family/models/family.dart';
import '../../features/family/models/family_details.dart';
import '../../features/family/view/create_family_post_screen.dart';
import '../../features/family/view/family_post_details_screen.dart';
import '../../features/find_friends/view/find_match_screen.dart';
import '../../features/game/view/game_screen.dart';
import '../../features/game/services/game_services.dart';
import '../../features/game/view/waiting_screen.dart';
import 'package:provider/provider.dart' as provider_pkg;
import '../../features/home/view/game_ranking_screen.dart';
import '../../features/home/view/home_screen.dart';
import '../../features/home/view/home_search_screen.dart';
import '../../features/party/view/choose_room_topic.dart';
import '../../features/personality/view/test_ques_screen.dart';
import '../../features/personality/view/test_tab_screen.dart';
import '../../features/profile/view/followers_following_screen.dart';
import '../../features/seller/view/seller_list_screen.dart';
import '../../features/profile/widgets/purchased_gifts_tab.dart';
import '../../features/settings/view/widgets/html_view.dart';
import '../../features/social_media/view/online_users.dart';
import '../../features/social_media/view/user_profile_visit.dart';
import '../../features/start_up/view/intro_screen.dart';
import '../../features/start_up/view/feedback_screen.dart';
import '../../features/start_up/view/server_down_screen.dart';
import '../../features/start_up/view/splash_screen.dart';
import '../../features/auth/view/login_screen.dart';
import '../../features/auth/view/whatsapp_login_screen.dart';
import '../../features/auth/view/otp_verification_screen.dart';
import '../../features/auth/view/select_country_screen.dart';
import '../../features/auth/view/register_screen.dart';
import '../../features/game/live_games/views/game_lobby_screen.dart';
import '../../features/game/live_games/views/card_game_screen.dart';

import '../../features/store/view/store_screen.dart';
import '../../features/voice_party/view/video_list_screen.dart';
import '../../features/voice_test/view/find_voice_test_match.dart';
import '../../features/youtube_player/view/youtube_player_test_screen.dart';
import '../../features/youtube_player/view/youtube_iframe_test_screen.dart';
import '../../features/youtube_player/view/simple_player_test_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: RoutePath.rootNavigatorKey,
    initialLocation: RoutePath.splash,
    debugLogDiagnostics: true,
    routes: [
      // Splash Screen
      GoRoute(
        path: RoutePath.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: RoutePath.intro,
        builder: (context, state) => IntroScreen(),
      ),
      GoRoute(
        path: RoutePath.feedback,
        builder: (context, state) => const FeedbackScreen(),
      ),

      GoRoute(
        path: RoutePath.serverDown,
        builder: (context, state) => const ServerDownScreen(),
      ),
      GoRoute(
        path: RoutePath.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: RoutePath.whatsappLogin,
        builder: (context, state) => const WhatsAppLoginScreen(),
      ),
      GoRoute(
        path: RoutePath.selectCountry,
        builder: (context, state) => const SelectCountryScreen(),
      ),
      GoRoute(
        path: RoutePath.otp,
        builder: (context, state) {
          if (state.extra is Map<String, dynamic>) {
            final data = state.extra as Map<String, dynamic>;
            return OtpVerificationScreen(
              phoneNumber: data['phoneNumber'] as String? ?? '',
              countryId: data['countryId'] as int?,
            );
          } else {
            // Backward compatibility: if extra is a String, treat as phone number
            final phone = state.extra as String? ?? '';
            return OtpVerificationScreen(phoneNumber: phone);
          }
        },
      ),
      GoRoute(
        path: RoutePath.register,
        builder: (context, state) {
          if (state.extra is Map<String, dynamic>) {
            final data = state.extra as Map<String, dynamic>;
            // Check if this is Google sign-in data
            if (data.containsKey('email')) {
              return RegisterScreen(
                googleEmail: data['email'] as String?,
                googleName: data['name'] as String?,
                googlePhotoUrl: data['photoUrl'] as String?,
              );
            } else {
              // Legacy phone registration flow
              return RegisterScreen(
                phoneNumber: data['phoneNumber'] as String? ?? '',
                countryId: data['countryId'] as int?,
              );
            }
          } else {
            // Backward compatibility: if extra is a String, treat as phone number
            final phone = state.extra as String? ?? '';
            return RegisterScreen(phoneNumber: phone);
          }
        },
      ),

      GoRoute(
        path: RoutePath.home,
        builder: (context, state) => const BottomNavigationScreen(),
      ),
      GoRoute(
        path: RoutePath.homeScreen,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: RoutePath.homeSearchScreen,
        builder: (context, state) => const HomeSearchScreen(),
      ),
      GoRoute(
        path: RoutePath.postDetails,
        builder: (context, state) {
          final postDetails =
              (state.extra as Map<String, dynamic>?) ??
              const <String, dynamic>{};
          return PostDetailsScreen(post: postDetails);
        },
      ),
      GoRoute(
        path: RoutePath.viewPostImage,
        builder: (context, state) {
          final post = state.extra as Map<String, dynamic>;
          return ViewPostImageScreen(img: post);
        },
      ),
      GoRoute(
        path: RoutePath.voicePartyScreen,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final roomIdRaw = extra?['roomId'];
          final roomId = roomIdRaw is int
              ? roomIdRaw
              : (roomIdRaw is String ? int.tryParse(roomIdRaw) : null);
          final roomCode = extra?['roomCode'] as String?;
          return VoicePartyScreen(roomId: roomId, roomCode: roomCode);
        },
      ),
      GoRoute(
        path: RoutePath.voicePartyMusic,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final roomIdRaw = extra?['roomId'];
          final roomId = roomIdRaw is int
              ? roomIdRaw
              : (roomIdRaw is String ? int.tryParse(roomIdRaw) ?? 0 : 0);
          return MusicListScreen(roomId: roomId);
        },
      ),
      GoRoute(
        path: RoutePath.currentSuperBeanScreen,
        builder: (context, state) => const CurrentSuperBean(),
      ),
      GoRoute(
        path: RoutePath.userDetailedHistoryScreen,
        builder: (context, state) => const UserDetailedHistory(),
      ),
      GoRoute(
        path: RoutePath.voiceVerification,
        builder: (context, state) => const VoiceVerificationScreen(),
      ),
      GoRoute(
        path: RoutePath.voiceMatchScreen,
        builder: (context, state) {
          return VoiceMatchScreen();
        },
      ),
      GoRoute(
        path: RoutePath.settingScreen,
        builder: (context, state) {
          return SettingsScreen();
        },
      ),
      GoRoute(
        path: RoutePath.accountScreen,
        builder: (context, state) => const AccountScreen(),
      ),
      GoRoute(
        path: RoutePath.personalInformationScreen,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final user = extra?['user'];
          return PersonalInformationScreen(user: user);
        },
      ),
      GoRoute(
        path: RoutePath.rewardRecordsScreen,
        builder: (context, state) {
          final roomId = state.extra as int?;
          return RewardRecordsScreen(roomId: roomId);
        },
      ),

      GoRoute(
        path: RoutePath.activateVipScreen,
        builder: (context, state) => const ActivateVipScreen(),
      ),
      GoRoute(
        path: RoutePath.userLevelScreen,
        builder: (context, state) => const UserLevelScreen(),
      ),

      GoRoute(
        path: RoutePath.editName,
        builder: (context, state) {
          final initial = state.extra as String?;
          return EditNameScreen(initialName: initial);
        },
      ),
      GoRoute(
        path: RoutePath.editAvatar,
        builder: (context, state) {
          final avatar = state.extra as String?;
          return EditAvatarScreen(initialAvatar: avatar);
        },
      ),
      GoRoute(
        path: RoutePath.uploadPicture,
        builder: (context, state) => const UploadPictureScreen(),
      ),
      GoRoute(
        path: RoutePath.uploadGif,
        builder: (context, state) => const UploadGifScreen(),
      ),
      GoRoute(
        path: RoutePath.avatarHistory,
        builder: (context, state) => const AvatarHistoryScreen(),
      ),
      GoRoute(
        path: RoutePath.editEducation,
        builder: (context, state) {
          final initial = state.extra as String?;
          return EditEducationScreen(initialEducation: initial);
        },
      ),
      GoRoute(
        path: RoutePath.editSpokenLanguage,
        builder: (context, state) {
          final initial = state.extra as String?;
          return EditSpokenLanguageScreen(initialLanguage: initial);
        },
      ),
      GoRoute(
        path: RoutePath.editOccupation,
        builder: (context, state) {
          final initial = state.extra as String?;
          return EditOccupationScreen(initialOccupation: initial);
        },
      ),
      GoRoute(
        path: RoutePath.editSchool,
        builder: (context, state) {
          final initial = state.extra as String?;
          return EditSchoolScreen(initialSchool: initial);
        },
      ),
      GoRoute(
        path: RoutePath.createPost,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return CreatePostScreen(
            room: extra?['room'],
            hostMember: extra?['hostMember'],
            isRoomShare: extra?['isRoomShare'] ?? false,
          );
        },
      ),
      GoRoute(
        path: RoutePath.editInterests,
        builder: (context, state) => const EditInterestsScreen(),
      ),
      GoRoute(
        path: RoutePath.editQuestionAnswer,
        builder: (context, state) {
          final questionId = state.uri.queryParameters['questionId'];
          return EditQuestionAnswerScreen(
            initialQuestionId: questionId != null
                ? int.tryParse(questionId)
                : null,
          );
        },
      ),
      GoRoute(
        path: RoutePath.editAboutMe,
        builder: (context, state) {
          final bio = state.uri.queryParameters['bio'];
          return EditAboutMeScreen(initialBio: bio);
        },
      ),
      GoRoute(
        path: RoutePath.systemLanguageScreen,
        builder: (context, state) => const SystemLanguageScreen(),
      ),
      GoRoute(
        path: RoutePath.htmlContentView,
        builder: (context, state) {
          final data = state.extra as Map<String, dynamic>;
          return HtmlViewerScreen(
            title: data['title'],
            htmlContent: data['content'],
          );
        },
      ),
      GoRoute(
        path: RoutePath.chatDetail,
        builder: (context, state) {
          final data = state.extra as Map<String, dynamic>;
          final otherUserIdRaw = data['otherUserId'];
          final otherUserId = otherUserIdRaw is int
              ? otherUserIdRaw
              : (otherUserIdRaw is String
                    ? int.tryParse(otherUserIdRaw) ?? 0
                    : 0);
          final isReadonly = data['isReadonly'] as bool? ?? false;
          return ChatDetailScreen(
            conversationId: data['conversationId'] as String,
            otherUserId: otherUserId,
            contactName: data['contactName'] as String,
            contactAvatarUrl: data['contactAvatarUrl'] as String?,
            isReadonly: isReadonly,
          );
        },
      ),
      GoRoute(
        path: RoutePath.diamondGoldScreen,
        builder: (context, state) {
          final extraRaw = state.extra;
          final extra = extraRaw is int
              ? extraRaw
              : (extraRaw is String ? int.tryParse(extraRaw) ?? 0 : 0);
          return DiamondGoldScreen(initialTabIndex: extra);
        },
      ),
      GoRoute(
        path: RoutePath.goldRechargeRecordsScreen,
        builder: (context, state) => const GoldRechargeRecordsScreen(),
      ),
      GoRoute(
        path: RoutePath.voiceTestScreen,
        builder: (context, state) {
          return QuesScreen();
        },
      ),
      GoRoute(
        path: RoutePath.personalityTestTabScreen,
        builder: (context, state) {
          return TestTabScreen();
        },
      ),
      GoRoute(
        path: RoutePath.personalityTestQuesScreen,
        builder: (context, state) {
          return TestQuesScreen(
            personalityTest: state.extra as PersonalityTest?,
          );
        },
      ),
      GoRoute(
        path: RoutePath.callMatchScreen,
        builder: (context, state) {
          return CallMatchScreen();
        },
      ),
      GoRoute(
        path: RoutePath.voiceCallScreen,
        builder: (context, state) {
          return VoiceCallScreen();
        },
      ),
      GoRoute(
        path: RoutePath.friendSpecisScreen,
        builder: (context, state) {
          return FriendSpecificationScreen();
        },
      ),
      GoRoute(
        path: RoutePath.findFriendScreen,
        builder: (context, state) {
          return FindFriendScreen();
        },
      ),
      GoRoute(
        path: RoutePath.onlineUserScreen,
        builder: (context, state) {
          return OnlineUsersScreen();
        },
      ),
      GoRoute(
        path: RoutePath.recordQuestionInfo,
        builder: (context, state) {
          return RecordQuestionInfo();
        },
      ),
      GoRoute(
        path: RoutePath.findVoiceTestMatch,
        builder: (context, state) {
          return FindVoiceTestMatch();
        },
      ),
      GoRoute(
        path: RoutePath.userProfileVisit,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final userId = extra?['userId'] as int?;
          if (userId == null) {
            // Fallback: try to get from query parameters
            final userIdParam = state.uri.queryParameters['userId'];
            final parsedUserId = userIdParam != null
                ? int.tryParse(userIdParam)
                : null;
            if (parsedUserId == null) {
              return Scaffold(body: Center(child: Text('User ID is required')));
            }
            return UsersProfileScreen(userId: parsedUserId);
          }
          return UsersProfileScreen(userId: userId);
        },
      ),
      GoRoute(
        path: RoutePath.youtubeTestScreen,
        builder: (context, state) {
          return const YouTubePlayerTestScreen();
        },
      ),
      GoRoute(
        path: RoutePath.youtubeIFrameTestScreen,
        builder: (context, state) {
          return const YouTubeIFrameTestScreen();
        },
      ),
      GoRoute(
        path: RoutePath.simplePlayerTestScreen,
        builder: (context, state) {
          return const SimplePlayerTestScreen();
        },
      ),
      GoRoute(
        path: RoutePath.followersFollowingScreen,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final userIdRaw = extra?['userId'];
          final userID = userIdRaw is int
              ? userIdRaw
              : (userIdRaw is String ? int.tryParse(userIdRaw) ?? 0 : 0);
          final displayMode = extra?['displayMode'] as String? ?? 'followers';
          final room = extra?['room'] as Room?;
          final hostMember = extra?['hostMember'] as RoomMember?;
          return FollowersFollowingScreen(
            userId: userID,
            displayModeString: displayMode,
            room: room,
            hostMember: hostMember,
          );
        },
      ),
      GoRoute(
        path: RoutePath.sellerListScreen,
        builder: (context, state) => const SellerListScreen(),
      ),
      GoRoute(
        path: '/voice-party/video',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final roomIdRaw = extra?['roomId'];
          final roomId = roomIdRaw is int
              ? roomIdRaw
              : (roomIdRaw is String ? int.tryParse(roomIdRaw) ?? 0 : 0);
          return VideoListScreen(roomId: roomId);
        },
      ),
      GoRoute(
        path: RoutePath.storeScreen,
        builder: (context, state) {
          return const StoreScreen();
        },
      ),
      GoRoute(
        path: RoutePath.createRoom,
        builder: (context, state) {
          return const CreatePartyRoom();
        },
      ),

      GoRoute(
        path: RoutePath.familyScreen,
        builder: (context, state) {
          return const FamilyScreen();
        },
      ),
      GoRoute(
        path: RoutePath.createFamilyScreen,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return CreateFamilyScreen(existingFamily: extra);
        },
      ),
      GoRoute(
        path: RoutePath.joinFamilyScreen,
        builder: (context, state) {
          return const JoinFamilyScreen();
        },
      ),
      GoRoute(
        path: RoutePath.familyDetailScreen,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final family = extra != null ? Family.fromJson(extra) : null;
          if (family == null) {
            return const JoinFamilyScreen();
          }
          final isOwnFamily = extra?['is_own_family'] as bool? ?? false;
          return FamilyDetailScreen(family: family, isOwnFamily: isOwnFamily);
        },
      ),
      GoRoute(
        path: RoutePath.createFamilyPostScreen,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final familyIdRaw = extra?['familyId'];
          final familyId = familyIdRaw is int
              ? familyIdRaw
              : (familyIdRaw is String ? int.tryParse(familyIdRaw) ?? 0 : 0);
          return CreateFamilyPostScreen(familyId: familyId);
        },
      ),
      GoRoute(
        path: RoutePath.familyPostDetailsScreen,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final postIdRaw = extra?['postId'];
          final postId = postIdRaw is int
              ? postIdRaw
              : (postIdRaw is String ? int.tryParse(postIdRaw) ?? 0 : 0);
          return FamilyPostDetailsScreen(postId: postId);
        },
      ),
      GoRoute(
        path: RoutePath.familyManagementScreen,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final familyIdRaw = extra?['familyId'];
          final familyId = familyIdRaw is int
              ? familyIdRaw
              : (familyIdRaw is String ? int.tryParse(familyIdRaw) ?? 0 : 0);
          final familyName = extra?['familyName'] as String? ?? '';
          return FamilyManagementScreen(
            familyId: familyId,
            familyName: familyName,
          );
        },
      ),
      GoRoute(
        path: RoutePath.memberManagementDetailScreen,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final familyIdRaw = extra?['familyId'];
          final familyId = familyIdRaw is int
              ? familyIdRaw
              : (familyIdRaw is String ? int.tryParse(familyIdRaw) ?? 0 : 0);
          final familyName = extra?['familyName'] as String? ?? '';
          return MemberManagementDetailScreen(
            familyId: familyId,
            familyName: familyName,
          );
        },
      ),
      GoRoute(
        path: RoutePath.memberManagementRecordsScreen,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final familyIdRaw = extra?['familyId'];
          final familyId = familyIdRaw is int
              ? familyIdRaw
              : (familyIdRaw is String ? int.tryParse(familyIdRaw) ?? 0 : 0);
          return MemberManagementRecordsScreen(familyId: familyId);
        },
      ),
      GoRoute(
        path: RoutePath.familyRankingScreen,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final familyJson = extra?['family'];
          final family = familyJson is Map<String, dynamic>
              ? Family.fromJson(familyJson)
              : null;
          final familyDetails = extra?['familyDetails'] as FamilyDetails?;
          if (family == null) {
            return const Scaffold(
              body: Center(child: Text('Family data required')),
            );
          }
          return FamilyRankingScreen(
            family: family,
            familyDetails: familyDetails,
          );
        },
      ),
      GoRoute(
        path: RoutePath.topFamiliesOfMonthScreen,
        builder: (context, state) => const TopFamiliesOfMonthScreen(),
      ),
      GoRoute(
        path: RoutePath.inviteFriendScreen,
        builder: (context, state) {
          return const InviteFriendScreen();
        },
      ),
      GoRoute(
        path: RoutePath.giftScreen,
        builder: (context, state) {
          final userIdRaw = state.extra;
          final userId = userIdRaw is int
              ? userIdRaw
              : (userIdRaw is String ? int.tryParse(userIdRaw) ?? 0 : 0);
          return Scaffold(
            extendBodyBehindAppBar: true,
            appBar: AppAppBar(
              title: 'Backpack',
              textColor: Colors.black,
              backgroundColor: Colors.transparent,
            ),
            body: PurchasedGiftsTab(userId: userId),
          );
        },
      ),
      GoRoute(
        path: RoutePath.giftCountingScreen,
        builder: (context, state) {
          return Scaffold(
            backgroundColor: Colors.transparent,
            body: const GiftCountingScreen(),
          );
        },
      ),
      GoRoute(
        path: RoutePath.productScreen,
        builder: (context, state) {
          return Scaffold(
            backgroundColor: Colors.transparent,
            body: const ProductScreen(),
          );
        },
      ),

      GoRoute(
        path: RoutePath.agencySection,
        builder: (context, state) {
          return const AgencySectionScreen();
        },
      ),
      GoRoute(
        path: RoutePath.agencyRegistration,
        builder: (context, state) {
          return const AgencyRegistrationScreen();
        },
      ),
      GoRoute(
        path: RoutePath.allAgencies,
        builder: (context, state) {
          return const AllAgenciesScreen();
        },
      ),

      // GoRoute(
      //   path: RoutePath.agencyTopup,
      //   builder: (context, state) {
      //     return const AgencyTopUpScreen();
      //   },
      // ),
      GoRoute(
        path: RoutePath.joinAgencyPage,
        builder: (context, state) {
          final extra = state.extra;
          Agency? agency;
          if (extra is Agency) {
            agency = extra;
          } else if (extra is Map<String, dynamic>) {
            agency = Agency.fromJson(extra);
          }
          return JoinAgencyPage(agency: agency);
        },
      ),
      GoRoute(
        path: RoutePath.myAgencyScreen,
        builder: (context, state) {
          return const MyAgencyScreen();
        },
      ),
      GoRoute(
        path: RoutePath.agencyRankingScreen,
        builder: (context, state) {
          return const AgencyRankingScreen();
        },
      ),
      GoRoute(
        path: RoutePath.agencyMembersScreen,
        builder: (context, state) {
          final extra = state.extra;
          final agencyId = extra is int
              ? extra
              : int.tryParse('${extra ?? ''}') ?? 0;
          return AgencyMembersScreen(agencyId: agencyId);
        },
      ),
      GoRoute(
        path: RoutePath.agencyLevelScreen,
        builder: (context, state) {
          final extra = state.extra;
          final agencyId = extra is int
              ? extra
              : int.tryParse('${extra ?? ''}') ?? 0;
          return AgencyLevelScreen(agencyId: agencyId);
        },
      ),
      GoRoute(
        path: RoutePath.gameLeaderboardPage,
        builder: (context, state) {
          return const GameLeaderboardPage();
        },
      ),

      ///game section
      GoRoute(
        path: RoutePath.chessLegacyDashBoard,
        builder: (context, state) {
          final map = state.extra as Map<String, dynamic>?;
          final gc = map?['gameController'] as GameController?;
          final p1 = map?['player1'] as String? ?? 'You';
          final p2 = map?['player2'] as String? ?? 'Opponent';
          if (gc == null) {
            return const Scaffold(
              body: Center(child: Text('Game unavailable')),
            );
          }
          return provider_pkg.ChangeNotifierProvider<GameController>.value(
            value: gc,
            child: DashBoardScreen(player1: p1, player2: p2),
          );
        },
      ),
      GoRoute(
        path: RoutePath.waitingScreen,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return WaitingScreen(
            roomId: extra?['roomId'] as String? ?? '',
            myUserId: extra?['myUserId'] as String? ?? '',
            myName: extra?['myName'] as String? ?? 'Player',
            myImage: extra?['myImage'] as String?,
            initialPlayers: extra?['players'] is List
                ? List<Map<String, dynamic>>.from(extra!['players'] as List)
                : const [],
            initialIsMyTurn: extra?['isMyTurn'] as bool? ?? false,
            initialTurnPlayerId: extra?['turnPlayerId'] as String?,
            isChessLobbyCreator:
                extra?['isChessLobbyCreator'] as bool? ?? false,
            initialRoomIsWhiteTurn: extra?['isWhiteTurn'] as bool?,
          );
        },
      ),
      GoRoute(
        path: RoutePath.gameLobby,
        builder: (context, state) => const GameLobbyScreen(),
      ),
      GoRoute(
        path: RoutePath.cardGameScreen,
        builder: (context, state) => const CardGameScreen(),
      ),
    ],
    // Error handling
    errorBuilder: (context, state) {
      return Scaffold(
        appBar: AppBar(title: Text('Ops!')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Page not found: ${state.uri}'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.pop(),
                child: const Text('Go Back'),
              ),
            ],
          ),
        ),
      );
    },
  );
});

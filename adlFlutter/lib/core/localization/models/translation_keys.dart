/// Translation keys constants class
/// Follows the pattern of Label/Graphics classes for consistency
/// Usage: TranslationKeys.authLogin.tr(ref) or loc.translate(TranslationKeys.authLogin)
class TranslationKeys {
  const TranslationKeys._();

  // App
  static const appTitle = 'app.title';
  static const appLoading = 'app.loading';
  static const appError = 'app.error';

  // Auth
  static const authLogin = 'auth.login';
  static const authRegister = 'auth.register';
  static const authWelcome = 'auth.welcome';
  static const authWelcomeMessage = 'auth.welcome_message';
  static const authSending = 'auth.sending';
  static const authNext = 'auth.next';
  static const authSkip = 'auth.skip';
  static const authSendOtp = 'auth.send_otp';
  static const authVerifyOtp = 'auth.verify_otp';
  static const authResendOtp = 'auth.resend_otp';

  // Registration Steps
  static const regSelectLanguage = 'reg.select_language';
  static const regSelectLanguageDescription = 'reg.select_language_description';
  static const regSelectGender = 'reg.select_gender';
  static const regSelectDateOfBirth = 'reg.select_date_of_birth';
  static const regSelectAvatar = 'reg.select_avatar';
  static const regEnterNickname = 'reg.enter_nickname';
  static const regContentLanguage = 'reg.content_language';
  static const regContentLanguageDescription =
      'reg.content_language_description';

  // Common
  static const commonCancel = 'common.cancel';
  static const commonDone = 'common.done';
  static const commonSave = 'common.save';
  static const commonDelete = 'common.delete';
  static const commonEdit = 'common.edit';
  static const commonBack = 'common.back';
  static const commonNext = 'common.next';
  static const commonContinue = 'common.continue';
  static const commonOk = 'common.ok';
  static const commonSkip = 'common.skip';

  // Find Friends
  static const findMatchFinding = 'find_match.finding';
  static const findMatchSuccessfully = 'find_match.successfully';
  static const findMatchPercentage = 'find_match.percentage';

  // Settings
  static const settingsTitle = 'settings.title';
  static const settingsAccount = 'settings.account';
  static const settingsMatchSwitch = 'settings.match_switch';
  static const settingsMatchSwitchHint = 'settings.match_switch_hint';
  static const settingsPrivacy = 'settings.privacy';
  static const settingsPrivacyOptionsTitle = 'settings.privacy_options_title';
  static const settingsNotifications = 'settings.notifications';
  static const settingsPushNotification = 'settings.push_notification';
  static const settingsNotificationUpdated = 'settings.notification_updated';
  static const settingsMessageNotification = 'settings.message_notification';
  static const settingsMessageNotificationHint =
      'settings.message_notification_hint';
  static const settingsBlockedList = 'settings.blocked_list';
  static const settingsSystemLanguage = 'settings.system_language';
  static const settingsContentLanguage = 'settings.content_language';
  static const settingsContentLanguageHint = 'settings.content_language_hint';
  static const settingsContentLanguageUpdated =
      'settings.content_language_updated';
  static const settingsShareApp = 'settings.share_app';
  static const settingsCheckForUpdate = 'settings.check_for_update';
  static const settingsHelpFeedback = 'settings.help_feedback';
  static const settingsPrivacyPolicy = 'settings.privacy_policy';
  static const settingsTermsConditions = 'settings.terms_conditions';
  static const settingsAboutUs = 'settings.about_us';
  static const settingsClearCache = 'settings.clear_cache';
  static const settingsClearChatCache = 'settings.clear_chat_cache';
  static const settingsLogOut = 'settings.log_out';
  static const settingsDeleteAccount = 'settings.delete_account';
  static const settingsLogOutQuestion = 'settings.log_out_question';
  static const settingsLogOutMessage = 'settings.log_out_message';
  static const settingsSelectPreferredLanguage =
      'settings.select_preferred_language';
  static const settingsPreventFollowingRoom = 'settings.prevent_following_room';
  static const settingsPreventFollowingRoomHint =
      'settings.prevent_following_room_hint';
  static const settingsWhoCanChatToMe = 'settings.who_can_chat_to_me';
  static const settingsWhoUpdated = 'settings.who_can_chat_updated';
  static const settingsWhoOptionEvery = 'settings.who_can_chat.every';
  static const settingsWhoOptionFollowers = 'settings.who_can_chat.followers';
  static const settingsWhoOptionNone = 'settings.who_can_chat.none';
  static const settingsMysteriousVisitor = 'settings.mysterious_visitor';
  static const settingsMysteriousVisitorHint =
      'settings.mysterious_visitor_hint';
  static const settingsPrivacyUpdated = 'settings.privacy_updated';
  static const settingsPushAll = 'settings.push.all';
  static const settingsPushMessagesMoments = 'settings.push.messages_moments';
  static const settingsPushMessagesOnly = 'settings.push.messages_only';
  static const settingsPushNone = 'settings.push.none';

  // Bottom Navigation
  static const bottomNavHome = 'bottom_nav.home';
  static const bottomNavParty = 'bottom_nav.discover';
  static const bottomNavChats = 'bottom_nav.inbox';
  static const bottomNavProfile = 'bottom_nav.me';
  static const bottomNavEcommerce = 'bottom_nav.ecommerce';

  // Profile
  static const profileTitle = 'profile.title';
  static const profileAccount = 'profile.account';
  static const profileEditProfile = 'profile.edit_profile';
  static const profileAboutMe = 'profile.about_me';
  static const profileWriteBioIntro = 'profile.write_bio_intro';
  static const profileBioPlaceholder = 'profile.bio_placeholder';
  static const profileBioMaxLength = 'profile.bio_max_length';
  static const profileOccupationTitle = 'profile.occupation_title';
  static const profileOccupationSubtitle = 'profile.occupation_subtitle';
  static const profileOccupationSuccess = 'profile.occupation_success';
  static const profileAddOccupation = 'profile.add_occupation';
  static const profileSchoolTitle = 'profile.school_title';
  static const profileSchoolSubtitle = 'profile.school_subtitle';
  static const profileSchoolSearchHint = 'profile.school_search_hint';
  static const profileSchoolSuccess = 'profile.school_success';
  static const profileSchoolEmpty = 'profile.school_empty';
  static const profileName = 'profile.name';
  static const profileGender = 'profile.gender';
  static const profileBirthday = 'profile.birthday';
  static const profileAge = 'profile.age';
  static const profileInterests = 'profile.interests';
  static const profileOccupation = 'profile.occupation';
  static const profileSchool = 'profile.school';
  static const profileSpokenLanguages = 'profile.spoken_languages';
  static const profileQuestions = 'profile.questions';
  static const profileMoments = 'profile.moments';
  static const profilePosts = 'profile.posts';
  static const profileTab = 'profile.tab';
  static const profileHonor = 'profile.honor';
  static const profileGifts = 'profile.gifts';
  static const profileLevel = 'profile.level';
  static const profileExperience = 'profile.experience';
  static const profileFollowers = 'profile.followers';
  static const profileFollowing = 'profile.following';
  static const profileFriends = 'profile.friends';
  static const profileVisitors = 'profile.visitors';
  static const profileMenuTitle = 'profile.menu_title';
  static const profileCoins = 'profile.coins';
  static const profileDiamonds = 'profile.diamonds';
  static const profileLoveZone = 'profile.love_zone';
  static const profileEdit = 'profile.edit';
  static const profileSave = 'profile.save';
  static const profileCancel = 'profile.cancel';
  static const profileDone = 'profile.done';
  static const profileNext = 'profile.next';
  static const profileBack = 'profile.back';
  static const profileSkip = 'profile.skip';
  static const profileContinue = 'profile.continue';
  static const profileFinish = 'profile.finish';
  static const profileLoading = 'profile.loading';
  static const profileError = 'profile.error';
  static const profileSuccess = 'profile.success';
  static const profileFailed = 'profile.failed';
  static const profileRetry = 'profile.retry';
  static const profileReload = 'profile.reload';
  static const profileNoData = 'profile.no_data';
  static const profileNoInternet = 'profile.no_internet';
  static const profileOffline = 'profile.offline';
  static const profileOnline = 'profile.online';

  // Profile UI Texts
  static const profileWelcomeUser = 'profile.welcome_user';
  static const profileWelcomeUserPlaceholder =
      'profile.welcome_user_placeholder';
  static const profileHonorComingSoon = 'profile.honor_coming_soon';
  static const profileGiftComingSoon = 'profile.gift_coming_soon';
  static const profileCloseFriends = 'profile.close_friends';
  static const profileCloseFriendsCount = 'profile.close_friends_count';
  static const profileNoBestieYet = 'profile.no_bestie_yet';
  static const profileUserIdLabel = 'profile.user_id_label';
  static const profileUserIdPlaceholder = 'profile.user_id_placeholder';
  static const profileLevelLabel = 'profile.level_label';
  static const profileCharisma = 'profile.charisma';
  static const profileContribution = 'profile.contribution';
  static const profileAddVoice = 'profile.add_voice';

  // Followers/Following Screen
  static const profileNoFriendsYet = 'profile.no_friends_yet';
  static const profileNoFollowersYet = 'profile.no_followers_yet';
  static const profileNotFollowingAnyoneYet =
      'profile.not_following_anyone_yet';
  static const profileNoVisitorsYet = 'profile.no_visitors_yet';
  static const profileFriendsWillAppearHere =
      'profile.friends_will_appear_here';
  static const profileFollowersWillAppearHere =
      'profile.followers_will_appear_here';
  static const profileFollowingWillAppearHere =
      'profile.following_will_appear_here';
  static const profileVisitorsWillAppearHere =
      'profile.visitors_will_appear_here';

  // Moments/Posts
  static const profileSignInToSeeMoments = 'profile.sign_in_to_see_moments';
  static const profileNoMomentsYet = 'profile.no_moments_yet';
  static const profileNoMomentsDescription = 'profile.no_moments_description';

  // Profile Info
  static const profileInfoName = 'profile.profile_info_name';
  static const profileInfoGender = 'profile.profile_info_gender';
  static const profileInfoAge = 'profile.profile_info_age';
  static const profileInfoDateOfBirth = 'profile.profile_info_date_of_birth';
  static const profileInfoPhone = 'profile.profile_info_phone';
  static const profileInfoEmail = 'profile.profile_info_email';
  static const profileInfoInterests = 'profile.profile_info_interests';
  static const profileInfoEducation = 'profile.profile_info_education';
  static const profileInfoSpokenLanguage =
      'profile.profile_info_spoken_language';
  static const profileErrorLoadingProfile = 'profile.error_loading_profile';
  static const profileNoProfileData = 'profile.no_profile_data';

  // Profile Menu Items
  static const profileMenuRewards = 'profile.menu.rewards';
  static const profileMenuTasks = 'profile.menu.tasks';
  static const profileMenuStore = 'profile.menu.store';
  static const profileMenuRelationship = 'profile.menu.relationship';
  static const profileMenuPremium = 'profile.menu.premium';
  static const profileMenuVip = 'profile.menu.vip';
  static const profileMenuWallet = 'profile.menu.wallet';
  static const profileMenuMonthlyCard = 'profile.menu.monthly_card';
  static const profileMenuGloryStar = 'profile.menu.glory_star';
  static const profileMenuCoupon = 'profile.menu.coupon';
  static const profileMenuHonorLevel = 'profile.menu.honor_level';
  static const profileMenuFamily = 'profile.menu.family';
  static const profileMenuMatchmaker = 'profile.menu.matchmaker';
  static const profileMenuBackpack = 'profile.menu.backpack';
  static const profileMenuAchatPass = 'profile.menu.achat_pass';
  static const profileMenuRoomPremium = 'profile.menu.room_premium';
  static const profileMenuLevel = 'profile.menu.level';
  static const profileMenuInstagram = 'profile.menu.instagram';
  static const profileMenuShare = 'profile.menu.share';
  static const profileMenuHelp = 'profile.menu.help';
  static const profileMenuRoomBadge = 'profile.menu.room_badge';
  static const profileMenuBadge = 'profile.menu.badge';
  static const profileMenuRoomTitle = 'profile.menu.room_title';
  static const profileMenuFeedback = 'profile.menu.feedback';
  static const profileMenuSettings = 'profile.menu.settings';
  static const profileMenuLogout = 'profile.menu.logout';

  // // Profile Edit Fields
  // static const profileEditName = 'profile.edit.name';
  // static const profileEditGender = 'profile.edit.gender';
  // static const profileEditBirthday = 'profile.edit.birthday';
  // static const profileEditLanguage = 'profile.edit.language';
  // static const profileEditInterests = 'profile.edit.interests';
  // static const profileEditEducation = 'profile.edit.education';
  // static const profileEditOccupation = 'profile.edit.occupation';
  // static const profileEditSchool = 'profile.edit.school';
  // static const profileEditSpokenLanguages = 'profile.edit.spoken_languages';
  // static const profileEditAboutMe = 'profile.edit.about_me';
  // static const profileEditAvatar = 'profile.edit.avatar';
  // static const profileEditCover = 'profile.edit.cover';

  // Profile Education Levels
  static const profileEducationHighSchool = 'profile.education.high_school';
  static const profileEducationCollege = 'profile.education.college';
  static const profileEducationDegree = 'profile.education.degree';
  static const profileEducationPostGraduation =
      'profile.education.post_graduation';
  static const profileEducationPhd = 'profile.education.phd';

  // Profile Languages
  static const profileLanguageAssamese = 'profile.language.assamese';
  static const profileLanguageBengali = 'profile.language.bengali';
  static const profileLanguageBodo = 'profile.language.bodo';
  static const profileLanguageDogri = 'profile.language.dogri';
  static const profileLanguageEnglish = 'profile.language.english';
  static const profileLanguageGujarati = 'profile.language.gujarati';
  static const profileLanguageHindi = 'profile.language.hindi';
  static const profileLanguageKannada = 'profile.language.kannada';
  static const profileLanguageKashmiri = 'profile.language.kashmiri';
  static const profileLanguageKonkani = 'profile.language.konkani';
  static const profileLanguageMalayalam = 'profile.language.malayalam';
  static const profileLanguageMarathi = 'profile.language.marathi';
  static const profileLanguageOdia = 'profile.language.odia';
  static const profileLanguagePunjabi = 'profile.language.punjabi';
  static const profileLanguageTamil = 'profile.language.tamil';
  static const profileLanguageTelugu = 'profile.language.telugu';
  static const profileLanguageUrdu = 'profile.language.urdu';

  // Social / Posts
  static const socialCreatePostTitle = 'social.create_post_title';
  static const socialPostPlaceholder = 'social.post_placeholder';
  static const socialAddMedia = 'social.add_media';
  static const socialPostButton = 'social.post_button';
  static const socialPostSuccess = 'social.post_success';
  static const socialMediaError = 'social.media_error';
  static const socialAttachmentLimit = 'social.attachment_limit';
  static const socialPostEmpty = 'social.post_empty';
  static const socialNoTags = 'social.no_tags';
  static const socialMaxImagesSelected = 'social.max_images_selected';
  static const socialPostFailed = 'social.post_failed';
  static const socialDiscardTitle = 'social.discard_title';
  static const socialDiscardMessage = 'social.discard_message';
  static const socialDiscardConfirm = 'social.discard_confirm';
  static const socialDiscardCancel = 'social.discard_cancel';
  static const socialLoaderUploading = 'social.loader_uploading';
  static const socialLoaderPublishing = 'social.loader_publishing';
  static const socialLoaderProcessing = 'social.loader_processing';
  static const socialLoaderUploadingSingle = 'social.loader_uploading_single';
  static const socialLoaderUploadingMultiple =
      'social.loader_uploading_multiple';
  static const socialLoaderAlmostDone = 'social.loader_almost_done';
  static const socialVoiceRecorderTitle = 'social.voice_recorder.title';
  static const socialVoiceRecorderRecording = 'social.voice_recorder.recording';
  static const socialVoiceRecorderReady = 'social.voice_recorder.ready';
  static const socialVoiceRecorderPermission =
      'social.voice_recorder.permission';
  static const socialVoiceRecorderAttach = 'social.voice_recorder.attach';
  static const socialVoiceRecorderRetry = 'social.voice_recorder.retry';
  static const socialVoiceDurationShort = 'social.voice_recorder.too_short';
  static const socialVoiceDurationLong = 'social.voice_recorder.too_long';
  static const socialVoiceAttachmentTitle = 'social.voice_attachment.title';
  static const socialVoiceAttachmentLimit =
      'social.voice_attachment.max_reached';
  static const socialVoicePhotoConflict =
      'social.voice_attachment.photo_conflict';
  static const socialVoiceImageConflict =
      'social.voice_attachment.image_conflict';

  // Permissions
  static const permissionsMediaTitle = 'permissions.media_title';
  static const permissionsMediaMessage = 'permissions.media_message';
  static const permissionsCancel = 'permissions.cancel';
  static const permissionsAllow = 'permissions.allow';
  static const permissionsOpenSettings = 'permissions.open_settings';

  // Home
  static const homeActiveNow = 'home.active_now';
  static const homeVoiceParty = 'home.voice_party';
  static const homeFindFriends = 'home.find_friends';
  static const homeVoiceCall = 'home.voice_call';
  static const homeBlinkPick = 'home.blink_pick';
  static const homeVoiceTest = 'home.voice_test';
  static const homeVoiceMatch = 'home.voice_match';
  static const homePersonalityTest = 'home.personality_test';
  static const homeLiveRooms = 'home.live_rooms';
  static const homeErrorPrefix = 'home.error_prefix';
  static const homeRetry = 'home.retry';
  static const homeNoLiveRoomsAvailable = 'home.no_live_rooms_available';
  static const homeCheckBackLater = 'home.check_back_later';
  static const homeHostPrefix = 'home.host_prefix';
  static const homeLive = 'home.live';
  static const homeJoiningRoom = 'home.joining_room';
  static const homeFailedToJoinRoom = 'home.failed_to_join_room';
  static const homeErrorJoiningRoom = 'home.error_joining_room';
  static const homeOops = 'home.oops';
  static const homeNoActivePartyRoom = 'home.no_active_party_room';
  static const homeSearchHint = 'home.search_hint';
  static const homeNoSearchResults = 'home.no_search_results';

  // Home Social Tabs
  static const homeTabForYou = 'home.tab.for_you';
  static const homeTabNearbyMoment = 'home.tab.nearby_moment';
  static const homeTabNearby = 'home.tab.nearby';
  static const homeTabOnline = 'home.tab.online';
  static const homeTabFollowing = 'home.tab.following';
  static const homeTabNew = 'home.tab.new';
  static const homeTabFamily = 'home.tab.family';

  // Party
  static const partyTabRelated = 'party.tab.related';
  static const partyTabExplore = 'party.tab.explore';
  static const partyTabEvent = 'party.tab.event';
  static const partyTabDiscover = 'party.tab.discover';
  static const partyCreate = 'party.create';
  static const partyCancel = 'party.cancel';
  static const partyChat = 'party.chat';
  static const partyTalent = 'party.talent';
  static const partyVideo = 'party.video';
  static const partyChooseChatTopic = 'party.choose_chat_topic';
  static const partyFriend = 'party.friend';
  static const partyMusic = 'party.music';
  static const partyChooseRoomSkin = 'party.choose_room_skin';
  static const partyRandom = 'party.random';
  static const partyEnterRoomName = 'party.enter_room_name';
  static const partyCreateMyRoom = 'party.create_my_room';
  static const partyTabRecently = 'party.tab.recently';
  static const partyTabFollowing = 'party.tab.following';
  static const partyTabManaged = 'party.tab.managed';
  static const partyRanking = 'party.ranking';
  static const partyGame = 'party.game';
  static const partyFamily = 'party.family';
  static const partyRecommend = 'party.recommend';
  static const partyNew = 'party.new';
  static const partyBlindDate = 'party.blind_date';
  static const partyRecommendUserInRoom = 'party.recommend_user_in_room';

  // Family - Member Management Records
  static const familyRecordsTitle = 'family.records.title';
  static const familyRecordsNoRecords = 'family.records.no_records';
  static const familyRecordsLoadFailed = 'family.records.load_failed';
  static const familyRecordsActionRemove = 'family.records.action_remove';
  static const familyRecordsActionAppoint = 'family.records.action_appoint';
  static const familyRecordsActionMakes = 'family.records.action_makes';
  static const familyRecordsSuffixOutOfFamily =
      'family.records.suffix_out_of_family';
  static const familyRecordsSuffixAsManager =
      'family.records.suffix_as_manager';
  static const familyRecordsSuffixOrdinaryMember =
      'family.records.suffix_ordinary_member';
  static const familyRecordsUser = 'family.records.user';

  // Chat
  static const chatTabChats = 'chat.tab.chats';
  static const chatTabContacts = 'chat.tab.contacts';
  static const chatSearch = 'chat.search';
  static const chatVoiceParty = 'chat.voice_party';
  static const chatJumpBackIn = 'chat.jump_back_in';
  static const chatRewardAssistant = 'chat.reward_assistant';
  static const chatRewardsReceived = 'chat.rewards_received';
  static const chatEvent = 'chat.event';
  static const chatSpecialActivityLive = 'chat.special_activity_live';
  static const chatActivity = 'chat.activity';
  static const chatVoiceCard = 'chat.voice_card';
  static const chatVoiceDropReceived = 'chat.voice_drop_received';
  static const chatChatlist = 'chat.chatlist';
  static const chatOfficial = 'chat.official';
  static const chatAll = 'chat.all';
  static const chatUnread = 'chat.unread';
  static const chatPass = 'chat.pass';
  static const chatUnlockVipBenefits = 'chat.unlock_vip_benefits';
  static const chatFriends = 'chat.friends';
  static const chatFollowers = 'chat.followers';
  static const chatFollowing = 'chat.following';
  static const chatFamily = 'chat.family';
  static const chatTypeMessage = 'chat.type_message';
  static const chatMore = 'chat.more';
  static const chatDelete = 'chat.delete';
  static const chatRead = 'chat.read';

  // Start Up
  static const startUpAppSlogan = 'start_up.app_slogan';
  static const startUpUserMadeFriends = 'start_up.user_made_friends';
  static const startUpSigningIn = 'start_up.signing_in';
  static const startUpSignInWithGoogle = 'start_up.sign_in_with_google';
  static const startUpMoreWayToLogin = 'start_up.more_way_to_login';
  static const startUpContinueWithPhone = 'start_up.continue_with_phone';
  static const startUpAgreeTo = 'start_up.agree_to';
  static const startUpTermsOfUse = 'start_up.terms_of_use';
  static const startUpAnd = 'start_up.and';
  static const startUpPrivacyPolicy = 'start_up.privacy_policy';
  static const startUpPleaseAgreeToTerms = 'start_up.please_agree_to_terms';
  static const startUpSignInFailed = 'start_up.sign_in_failed';
  static const startUpFeedback = 'start_up.feedback';
  static const startUpMyFeedback = 'start_up.my_feedback';
  static const startUpSelectType = 'start_up.select_type';
  static const startUpCategoryUnderage = 'start_up.category.underage';
  static const startUpCategoryAppProblems = 'start_up.category.app_problems';
  static const startUpCategorySuggestion = 'start_up.category.suggestion';
  static const startUpCategoryHashtag = 'start_up.category.hashtag';
  static const startUpCategoryRecharge = 'start_up.category.recharge';
  static const startUpCategoryRoom = 'start_up.category.room';
  static const startUpCategoryLogin = 'start_up.category.login';
  static const startUpCategoryOthers = 'start_up.category.others';
  static const startUpDescription = 'start_up.description';
  static const startUpDescribeIssue = 'start_up.describe_issue';
  static const startUpScreenshot = 'start_up.screenshot';
  static const startUpOptional = 'start_up.optional';
  static const startUpScreenshotUploadComingSoon =
      'start_up.screenshot_upload_coming_soon';
  static const startUpContactEmail = 'start_up.contact_email';
  static const startUpSubmit = 'start_up.submit';
  static const startUpNoFeedbackYet = 'start_up.no_feedback_yet';
  static const startUpFeedbackWillAppearHere =
      'start_up.feedback_will_appear_here';

  // Auth - Login
  static const authWelcomeToApp = 'auth.welcome_to_app';
  static const authMeetFriends = 'auth.meet_friends';
  static const authOtherLoginWays = 'auth.other_login_ways';
  static const authSignInWithGoogle = 'auth.sign_in_with_google';
  static const authAccountInfoOnlyLogin = 'auth.account_info_only_login';
  static const authPhoneNumber = 'auth.phone_number';
  static const authOtpSentSuccessfully = 'auth.otp_sent_successfully';
  static const authFailedToSendOtp = 'auth.failed_to_send_otp';
  static const authErrorOccurred = 'auth.error_occurred';
  static const authInvalidPhoneFormat = 'auth.invalid_phone_format';

  // Auth - OTP Verification
  static const authPhoneConfirmation = 'auth.phone_confirmation';
  static const authVerificationCodeSent = 'auth.verification_code_sent';
  static const authResendAfter = 'auth.resend_after';
  static const authResendCode = 'auth.resend_code';
  static const authVerifying = 'auth.verifying';
  static const authVerify = 'auth.verify';
  static const authOtpResentSuccessfully = 'auth.otp_resent_successfully';
  static const authFailedToResendOtp = 'auth.failed_to_resend_otp';
  static const authVerificationFailed = 'auth.verification_failed';

  // Auth - Select Country
  static const authSelectCountry = 'auth.select_country';
  static const authSearch = 'auth.search';
  static const authNoMatchesFound = 'auth.no_matches_found';
  static const authDialCode = 'auth.dial_code';

  // Auth - Register Gender
  static const authYourGender = 'auth.your_gender';
  static const authPleaseTellAppGender = 'auth.please_tell_app_gender';
  static const authFemale = 'auth.female';
  static const authMale = 'auth.male';
  static const authGenderCannotChange = 'auth.gender_cannot_change';
  static const authCarefulSelectingGender = 'auth.careful_selecting_gender';
  static const authVoiceVerificationWarning = 'auth.voice_verification_warning';
  static const authBack = 'auth.back';
  static const authConfirm = 'auth.confirm';

  // Auth - Register Language
  static const authContentLanguage = 'auth.content_language';
  static const authChooseLanguageComfortable =
      'auth.choose_language_comfortable';
  static const authLanguageEnglish = 'auth.language.english';
  static const authLanguageHinglish = 'auth.language.hinglish';
  static const authLanguageMarathi = 'auth.language.marathi';
  static const authLanguageGujarati = 'auth.language.gujarati';
  static const authLanguageKannada = 'auth.language.kannada';

  // Auth - Register Nickname
  static const authEverybodyCallMe = 'auth.everybody_call_me';
  static const authPleaseEnterNickname = 'auth.please_enter_nickname';
  static const authLetsJoinInApp = 'auth.lets_join_in_app';

  // Auth - Register DOB
  static const authSelectBirthday = 'auth.select_birthday';
  static const authPleaseTellAppBirthday = 'auth.please_tell_app_birthday';
  static const authDay = 'auth.day';
  static const authMonth = 'auth.month';
  static const authYear = 'auth.year';

  // Auth - Register Avatar
  static const authSelectAvatar = 'auth.select_avatar';
  static const authLetEverybodyKnowInterests =
      'auth.let_everybody_know_interests';
  static const authInterestArt = 'auth.interest.art';
  static const authInterestBgmi = 'auth.interest.bgmi';
  static const authInterestBars = 'auth.interest.bars';
  static const authInterestBollywood = 'auth.interest.bollywood';
  static const authInterestCoffee = 'auth.interest.coffee';
  static const authInterestComedy = 'auth.interest.comedy';
  static const authInterestCooking = 'auth.interest.cooking';
  static const authInterestCricket = 'auth.interest.cricket';
  static const authInterestDancing = 'auth.interest.dancing';
  static const authInterestDevotional = 'auth.interest.devotional';
  static const authInterestFoodie = 'auth.interest.foodie';
  static const authInterestFootball = 'auth.interest.football';
  static const authInterestFreefire = 'auth.interest.freefire';
  static const authInterestGames = 'auth.interest.games';
  static const authInterestGoingOut = 'auth.interest.going_out';
  static const authInterestGym = 'auth.interest.gym';
  static const authInterestHistory = 'auth.interest.history';
  static const authInterestKpop = 'auth.interest.kpop';
  static const authInterestLudo = 'auth.interest.ludo';
  static const authInterestMakeup = 'auth.interest.makeup';

  static const voicePartyRules = 'voice_party.rules';
  static const voicePartyJoinRoomFirst = 'voice_party.join_room_first';
  static const voicePartyOnlyHostCanUpdateMaxUsers =
      'voice_party.only_host_can_update_max_users';
  static const voicePartyOnlyHostCanUpdateTheme =
      'voice_party.only_host_can_update_theme';
  static const voicePartyOnlyHostCanLockUnlock =
      'voice_party.only_host_can_lock_unlock';
  static const voicePartyOnlyHostCanMuteUnmute =
      'voice_party.only_host_can_mute_unmute';
  static const voicePartyOnlyHostCanRequestMic =
      'voice_party.only_host_can_request_mic';
  static const voicePartyErrorUpdatingMaxUsers =
      'voice_party.error_updating_max_users';
  static const voicePartyErrorUpdatingTheme =
      'voice_party.error_updating_theme';
  static const voicePartyErrorLockingPosition =
      'voice_party.error_locking_position';
  static const voicePartyFailedToSendMessage =
      'voice_party.failed_to_send_message';
  static const voicePartyRoomThemes = 'voice_party.room_themes';
  static const voicePartyFreeThemes = 'voice_party.free_themes';
  static const voicePartyPaidThemes = 'voice_party.paid_themes';
  static const voicePartyNoThemesAvailable = 'voice_party.no_themes_available';
  static const voicePartyThemeApplied = 'voice_party.theme_applied';
  static const voicePartyFailedToApplyTheme =
      'voice_party.failed_to_apply_theme';
  static const voicePartyRoomThemeChanged = 'voice_party.room_theme_changed';
  static const voicePartyDefaultTheme = 'voice_party.default_theme';
  static const voicePartyStore = 'voice_party.store';
  static const voicePartyLevel = 'voice_party.level';
}

// /// Translation keys constants class
// /// Follows the pattern of Label/Graphics classes for consistency
// /// Usage: TranslationKeys.authLogin.tr(ref) or loc.translate(TranslationKeys.authLogin)
// class TranslationKeys {
//   const TranslationKeys._();
//
//   // App
//   static const appTitle = 'app.title';
//   static const appLoading = 'app.loading';
//   static const appError = 'app.error';
//
//   // Auth
//   static const authLogin = 'auth.login';
//   static const authRegister = 'auth.register';
//   static const authWelcome = 'auth.welcome';
//   static const authWelcomeMessage = 'auth.welcome_message';
//   static const authSending = 'auth.sending';
//   static const authNext = 'auth.next';
//   static const authSkip = 'auth.skip';
//   static const authSendOtp = 'auth.send_otp';
//   static const authVerifyOtp = 'auth.verify_otp';
//   static const authResendOtp = 'auth.resend_otp';
//
//   // Registration Steps
//   static const regSelectLanguage = 'reg.select_language';
//   static const regSelectLanguageDescription = 'reg.select_language_description';
//   static const regSelectGender = 'reg.select_gender';
//   static const regSelectDateOfBirth = 'reg.select_date_of_birth';
//   static const regSelectAvatar = 'reg.select_avatar';
//   static const regEnterNickname = 'reg.enter_nickname';
//   static const regContentLanguage = 'reg.content_language';
//   static const regContentLanguageDescription = 'reg.content_language_description';
//
//   // Common
//   static const commonCancel = 'common.cancel';
//   static const commonDone = 'common.done';
//   static const commonSave = 'common.save';
//   static const commonDelete = 'common.delete';
//   static const commonEdit = 'common.edit';
//   static const commonBack = 'common.back';
//   static const commonNext = 'common.next';
//   static const commonContinue = 'common.continue';
//   static const commonOk = 'common.ok';
//   static const commonSkip = 'common.skip';
//
//   // Find Friends
//   static const findMatchFinding = 'find_match.finding';
//   static const findMatchSuccessfully = 'find_match.successfully';
//   static const findMatchPercentage = 'find_match.percentage';
//
//   // Settings
//   static const settingsTitle = 'settings.title';
//   static const settingsAccount = 'settings.account';
//   static const settingsMatchSwitch = 'settings.match_switch';
//   static const settingsMatchSwitchHint = 'settings.match_switch_hint';
//   static const settingsPrivacy = 'settings.privacy';
//   static const settingsPrivacyOptionsTitle = 'settings.privacy_options_title';
//   static const settingsNotifications = 'settings.notifications';
//   static const settingsPushNotification = 'settings.push_notification';
//   static const settingsNotificationUpdated = 'settings.notification_updated';
//   static const settingsMessageNotification = 'settings.message_notification';
//   static const settingsMessageNotificationHint =
//       'settings.message_notification_hint';
//   static const settingsBlockedList = 'settings.blocked_list';
//   static const settingsSystemLanguage = 'settings.system_language';
//   static const settingsContentLanguage = 'settings.content_language';
//   static const settingsContentLanguageHint = 'settings.content_language_hint';
//   static const settingsContentLanguageUpdated =
//       'settings.content_language_updated';
//   static const settingsShareApp = 'settings.share_app';
//   static const settingsCheckForUpdate = 'settings.check_for_update';
//   static const settingsHelpFeedback = 'settings.help_feedback';
//   static const settingsPrivacyPolicy = 'settings.privacy_policy';
//   static const settingsTermsConditions = 'settings.terms_conditions';
//   static const settingsAboutUs = 'settings.about_us';
//   static const settingsClearCache = 'settings.clear_cache';
//   static const settingsClearChatCache = 'settings.clear_chat_cache';
//   static const settingsLogOut = 'settings.log_out';
//   static const settingsDeleteAccount = 'settings.delete_account';
//   static const settingsLogOutQuestion = 'settings.log_out_question';
//   static const settingsLogOutMessage = 'settings.log_out_message';
//   static const settingsSelectPreferredLanguage = 'settings.select_preferred_language';
//   static const settingsPreventFollowingRoom =
//       'settings.prevent_following_room';
//   static const settingsPreventFollowingRoomHint =
//       'settings.prevent_following_room_hint';
//   static const settingsWhoCanChatToMe = 'settings.who_can_chat_to_me';
//   static const settingsWhoUpdated = 'settings.who_can_chat_updated';
//   static const settingsWhoOptionEvery = 'settings.who_can_chat.every';
//   static const settingsWhoOptionFollowers = 'settings.who_can_chat.followers';
//   static const settingsWhoOptionNone = 'settings.who_can_chat.none';
//   static const settingsMysteriousVisitor = 'settings.mysterious_visitor';
//   static const settingsMysteriousVisitorHint =
//       'settings.mysterious_visitor_hint';
//   static const settingsPrivacyUpdated = 'settings.privacy_updated';
//   static const settingsPushAll = 'settings.push.all';
//   static const settingsPushMessagesMoments =
//       'settings.push.messages_moments';
//   static const settingsPushMessagesOnly = 'settings.push.messages_only';
//   static const settingsPushNone = 'settings.push.none';
//
//   // Bottom Navigation
//   static const bottomNavHome = 'bottom_nav.home';
//   static const bottomNavParty = 'bottom_nav.party';
//   static const bottomNavChats = 'bottom_nav.chats';
//   static const bottomNavProfile = 'bottom_nav.profile';
//
//   // Profile
//   static const profileTitle = 'profile.title';
//   static const profileAccount = 'profile.account';
//   static const profileEditProfile = 'profile.edit_profile';
//   static const profileAboutMe = 'profile.about_me';
//   static const profileWriteBioIntro = 'profile.write_bio_intro';
//   static const profileBioPlaceholder = 'profile.bio_placeholder';
//   static const profileBioMaxLength = 'profile.bio_max_length';
//   static const profileOccupationTitle = 'profile.occupation_title';
//   static const profileOccupationSubtitle = 'profile.occupation_subtitle';
//   static const profileOccupationSuccess = 'profile.occupation_success';
//   static const profileAddOccupation = 'profile.add_occupation';
//   static const profileSchoolTitle = 'profile.school_title';
//   static const profileSchoolSubtitle = 'profile.school_subtitle';
//   static const profileSchoolSearchHint = 'profile.school_search_hint';
//   static const profileSchoolSuccess = 'profile.school_success';
//   static const profileSchoolEmpty = 'profile.school_empty';
//   static const profileName = 'profile.name';
//   static const profileGender = 'profile.gender';
//   static const profileBirthday = 'profile.birthday';
//   static const profileAge = 'profile.age';
//   static const profileInterests = 'profile.interests';
//   static const profileOccupation = 'profile.occupation';
//   static const profileSchool = 'profile.school';
//   static const profileSpokenLanguages = 'profile.spoken_languages';
//   static const profileQuestions = 'profile.questions';
//   static const profileMoments = 'profile.moments';
//   static const profilePosts = 'profile.posts';
//   static const profileTab = 'profile.tab';
//   static const profileHonor = 'profile.honor';
//   static const profileGifts = 'profile.gifts';
//   static const profileLevel = 'profile.level';
//   static const profileExperience = 'profile.experience';
//   static const profileFollowers = 'profile.followers';
//   static const profileFollowing = 'profile.following';
//   static const profileFriends = 'profile.friends';
//   static const profileVisitors = 'profile.visitors';
//   static const profileMenuTitle = 'profile.menu_title';
//   static const profileCoins = 'profile.coins';
//   static const profileDiamonds = 'profile.diamonds';
//   static const profileLoveZone = 'profile.love_zone';
//   static const profileEdit = 'profile.edit';
//   static const profileSave = 'profile.save';
//   static const profileCancel = 'profile.cancel';
//   static const profileDone = 'profile.done';
//   static const profileNext = 'profile.next';
//   static const profileBack = 'profile.back';
//   static const profileSkip = 'profile.skip';
//   static const profileContinue = 'profile.continue';
//   static const profileFinish = 'profile.finish';
//   static const profileLoading = 'profile.loading';
//   static const profileError = 'profile.error';
//   static const profileSuccess = 'profile.success';
//   static const profileFailed = 'profile.failed';
//   static const profileRetry = 'profile.retry';
//   static const profileReload = 'profile.reload';
//   static const profileNoData = 'profile.no_data';
//   static const profileNoInternet = 'profile.no_internet';
//   static const profileOffline = 'profile.offline';
//   static const profileOnline = 'profile.online';
//
//   // Profile UI Texts
//   static const profileWelcomeUser = 'profile.welcome_user';
//   static const profileWelcomeUserPlaceholder = 'profile.welcome_user_placeholder';
//   static const profileHonorComingSoon = 'profile.honor_coming_soon';
//   static const profileGiftComingSoon = 'profile.gift_coming_soon';
//   static const profileCloseFriends = 'profile.close_friends';
//   static const profileCloseFriendsCount = 'profile.close_friends_count';
//   static const profileNoBestieYet = 'profile.no_bestie_yet';
//   static const profileUserIdLabel = 'profile.user_id_label';
//   static const profileUserIdPlaceholder = 'profile.user_id_placeholder';
//   static const profileLevelLabel = 'profile.level_label';
//   static const profileCharisma = 'profile.charisma';
//   static const profileContribution = 'profile.contribution';
//   static const profileAddVoice = 'profile.add_voice';
//
//   // Followers/Following Screen
//   static const profileNoFriendsYet = 'profile.no_friends_yet';
//   static const profileNoFollowersYet = 'profile.no_followers_yet';
//   static const profileNotFollowingAnyoneYet = 'profile.not_following_anyone_yet';
//   static const profileNoVisitorsYet = 'profile.no_visitors_yet';
//   static const profileFriendsWillAppearHere = 'profile.friends_will_appear_here';
//   static const profileFollowersWillAppearHere = 'profile.followers_will_appear_here';
//   static const profileFollowingWillAppearHere = 'profile.following_will_appear_here';
//   static const profileVisitorsWillAppearHere = 'profile.visitors_will_appear_here';
//
//   // Moments/Posts
//   static const profileSignInToSeeMoments = 'profile.sign_in_to_see_moments';
//   static const profileNoMomentsYet = 'profile.no_moments_yet';
//   static const profileNoMomentsDescription = 'profile.no_moments_description';
//
//   // Profile Info
//   static const profileInfoName = 'profile.profile_info_name';
//   static const profileInfoGender = 'profile.profile_info_gender';
//   static const profileInfoAge = 'profile.profile_info_age';
//   static const profileInfoDateOfBirth = 'profile.profile_info_date_of_birth';
//   static const profileInfoPhone = 'profile.profile_info_phone';
//   static const profileInfoEmail = 'profile.profile_info_email';
//   static const profileInfoInterests = 'profile.profile_info_interests';
//   static const profileInfoEducation = 'profile.profile_info_education';
//   static const profileInfoSpokenLanguage = 'profile.profile_info_spoken_language';
//   static const profileErrorLoadingProfile = 'profile.error_loading_profile';
//   static const profileNoProfileData = 'profile.no_profile_data';
//
//   // Profile Menu Items
//   static const profileMenuRewards = 'profile.menu.rewards';
//   static const profileMenuTasks = 'profile.menu.tasks';
//   static const profileMenuStore = 'profile.menu.store';
//   static const profileMenuRelationship = 'profile.menu.relationship';
//   static const profileMenuPremium = 'profile.menu.premium';
//   static const profileMenuVip = 'profile.menu.vip';
//   static const profileMenuWallet = 'profile.menu.wallet';
//   static const profileMenuMonthlyCard = 'profile.menu.monthly_card';
//   static const profileMenuGloryStar = 'profile.menu.glory_star';
//   static const profileMenuCoupon = 'profile.menu.coupon';
//   static const profileMenuHonorLevel = 'profile.menu.honor_level';
//   static const profileMenuFamily = 'profile.menu.family';
//   static const profileMenuMatchmaker = 'profile.menu.matchmaker';
//   static const profileMenuBackpack = 'profile.menu.backpack';
//   static const profileMenuAchatPass = 'profile.menu.achat_pass';
//   static const profileMenuRoomPremium = 'profile.menu.room_premium';
//   static const profileMenuLevel = 'profile.menu.level';
//   static const profileMenuInstagram = 'profile.menu.instagram';
//   static const profileMenuShare = 'profile.menu.share';
//   static const profileMenuHelp = 'profile.menu.help';
//   static const profileMenuRoomBadge = 'profile.menu.room_badge';
//   static const profileMenuBadge = 'profile.menu.badge';
//   static const profileMenuRoomTitle = 'profile.menu.room_title';
//   static const profileMenuFeedback = 'profile.menu.feedback';
//   static const profileMenuSettings = 'profile.menu.settings';
//   static const profileMenuLogout = 'profile.menu.logout';
//
//   // // Profile Edit Fields
//   // static const profileEditName = 'profile.edit.name';
//   // static const profileEditGender = 'profile.edit.gender';
//   // static const profileEditBirthday = 'profile.edit.birthday';
//   // static const profileEditLanguage = 'profile.edit.language';
//   // static const profileEditInterests = 'profile.edit.interests';
//   // static const profileEditEducation = 'profile.edit.education';
//   // static const profileEditOccupation = 'profile.edit.occupation';
//   // static const profileEditSchool = 'profile.edit.school';
//   // static const profileEditSpokenLanguages = 'profile.edit.spoken_languages';
//   // static const profileEditAboutMe = 'profile.edit.about_me';
//   // static const profileEditAvatar = 'profile.edit.avatar';
//   // static const profileEditCover = 'profile.edit.cover';
//
//   // Profile Education Levels
//   static const profileEducationHighSchool = 'profile.education.high_school';
//   static const profileEducationCollege = 'profile.education.college';
//   static const profileEducationDegree = 'profile.education.degree';
//   static const profileEducationPostGraduation = 'profile.education.post_graduation';
//   static const profileEducationPhd = 'profile.education.phd';
//
//   // Profile Languages
//   static const profileLanguageAssamese = 'profile.language.assamese';
//   static const profileLanguageBengali = 'profile.language.bengali';
//   static const profileLanguageBodo = 'profile.language.bodo';
//   static const profileLanguageDogri = 'profile.language.dogri';
//   static const profileLanguageEnglish = 'profile.language.english';
//   static const profileLanguageGujarati = 'profile.language.gujarati';
//   static const profileLanguageHindi = 'profile.language.hindi';
//   static const profileLanguageKannada = 'profile.language.kannada';
//   static const profileLanguageKashmiri = 'profile.language.kashmiri';
//   static const profileLanguageKonkani = 'profile.language.konkani';
//   static const profileLanguageMalayalam = 'profile.language.malayalam';
//   static const profileLanguageMarathi = 'profile.language.marathi';
//   static const profileLanguageOdia = 'profile.language.odia';
//   static const profileLanguagePunjabi = 'profile.language.punjabi';
//   static const profileLanguageTamil = 'profile.language.tamil';
//   static const profileLanguageTelugu = 'profile.language.telugu';
//   static const profileLanguageUrdu = 'profile.language.urdu';
//
//   // Social / Posts
//   static const socialCreatePostTitle = 'social.create_post_title';
//   static const socialPostPlaceholder = 'social.post_placeholder';
//   static const socialAddMedia = 'social.add_media';
//   static const socialPostButton = 'social.post_button';
//   static const socialPostSuccess = 'social.post_success';
//   static const socialMediaError = 'social.media_error';
//   static const socialAttachmentLimit = 'social.attachment_limit';
//   static const socialPostEmpty = 'social.post_empty';
//   static const socialNoTags = 'social.no_tags';
//   static const socialMaxImagesSelected = 'social.max_images_selected';
//   static const socialPostFailed = 'social.post_failed';
//   static const socialDiscardTitle = 'social.discard_title';
//   static const socialDiscardMessage = 'social.discard_message';
//   static const socialDiscardConfirm = 'social.discard_confirm';
//   static const socialDiscardCancel = 'social.discard_cancel';
//   static const socialLoaderUploading = 'social.loader_uploading';
//   static const socialLoaderPublishing = 'social.loader_publishing';
//   static const socialLoaderProcessing = 'social.loader_processing';
//   static const socialLoaderUploadingSingle = 'social.loader_uploading_single';
//   static const socialLoaderUploadingMultiple = 'social.loader_uploading_multiple';
//   static const socialLoaderAlmostDone = 'social.loader_almost_done';
//   static const socialVoiceRecorderTitle = 'social.voice_recorder.title';
//   static const socialVoiceRecorderRecording = 'social.voice_recorder.recording';
//   static const socialVoiceRecorderReady = 'social.voice_recorder.ready';
//   static const socialVoiceRecorderPermission =
//       'social.voice_recorder.permission';
//   static const socialVoiceRecorderAttach = 'social.voice_recorder.attach';
//   static const socialVoiceRecorderRetry = 'social.voice_recorder.retry';
//   static const socialVoiceDurationShort = 'social.voice_recorder.too_short';
//   static const socialVoiceDurationLong = 'social.voice_recorder.too_long';
//   static const socialVoiceAttachmentTitle = 'social.voice_attachment.title';
//   static const socialVoiceAttachmentLimit =
//       'social.voice_attachment.max_reached';
//   static const socialVoicePhotoConflict =
//       'social.voice_attachment.photo_conflict';
//   static const socialVoiceImageConflict =
//       'social.voice_attachment.image_conflict';
//
//   // Permissions
//   static const permissionsMediaTitle = 'permissions.media_title';
//   static const permissionsMediaMessage = 'permissions.media_message';
//   static const permissionsCancel = 'permissions.cancel';
//   static const permissionsAllow = 'permissions.allow';
//   static const permissionsOpenSettings = 'permissions.open_settings';
//
//   // Home
//   static const homeActiveNow = 'home.active_now';
//   static const homeVoiceParty = 'home.voice_party';
//   static const homeFindFriends = 'home.find_friends';
//   static const homeVoiceCall = 'home.voice_call';
//   static const homeBlinkPick = 'home.blink_pick';
//   static const homeVoiceTest = 'home.voice_test';
//   static const homeVoiceMatch = 'home.voice_match';
//   static const homePersonalityTest = 'home.personality_test';
//   static const homeLiveRooms = 'home.live_rooms';
//   static const homeErrorPrefix = 'home.error_prefix';
//   static const homeRetry = 'home.retry';
//   static const homeNoLiveRoomsAvailable = 'home.no_live_rooms_available';
//   static const homeCheckBackLater = 'home.check_back_later';
//   static const homeHostPrefix = 'home.host_prefix';
//   static const homeLive = 'home.live';
//   static const homeJoiningRoom = 'home.joining_room';
//   static const homeFailedToJoinRoom = 'home.failed_to_join_room';
//   static const homeErrorJoiningRoom = 'home.error_joining_room';
//   static const homeOops = 'home.oops';
//   static const homeNoActivePartyRoom = 'home.no_active_party_room';
//   static const homeSearchHint = 'home.search_hint';
//   static const homeNoSearchResults = 'home.no_search_results';
//
//   // Home Social Tabs
//   static const homeTabForYou = 'home.tab.for_you';
//   static const homeTabNearbyMoment = 'home.tab.nearby_moment';
//   static const homeTabNearby = 'home.tab.nearby';
//   static const homeTabOnline = 'home.tab.online';
//   static const homeTabFollowing = 'home.tab.following';
//   static const homeTabNew = 'home.tab.new';
//   static const homeTabFamily = 'home.tab.family';
//
//   // Party
//   static const partyTabRelated = 'party.tab.related';
//   static const partyTabExplore = 'party.tab.explore';
//   static const partyTabEvent = 'party.tab.event';
//   static const partyTabDiscover = 'party.tab.discover';
//   static const partyCreate = 'party.create';
//   static const partyCancel = 'party.cancel';
//   static const partyChat = 'party.chat';
//   static const partyTalent = 'party.talent';
//   static const partyVideo = 'party.video';
//   static const partyChooseChatTopic = 'party.choose_chat_topic';
//   static const partyFriend = 'party.friend';
//   static const partyMusic = 'party.music';
//   static const partyChooseRoomSkin = 'party.choose_room_skin';
//   static const partyRandom = 'party.random';
//   static const partyEnterRoomName = 'party.enter_room_name';
//   static const partyCreateMyRoom = 'party.create_my_room';
//   static const partyTabRecently = 'party.tab.recently';
//   static const partyTabFollowing = 'party.tab.following';
//   static const partyTabManaged = 'party.tab.managed';
//   static const partyRanking = 'party.ranking';
//   static const partyGame = 'party.game';
//   static const partyFamily = 'party.family';
//   static const partyRecommend = 'party.recommend';
//   static const partyNew = 'party.new';
//   static const partyBlindDate = 'party.blind_date';
//   static const partyRecommendUserInRoom = 'party.recommend_user_in_room';
//
//   // Chat
//   static const chatTabChats = 'chat.tab.chats';
//   static const chatTabContacts = 'chat.tab.contacts';
//   static const chatSearch = 'chat.search';
//   static const chatVoiceParty = 'chat.voice_party';
//   static const chatJumpBackIn = 'chat.jump_back_in';
//   static const chatRewardAssistant = 'chat.reward_assistant';
//   static const chatRewardsReceived = 'chat.rewards_received';
//   static const chatEvent = 'chat.event';
//   static const chatSpecialActivityLive = 'chat.special_activity_live';
//   static const chatActivity = 'chat.activity';
//   static const chatVoiceCard = 'chat.voice_card';
//   static const chatVoiceDropReceived = 'chat.voice_drop_received';
//   static const chatChatlist = 'chat.chatlist';
//   static const chatOfficial = 'chat.official';
//   static const chatAll = 'chat.all';
//   static const chatUnread = 'chat.unread';
//   static const chatPass = 'chat.pass';
//   static const chatUnlockVipBenefits = 'chat.unlock_vip_benefits';
//   static const chatFriends = 'chat.friends';
//   static const chatFollowers = 'chat.followers';
//   static const chatFollowing = 'chat.following';
//   static const chatFamily = 'chat.family';
//   static const chatTypeMessage = 'chat.type_message';
//   static const chatMore = 'chat.more';
//   static const chatDelete = 'chat.delete';
//   static const chatRead = 'chat.read';
//
//   // Start Up
//   static const startUpAppSlogan = 'start_up.app_slogan';
//   static const startUpUserMadeFriends = 'start_up.user_made_friends';
//   static const startUpSigningIn = 'start_up.signing_in';
//   static const startUpSignInWithGoogle = 'start_up.sign_in_with_google';
//   static const startUpMoreWayToLogin = 'start_up.more_way_to_login';
//   static const startUpContinueWithPhone = 'start_up.continue_with_phone';
//   static const startUpAgreeTo = 'start_up.agree_to';
//   static const startUpTermsOfUse = 'start_up.terms_of_use';
//   static const startUpAnd = 'start_up.and';
//   static const startUpPrivacyPolicy = 'start_up.privacy_policy';
//   static const startUpPleaseAgreeToTerms = 'start_up.please_agree_to_terms';
//   static const startUpSignInFailed = 'start_up.sign_in_failed';
//   static const startUpFeedback = 'start_up.feedback';
//   static const startUpMyFeedback = 'start_up.my_feedback';
//   static const startUpSelectType = 'start_up.select_type';
//   static const startUpCategoryUnderage = 'start_up.category.underage';
//   static const startUpCategoryAppProblems = 'start_up.category.app_problems';
//   static const startUpCategorySuggestion = 'start_up.category.suggestion';
//   static const startUpCategoryHashtag = 'start_up.category.hashtag';
//   static const startUpCategoryRecharge = 'start_up.category.recharge';
//   static const startUpCategoryRoom = 'start_up.category.room';
//   static const startUpCategoryLogin = 'start_up.category.login';
//   static const startUpCategoryOthers = 'start_up.category.others';
//   static const startUpDescription = 'start_up.description';
//   static const startUpDescribeIssue = 'start_up.describe_issue';
//   static const startUpScreenshot = 'start_up.screenshot';
//   static const startUpOptional = 'start_up.optional';
//   static const startUpScreenshotUploadComingSoon = 'start_up.screenshot_upload_coming_soon';
//   static const startUpContactEmail = 'start_up.contact_email';
//   static const startUpSubmit = 'start_up.submit';
//   static const startUpNoFeedbackYet = 'start_up.no_feedback_yet';
//   static const startUpFeedbackWillAppearHere = 'start_up.feedback_will_appear_here';
//
//   // Auth - Login
//   static const authWelcomeToApp = 'auth.welcome_to_app';
//   static const authMeetFriends = 'auth.meet_friends';
//   static const authOtherLoginWays = 'auth.other_login_ways';
//   static const authSignInWithGoogle = 'auth.sign_in_with_google';
//   static const authAccountInfoOnlyLogin = 'auth.account_info_only_login';
//   static const authPhoneNumber = 'auth.phone_number';
//   static const authOtpSentSuccessfully = 'auth.otp_sent_successfully';
//   static const authFailedToSendOtp = 'auth.failed_to_send_otp';
//   static const authErrorOccurred = 'auth.error_occurred';
//   static const authInvalidPhoneFormat = 'auth.invalid_phone_format';
//
//   // Auth - OTP Verification
//   static const authPhoneConfirmation = 'auth.phone_confirmation';
//   static const authVerificationCodeSent = 'auth.verification_code_sent';
//   static const authResendAfter = 'auth.resend_after';
//   static const authResendCode = 'auth.resend_code';
//   static const authVerifying = 'auth.verifying';
//   static const authVerify = 'auth.verify';
//   static const authOtpResentSuccessfully = 'auth.otp_resent_successfully';
//   static const authFailedToResendOtp = 'auth.failed_to_resend_otp';
//   static const authVerificationFailed = 'auth.verification_failed';
//
//   // Auth - Select Country
//   static const authSelectCountry = 'auth.select_country';
//   static const authSearch = 'auth.search';
//   static const authNoMatchesFound = 'auth.no_matches_found';
//   static const authDialCode = 'auth.dial_code';
//
//   // Auth - Register Gender
//   static const authYourGender = 'auth.your_gender';
//   static const authPleaseTellAppGender = 'auth.please_tell_app_gender';
//   static const authFemale = 'auth.female';
//   static const authMale = 'auth.male';
//   static const authGenderCannotChange = 'auth.gender_cannot_change';
//   static const authCarefulSelectingGender = 'auth.careful_selecting_gender';
//   static const authVoiceVerificationWarning = 'auth.voice_verification_warning';
//   static const authBack = 'auth.back';
//   static const authConfirm = 'auth.confirm';
//
//   // Auth - Register Language
//   static const authContentLanguage = 'auth.content_language';
//   static const authChooseLanguageComfortable = 'auth.choose_language_comfortable';
//   static const authLanguageEnglish = 'auth.language.english';
//   static const authLanguageHinglish = 'auth.language.hinglish';
//   static const authLanguageMarathi = 'auth.language.marathi';
//   static const authLanguageGujarati = 'auth.language.gujarati';
//   static const authLanguageKannada = 'auth.language.kannada';
//
//   // Auth - Register Nickname
//   static const authEverybodyCallMe = 'auth.everybody_call_me';
//   static const authPleaseEnterNickname = 'auth.please_enter_nickname';
//   static const authLetsJoinInApp = 'auth.lets_join_in_app';
//
//   // Auth - Register DOB
//   static const authSelectBirthday = 'auth.select_birthday';
//   static const authPleaseTellAppBirthday = 'auth.please_tell_app_birthday';
//   static const authDay = 'auth.day';
//   static const authMonth = 'auth.month';
//   static const authYear = 'auth.year';
//
//   // Auth - Register Avatar
//   static const authSelectAvatar = 'auth.select_avatar';
//   static const authLetEverybodyKnowInterests = 'auth.let_everybody_know_interests';
//   static const authInterestArt = 'auth.interest.art';
//   static const authInterestBgmi = 'auth.interest.bgmi';
//   static const authInterestBars = 'auth.interest.bars';
//   static const authInterestBollywood = 'auth.interest.bollywood';
//   static const authInterestCoffee = 'auth.interest.coffee';
//   static const authInterestComedy = 'auth.interest.comedy';
//   static const authInterestCooking = 'auth.interest.cooking';
//   static const authInterestCricket = 'auth.interest.cricket';
//   static const authInterestDancing = 'auth.interest.dancing';
//   static const authInterestDevotional = 'auth.interest.devotional';
//   static const authInterestFoodie = 'auth.interest.foodie';
//   static const authInterestFootball = 'auth.interest.football';
//   static const authInterestFreefire = 'auth.interest.freefire';
//   static const authInterestGames = 'auth.interest.games';
//   static const authInterestGoingOut = 'auth.interest.going_out';
//   static const authInterestGym = 'auth.interest.gym';
//   static const authInterestHistory = 'auth.interest.history';
//   static const authInterestKpop = 'auth.interest.kpop';
//   static const authInterestLudo = 'auth.interest.ludo';
//   static const authInterestMakeup = 'auth.interest.makeup';
//
//   // Voice Party
//   static const voicePartyRules = 'voice_party.rules';
//   static const voicePartyJoinRoomFirst = 'voice_party.join_room_first';
//   static const voicePartyOnlyHostCanUpdateMaxUsers = 'voice_party.only_host_can_update_max_users';
//   static const voicePartyOnlyHostCanUpdateTheme = 'voice_party.only_host_can_update_theme';
//   static const voicePartyOnlyHostCanLockUnlock = 'voice_party.only_host_can_lock_unlock';
//   static const voicePartyOnlyHostCanMuteUnmute = 'voice_party.only_host_can_mute_unmute';
//   static const voicePartyOnlyHostCanRequestMic = 'voice_party.only_host_can_request_mic';
//   static const voicePartyErrorUpdatingMaxUsers = 'voice_party.error_updating_max_users';
//   static const voicePartyErrorUpdatingTheme = 'voice_party.error_updating_theme';
//   static const voicePartyErrorLockingPosition = 'voice_party.error_locking_position';
//   static const voicePartyFailedToSendMessage = 'voice_party.failed_to_send_message';
//   static const voicePartyRoomThemes = 'voice_party.room_themes';
//   static const voicePartyFreeThemes = 'voice_party.free_themes';
//   static const voicePartyPaidThemes = 'voice_party.paid_themes';
//   static const voicePartyNoThemesAvailable = 'voice_party.no_themes_available';
//   static const voicePartyThemeApplied = 'voice_party.theme_applied';
//   static const voicePartyFailedToApplyTheme = 'voice_party.failed_to_apply_theme';
//   static const voicePartyRoomThemeChanged = 'voice_party.room_theme_changed';
//   static const voicePartyDefaultTheme = 'voice_party.default_theme';
//   static const voicePartyStore = 'voice_party.store';
//   static const voicePartyLevel = 'voice_party.level';
// }

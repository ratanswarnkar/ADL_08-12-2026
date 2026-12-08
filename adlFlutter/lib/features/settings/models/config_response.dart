import 'package:grandMastii/core/api/models/eComConfig.dart';
import 'package:grandMastii/features/settings/models/vip_description.dart';
import 'package:grandMastii/features/settings/models/vip_level.dart';
import 'package:grandMastii/features/settings/models/vip_level_identification_model.dart';
import 'package:grandMastii/features/settings/models/vip_level_privileges.dart';

import '../../room_gifts/models/room_gift.dart';
import '../../room_gifts/models/room_gift_category.dart';
import '../../room_gifts/models/room_gift_subcategory.dart';
import 'app_config.dart';
import 'diamond_package.dart';
import 'gift_combo.dart';
import 'interest.dart';
import 'occupation.dart';
import 'education.dart';
import 'language.dart';
import 'avatar.dart';
import 'config_country.dart';
import 'profile_question.dart';
import 'university.dart';
import 'tag.dart';
import 'room_type.dart';
import 'room_theme.dart';
import 'splash_img.dart';
import 'voice_text.dart';
import 'profile_background.dart';
import 'call_connected_requirement.dart';
import 'personality_test.dart';
import 'voice_test_question.dart';
import 'voice_test_question_option.dart';
import 'home_banner.dart';
import 'gift_category.dart';
import 'gift_subcategory.dart';
import 'gift.dart';

import 'gold_package.dart';
import 'payment_type.dart';
import 'pk_config.dart';
import '../../family/models/family_task.dart';

class ConfigResponse {
  final bool success;
  final List<AppConfig> appConfig;
  final List<Interest> interests;
  final List<Occupation> occupations;
  final List<Education> education;
  final List<Language> languages;
  final List<Avatar> avatars;
  final List<Avatar> femaleAvatars;
  final List<ConfigCountry> country;
  final List<ProfileQuestion> profileQuestion;
  final List<University> universities;
  final List<Tag> tags;
  final List<RoomType> roomTypes;
  final List<RoomTheme> roomThemes;
  final List<SplashImg> splashImg;
  final List<VoiceText> voiceTexts;
  final List<ProfileBackground> profileBackground;
  final List<CallConnectedRequirement> callConnectedRequirement;
  final List<PersonalityTest> personalityTests;
  final List<VoiceTestQuestion> voiceTestQuestions;
  final List<HomeBanner> homeBanner;
  final List<GiftCategory> giftCategories;
  final List<GiftSubcategory> giftSubcategories;
  final List<Gift> gifts;
  final List<RoomGiftCategory> roomGiftCategories;
  final List<RoomGiftSubcategory> roomGiftSubcategories;
  final List<RoomGift> roomGifts;
  final List<GoldPackage> goldPackages;
  final List<DiamondPackage> diamondPackages;
  final List<GiftCombo> giftCombos;
  final PkConfig pkConfig;
  final Map<String, List<VipDescription>> infoDescriptions;
  final List<VIPLevelsModel> vipLevels;
  final List<VIPLevelIdentificationModel> vipLevelIdentifications;
  final List<VIPLevelPrivileges> vipLevelPrivileges;
  final List<PaymentType> paymentTypes;

  /// Family tasks configuration (from API: familyTask)
  final List<FamilyTask> familyTasks;

  // ECommerce
  final List<EComConfig> eComConfig;

  ConfigResponse({
    required this.success,
    required this.appConfig,
    required this.interests,
    required this.occupations,
    required this.education,
    required this.languages,
    required this.avatars,
    required this.femaleAvatars,
    required this.country,
    required this.profileQuestion,
    required this.universities,
    required this.tags,
    required this.roomTypes,
    required this.roomThemes,
    required this.splashImg,
    required this.voiceTexts,
    required this.profileBackground,
    required this.callConnectedRequirement,
    required this.personalityTests,
    required this.voiceTestQuestions,
    required this.homeBanner,
    required this.giftCategories,
    required this.giftSubcategories,
    required this.gifts,
    required this.roomGiftCategories,
    required this.roomGiftSubcategories,
    required this.roomGifts,
    required this.goldPackages,
    required this.diamondPackages,
    required this.giftCombos,
    required this.infoDescriptions,
    required this.vipLevels,
    required this.vipLevelIdentifications,
    required this.vipLevelPrivileges,
    required this.paymentTypes,
    required this.familyTasks,

    // Ecommerce
    required this.eComConfig,
    PkConfig? pkConfig,
  }) : pkConfig = pkConfig ?? PkConfig.defaultConfig;

  factory ConfigResponse.fromJson(Map<String, dynamic> json) {
    try {
      final parsedUniversities =
          (json['university'] as List<dynamic>?)
              ?.map((e) => University.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [];

      return ConfigResponse(
        success: json['success'] as bool? ?? false,
        appConfig:
            (json['app_config'] as List<dynamic>?)
                ?.map((e) => AppConfig.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        interests:
            (json['interests'] as List<dynamic>?)
                ?.map((e) => Interest.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        occupations:
            (json['occupations'] as List<dynamic>?)
                ?.map((e) => Occupation.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        education:
            (json['education'] as List<dynamic>?)
                ?.map((e) => Education.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        languages:
            (json['languages'] as List<dynamic>?)
                ?.map((e) => Language.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        avatars:
            (json['avatars'] as List<dynamic>?)
                ?.map((e) => Avatar.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        femaleAvatars:
            (json['femaleAvatars'] as List<dynamic>?)
                ?.map((e) => Avatar.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        country:
            (json['country'] as List<dynamic>?)
                ?.map((e) => ConfigCountry.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        profileQuestion:
            (json['profileQuestion'] as List<dynamic>?)
                ?.map(
                  (e) => ProfileQuestion.fromJson(e as Map<String, dynamic>),
                )
                .toList() ??
            [],
        universities: parsedUniversities.isEmpty
            ? University.defaultSeed()
            : parsedUniversities,
        tags:
            (json['tags'] as List<dynamic>?)
                ?.map((e) => Tag.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        roomTypes: _parseRoomTypes(json),
        roomThemes: _parseRoomThemes(json),
        splashImg:
            (json['splashImg'] as List<dynamic>?)
                ?.map((e) => SplashImg.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        voiceTexts:
            (json['voiceTexts'] as List<dynamic>?)
                ?.map((e) => VoiceText.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        profileBackground:
            (json['profileBackground'] as List<dynamic>?)
                ?.map(
                  (e) => ProfileBackground.fromJson(e as Map<String, dynamic>),
                )
                .toList() ??
            [],
        callConnectedRequirement:
            (json['callConnectedRequirement'] as List<dynamic>?)
                ?.map(
                  (e) => CallConnectedRequirement.fromJson(
                    e as Map<String, dynamic>,
                  ),
                )
                .toList() ??
            [],
        personalityTests:
            (json['personalityTests'] as List<dynamic>?)
                ?.map(
                  (e) => PersonalityTest.fromJson(e as Map<String, dynamic>),
                )
                .toList() ??
            [],
        voiceTestQuestions: _parseVoiceTestQuestions(json),
        homeBanner:
            (json['HomeBanner'] as List<dynamic>?)
                ?.map((e) => HomeBanner.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        giftCategories: _parseGiftCategories(json),
        giftSubcategories: _parseGiftSubcategories(json),
        gifts: _parseGifts(json),
        roomGiftCategories:
            (json['roomGiftCategory'] as List<dynamic>?)
                ?.map(
                  (e) => RoomGiftCategory.fromJson(e as Map<String, dynamic>),
                )
                .toList() ??
            [],
        roomGiftSubcategories:
            (json['roomGiftSubCategory'] as List<dynamic>?)
                ?.map(
                  (e) =>
                      RoomGiftSubcategory.fromJson(e as Map<String, dynamic>),
                )
                .toList() ??
            [],
        roomGifts:
            (json['roomGifts'] as List<dynamic>?)
                ?.map((e) => RoomGift.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        goldPackages:
            (json['goldPackages'] as List<dynamic>?)
                ?.map((e) => GoldPackage.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        diamondPackages:
            (json['diamondPackages'] as List<dynamic>?)
                ?.map((e) => DiamondPackage.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        giftCombos: _parseGiftCombos(json),
        infoDescriptions: _parseInfoDescriptions(json),
        vipLevels:
            (json['vipLevel'] as List<dynamic>?)
                ?.map((e) => VIPLevelsModel.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        vipLevelIdentifications:
            (json['vipLevelIdentification'] as List<dynamic>?)
                ?.map(
                  (e) => VIPLevelIdentificationModel.fromJson(
                    e as Map<String, dynamic>,
                  ),
                )
                .toList() ??
            [],
        vipLevelPrivileges:
            (json['vipLevelPrivillages'] as List<dynamic>?)
                ?.map(
                  (e) => VIPLevelPrivileges.fromJson(e as Map<String, dynamic>),
                )
                .toList() ??
            [],
        paymentTypes: _parsePaymentTypes(json),
        familyTasks:
            (json['familyTask'] as List<dynamic>?)
                ?.map((e) => FamilyTask.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        pkConfig: _parsePkConfig(json),

        // Ecommerce
        eComConfig:
            (json['eCom_config'] as List<dynamic>?)
                ?.map((e) => EComConfig.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
      );
    } catch (e, stackTrace) {
      print('[ConfigResponse] Error parsing config response: $e');
      print('[ConfigResponse] Stack trace: $stackTrace');
      // Return a minimal config response if parsing fails
      return ConfigResponse(
        success: false,
        appConfig: [],
        interests: [],
        occupations: [],
        education: [],
        languages: [],
        avatars: [],
        femaleAvatars: [],
        country: [],
        profileQuestion: [],
        universities: [],
        tags: [],
        roomTypes: [],
        roomThemes: [],
        splashImg: [],
        voiceTexts: [],
        profileBackground: [],
        callConnectedRequirement: [],
        personalityTests: [],
        voiceTestQuestions: [],
        homeBanner: [],
        giftCategories: [],
        giftSubcategories: [],
        gifts: [],
        giftCombos: [],
        diamondPackages: [],
        goldPackages: [],
        roomGiftCategories: [],
        roomGiftSubcategories: [],
        roomGifts: [],
        pkConfig: PkConfig.defaultConfig,
        infoDescriptions: {},
        vipLevels: [],
        vipLevelIdentifications: [],
        vipLevelPrivileges: [],
        paymentTypes: [],
        familyTasks: [],
        // eCommerce
        eComConfig: [],
      );
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'app_config': appConfig.map((e) => e.toJson()).toList(),
      'interests': interests.map((e) => e.toJson()).toList(),
      'occupations': occupations.map((e) => e.toJson()).toList(),
      'education': education.map((e) => e.toJson()).toList(),
      'languages': languages.map((e) => e.toJson()).toList(),
      'avatars': avatars.map((e) => e.toJson()).toList(),
      'femaleAvatars': femaleAvatars.map((e) => e.toJson()).toList(),
      'country': country.map((e) => e.toJson()).toList(),
      'profileQuestion': profileQuestion.map((e) => e.toJson()).toList(),
      'university': universities.map((e) => e.toJson()).toList(),
      'tags': tags.map((e) => e.toJson()).toList(),
      'roomTypes': roomTypes.map((e) => e.toJson()).toList(),
      'roomThemes': roomThemes.map((e) => e.toJson()).toList(),
      'splashImg': splashImg.map((e) => e.toJson()).toList(),
      'voiceTexts': voiceTexts.map((e) => e.toJson()).toList(),
      'profileBackground': profileBackground.map((e) => e.toJson()).toList(),
      'callConnectedRequirement': callConnectedRequirement
          .map((e) => e.toJson())
          .toList(),
      'personalityTests': personalityTests.map((e) => e.toJson()).toList(),
      'VoiceTestQuestions': voiceTestQuestions.map((e) => e.toJson()).toList(),
      'HomeBanner': homeBanner.map((e) => e.toJson()).toList(),
      'giftCategorys': giftCategories.map((e) => e.toJson()).toList(),
      'giftsubcategory': giftSubcategories.map((e) => e.toJson()).toList(),
      'gifts': gifts.map((e) => e.toJson()).toList(),
      'roomGiftCategory': roomGiftCategories.map((e) => e.toJson()).toList(),
      'roomGiftSubCategory': roomGiftSubcategories
          .map((e) => e.toJson())
          .toList(),
      'roomGifts': roomGifts.map((e) => e.toJson()).toList(),
      'goldPackages': goldPackages.map((e) => e.toJson()).toList(),
      'diamondPackages': diamondPackages.map((e) => e.toJson()).toList(),
      'giftCombos': giftCombos.map((e) => e.toJson()).toList(),
      'pk_config': pkConfig.toJson(),
      'info_descriptions': infoDescriptions.map(
        (key, value) => MapEntry(key, value.map((e) => e.toJson()).toList()),
      ),
      'vipLevel': vipLevels.map((e) => e.toJson()).toList(),
      'vipLevelIdentification': vipLevelIdentifications
          .map((e) => e.toJson())
          .toList(),
      'vipLevelPrivillages': vipLevelPrivileges.map((e) => e.toJson()).toList(),
      'paymentType': paymentTypes.map((e) => e.toJson()).toList(),

      //Ecommerce
      'eCom_config': eComConfig.map((e) => e.toJson()).toList(),
    };
  }

  static List<RoomType> _parseRoomTypes(Map<String, dynamic> json) {
    final rawRoomTypes =
        (json['roomTypes'] ?? json['room_types']) as List<dynamic>?;
    final parsedRoomTypes =
        rawRoomTypes
            ?.map((e) => RoomType.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];
    return parsedRoomTypes.isEmpty ? RoomType.defaultSeed() : parsedRoomTypes;
  }

  static List<RoomTheme> _parseRoomThemes(Map<String, dynamic> json) {
    final rawRoomThemes =
        (json['roomThemes'] ?? json['room_themes']) as List<dynamic>?;
    final parsedRoomThemes =
        rawRoomThemes
            ?.map((e) => RoomTheme.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];
    return parsedRoomThemes.isEmpty
        ? RoomTheme.defaultSeed()
        : parsedRoomThemes;
  }

  static List<VoiceTestQuestion> _parseVoiceTestQuestions(
    Map<String, dynamic> json,
  ) {
    final rawQuestions = List<VoiceTestQuestion>.from(
      (json['VoiceTestQuestions'] as List<dynamic>?)?.map(
            (e) => VoiceTestQuestion.fromJson(e as Map<String, dynamic>),
          ) ??
          [],
    );

    final rawOptions = List<VoiceTestQuestionOption>.from(
      (json['VoiceTestQuestionsOption'] as List<dynamic>?)?.map(
            (e) => VoiceTestQuestionOption.fromJson(e as Map<String, dynamic>),
          ) ??
          [],
    );

    // Link options to questions
    final questionsWithOptions = rawQuestions.map((question) {
      final questionOptions = rawOptions
          .where((option) => option.questionId == question.id)
          .toList();
      return VoiceTestQuestion(
        id: question.id,
        question: question.question,
        status: question.status,
        createdAt: question.createdAt,
        options: questionOptions,
      );
    }).toList();

    return questionsWithOptions;
  }

  /// Parse gift categories - supports multiple API key variations
  static List<GiftCategory> _parseGiftCategories(Map<String, dynamic> json) {
    final raw =
        json['giftCategorys'] ??
        json['gift_categories'] ??
        json['giftCategories'];
    if (raw != null && raw is List<dynamic>) {
      return raw
          .map((e) => GiftCategory.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  /// Parse gift subcategories - supports multiple API key variations
  static List<GiftSubcategory> _parseGiftSubcategories(
    Map<String, dynamic> json,
  ) {
    final raw =
        json['giftsubcategory'] ??
        json['gift_subcategories'] ??
        json['giftSubcategories'];
    if (raw != null && raw is List<dynamic>) {
      return raw
          .map((e) => GiftSubcategory.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  /// Parse gifts - supports multiple API key variations
  static List<Gift> _parseGifts(Map<String, dynamic> json) {
    final raw = json['gifts'];
    if (raw != null && raw is List<dynamic>) {
      return raw.map((e) => Gift.fromJson(e as Map<String, dynamic>)).toList();
    }
    return [];
  }

  static List<GiftCombo> _parseGiftCombos(Map<String, dynamic> json) {
    // Handle API response wrapped in "data" (common backend pattern)
    final data = json['data'] as Map<String, dynamic>?;
    final effectiveJson = data ?? json;

    // Try different possible field names
    final combosJson =
        effectiveJson['giftCombos'] ??
        effectiveJson['gift_combos'] ??
        effectiveJson['combos'];

    if (combosJson != null && combosJson is List<dynamic>) {
      final combos = combosJson
          .map((e) => GiftCombo.fromJson(e as Map<String, dynamic>))
          .toList();
      return combos.isEmpty ? _defaultGiftCombos() : combos;
    }
    return _defaultGiftCombos();
  }

  static List<GiftCombo> _defaultGiftCombos() {
    return [
      GiftCombo(
        id: 1,
        comboName: 'Double',
        comboCount: 2,
        description: 'Send 2 gifts',
        isActive: true,
        createdAt: DateTime.now(),
      ),
      GiftCombo(
        id: 2,
        comboName: 'Triple',
        comboCount: 3,
        description: 'Send 3 gifts',
        isActive: true,
        createdAt: DateTime.now(),
      ),
      GiftCombo(
        id: 3,
        comboName: 'Quad',
        comboCount: 4,
        description: 'Send 4 gifts',
        isActive: true,
        createdAt: DateTime.now(),
      ),
      GiftCombo(
        id: 4,
        comboName: 'Mega',
        comboCount: 5,
        description: 'Send 5 gifts',
        isActive: true,
        createdAt: DateTime.now(),
      ),
    ];
  }

  static List<PaymentType> _parsePaymentTypes(Map<String, dynamic> json) {
    final raw = json['paymentType'] ?? json['payment_type'];
    if (raw != null && raw is List<dynamic>) {
      return raw
          .map((e) => PaymentType.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  static PkConfig _parsePkConfig(Map<String, dynamic> json) {
    // Handle API response wrapped in "data" (common backend pattern)
    final data = json['data'] as Map<String, dynamic>?;
    final effectiveJson = data ?? json;
    final pkConfigJson =
        effectiveJson['pk_config'] ?? effectiveJson['pkConfig'];
    if (pkConfigJson != null && pkConfigJson is Map<String, dynamic>) {
      return PkConfig.fromJson(pkConfigJson);
    }
    return PkConfig.defaultConfig;
  }

  static Map<String, List<VipDescription>> _parseInfoDescriptions(
    Map<String, dynamic> json,
  ) {
    final infoDescriptions =
        json['info_descriptions'] as Map<String, dynamic>? ?? {};

    return infoDescriptions.map((key, value) {
      final descriptions =
          (value as List<dynamic>?)
              ?.map((e) => VipDescription.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [];
      return MapEntry(key, descriptions);
    });
  }
}

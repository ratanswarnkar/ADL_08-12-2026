import 'dart:convert';

import 'package:grandMastii/core/api/models/eComConfig.dart';
import 'package:grandMastii/features/settings/models/gold_package.dart';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import '../../../../core/database/database_manager.dart';
import '../models/config_response.dart';
import '../models/app_config.dart';
import '../models/interest.dart';
import '../models/occupation.dart';
import '../models/education.dart';
import '../models/language.dart';
import '../models/avatar.dart';
import '../models/config_country.dart';
import '../models/profile_question.dart';
import '../models/profile_question_option.dart';
import '../models/university.dart';
import '../models/tag.dart';
import '../models/room_theme.dart';
import '../models/room_type.dart';
import '../models/call_connected_requirement.dart';
import '../models/personality_test.dart';
import '../models/splash_img.dart';
import '../models/vip_description.dart';
import '../models/vip_level.dart';
import '../models/vip_level_identification_model.dart';
import '../models/vip_level_privileges.dart';
import '../models/voice_text.dart';
import '../models/profile_background.dart';
import '../models/voice_test_question.dart';
import '../models/voice_test_question_option.dart';
import '../models/home_banner.dart';
import '../models/gift_category.dart';
import '../models/gift_subcategory.dart';
import '../models/gift.dart';
import '../models/gift_combo.dart';
import '../models/diamond_package.dart';
import '../models/payment_type.dart';
import '../../room_gifts/models/room_gift_category.dart';
import '../../room_gifts/models/room_gift_subcategory.dart';
import '../../room_gifts/models/room_gift.dart';
import '../../family/models/family_task.dart';

class ConfigLocalDataSource {
  static const String _tableConfig = 'app_config';
  static const String _tableInterests = 'interests';
  static const String _tableOccupations = 'occupations';
  static const String _tableEducation = 'education';
  static const String _tableLanguages = 'languages';
  static const String _tableAvatars = 'avatars';
  static const String _tableCountries = 'countries';
  static const String _tableProfileQuestions = 'profile_questions';
  static const String _tableProfileQuestionOptions = 'profile_question_options';
  static const String _tableUniversities = 'universities';
  static const String _tableTags = 'tags';
  static const String _tableRoomTypes = 'room_types';
  static const String _tableRoomThemes = 'room_themes';
  static const String _tableCallConnectedRequirements =
      'call_connected_requirements';
  static const String _tablePersonalityTests = 'personality_tests';
  static const String _tableSplashImgs = 'splash_imgs';
  static const String _tableVoiceTexts = 'voice_texts';
  static const String _tableProfileBackgrounds = 'profile_backgrounds';
  static const String _tableVoiceTestQuestions = 'voice_test_questions';
  static const String _tableVoiceTestQuestionOptions =
      'voice_test_question_options';
  static const String _tableHomeBanners = 'home_banners';
  static const String _tableGiftCategories = 'gift_categories';
  static const String _tableGiftSubcategories = 'gift_subcategories';
  static const String _tableGifts = 'gifts';
  static const String _tableDiamondPackages = 'diamond_packages';
  static const String _tableGoldPackages = 'gold_packages';
  static const String _tableRoomGiftCategories = 'room_gift_categories';
  static const String _tableRoomGiftSubcategories = 'room_gift_subcategories';
  static const String _tableRoomGifts = 'room_gifts';
  static const String _tableGiftCombos = 'gift_combos';
  static const String _tableInfoDescriptions = 'info_descriptions';
  static const String _vipLevels = 'vip_levels';
  static const String _vipLevelIdentification = 'vip_level_identification';
  static const String _vipLevelPrivileges = 'vip_level_privileges';
  static const String _tablePaymentTypes = 'payment_type';
  static const String _tableFamilyTasks = 'family_tasks';

  /// [DatabaseManager] mein bhi wahi naam — `eCom_config` nahi, warna "no such table".
  static const String _tableEComConfig = 'ecom_config';
  static const int _eComConfigRowId = 1;
  static const String _eComConfigKey = 'ecom';

  final DatabaseManager _dbManager = DatabaseManager();

  Future<Database> get database async {
    return await _dbManager.database;
  }

  /// Save config data to local database
  Future<void> saveConfig(ConfigResponse config) async {
    final db = await database;
    await _dbManager.ensureEcomConfigTable();

    try {
      await db.transaction((txn) async {
        // Clear existing data
        await txn.delete(_tableConfig);
        await txn.delete(_tableInterests);
        await txn.delete(_tableOccupations);
        await txn.delete(_tableEducation);
        await txn.delete(_tableLanguages);
        await txn.delete(_tableProfileQuestionOptions);
        await txn.delete(_tableProfileQuestions);
        await txn.delete(_tableAvatars);
        await txn.delete(_tableCountries);
        await txn.delete(_tableUniversities);
        await txn.delete(_tableTags);
        await txn.delete(_tableRoomTypes);
        await txn.delete(_tableRoomThemes);
        await txn.delete(_tableCallConnectedRequirements);
        await txn.delete(_tablePersonalityTests);
        await txn.delete(_tableSplashImgs);
        await txn.delete(_tableVoiceTexts);
        await txn.delete(_tableProfileBackgrounds);
        await txn.delete(_tableHomeBanners);
        await txn.delete(_tableGiftCategories);
        await txn.delete(_tableGiftSubcategories);
        await txn.delete(_tableGifts);
        await txn.delete(_tableGiftCombos);
        await txn.delete(_tableDiamondPackages);
        await txn.delete(_tableGoldPackages);
        await txn.delete(_tableRoomGiftCategories);
        await txn.delete(_tableRoomGiftSubcategories);
        await txn.delete(_tableRoomGifts);
        await txn.delete(_tableInfoDescriptions);
        await txn.delete(_vipLevels);
        await txn.delete(_vipLevelIdentification);
        await txn.delete(_vipLevelPrivileges);
        await txn.delete(_tableFamilyTasks);

        // comConfig
        await txn.delete(_tableEComConfig);
        // Delete voice test tables (only if they exist)
        try {
          await txn.delete(_tableVoiceTestQuestionOptions);
          await txn.delete(_tableVoiceTestQuestions);
        } catch (e) {
          // Voice test tables might not exist in older database versions
          debugPrint(
            '[ConfigLocalDataSource] Voice test tables not available for deletion, skipping: $e',
          );
        }

        // Save app config
        if (config.appConfig.isNotEmpty) {
          final appConfig = config.appConfig.first;
          await txn.insert(
            _tableConfig,
            appConfig.toJson(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }

        // Save interests
        for (final interest in config.interests) {
          await txn.insert(
            _tableInterests,
            interest.toJson(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }

        // Save occupations
        for (final occupation in config.occupations) {
          await txn.insert(
            _tableOccupations,
            occupation.toJson(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }

        // Save education
        for (final education in config.education) {
          await txn.insert(
            _tableEducation,
            education.toJson(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }

        // Save languages
        for (final language in config.languages) {
          await txn.insert(
            _tableLanguages,
            language.toJson(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }

        // Save avatars (male avatars)
        for (final avatar in config.avatars) {
          await txn.insert(
            _tableAvatars,
            avatar.toJson(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }

        // Save female avatars
        for (final avatar in config.femaleAvatars) {
          await txn.insert(
            _tableAvatars,
            avatar.toJson(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }

        // Save countries
        for (final country in config.country) {
          await txn.insert(
            _tableCountries,
            country.toJson(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }

        // Save profile questions
        for (final question in config.profileQuestion) {
          await txn.insert(_tableProfileQuestions, {
            'question_id': question.questionId,
            'question': question.question,
          }, conflictAlgorithm: ConflictAlgorithm.replace);

          // Save options for each question
          for (final option in question.options) {
            await txn.insert(
              _tableProfileQuestionOptions,
              {
                'option_id': option.optionId,
                'question_id': question.questionId,
                'option_text': option.optionText,
                'sort_order': option.sortOrder,
              },
              conflictAlgorithm: ConflictAlgorithm.replace,
            );
          }
        }

        for (final university in config.universities) {
          await txn.insert(
            _tableUniversities,
            university.toJson(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }

        // Save tags
        for (final tag in config.tags) {
          await txn.insert(
            _tableTags,
            tag.toJson(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }

        // Save room types
        for (final roomType in config.roomTypes) {
          await txn.insert(
            _tableRoomTypes,
            roomType.toJson(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }

        // Save room themes
        for (final theme in config.roomThemes) {
          await txn.insert(
            _tableRoomThemes,
            theme.toJson(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }

        // Save call connected requirements
        for (final requirement in config.callConnectedRequirement) {
          await txn.insert(
            _tableCallConnectedRequirements,
            requirement.toJson(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }

        // Save personality tests
        for (final test in config.personalityTests) {
          await txn.insert(
            _tablePersonalityTests,
            test.toJson(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }

        // Save splash images
        for (final splashImg in config.splashImg) {
          await txn.insert(
            _tableSplashImgs,
            splashImg.toJson(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }

        // Save voice texts
        for (final voiceText in config.voiceTexts) {
          await txn.insert(
            _tableVoiceTexts,
            voiceText.toJson(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }

        // Save profile backgrounds
        for (final background in config.profileBackground) {
          await txn.insert(
            _tableProfileBackgrounds,
            background.toJson(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }

        // Save home banners
        for (final banner in config.homeBanner) {
          await txn.insert(
            _tableHomeBanners,
            banner.toJson(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }

        // Save voice test questions (only if tables exist)
        try {
          for (final question in config.voiceTestQuestions) {
            // Insert question data (excluding options which are stored separately)
            await txn.insert(
              _tableVoiceTestQuestions,
              {
                'id': question.id,
                'question': question.question,
                'status': question.status,
                'created_at': question.createdAt,
              },
              conflictAlgorithm: ConflictAlgorithm.replace,
            );

            // Save options for each question
            for (final option in question.options) {
              await txn.insert(
                _tableVoiceTestQuestionOptions,
                option.toJson(),
                conflictAlgorithm: ConflictAlgorithm.replace,
              );
            }
          }
        } catch (e) {
          // Voice test tables might not exist in older database versions
          debugPrint(
            '[ConfigLocalDataSource] Voice test tables not available, skipping: $e',
          );
        }

        // Save gift categories
        for (final category in config.giftCategories) {
          await txn.insert(
            _tableGiftCategories,
            category.toJson(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }

        // Save gift subcategories
        for (final subcategory in config.giftSubcategories) {
          await txn.insert(
            _tableGiftSubcategories,
            subcategory.toJson(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }

        // Save gifts
        for (final gift in config.gifts) {
          await txn.insert(
            _tableGifts,
            gift.toJson(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }

        // Save gift combos
        for (final combo in config.giftCombos) {
          await txn.insert(
            _tableGiftCombos,
            combo.toJson(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }

        // Save diamond packages
        for (final diamondPackage in config.diamondPackages) {
          await txn.insert(
            _tableDiamondPackages,
            diamondPackage.toJson(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }

        // Save gold packages
        for (final goldPackage in config.goldPackages) {
          await txn.insert(
            _tableGoldPackages,
            goldPackage.toJson(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }

        // Save room gift categories
        for (final category in config.roomGiftCategories) {
          await txn.insert(
            _tableRoomGiftCategories,
            category.toJson(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }

        // Save room gift subcategories
        for (final subcategory in config.roomGiftSubcategories) {
          await txn.insert(
            _tableRoomGiftSubcategories,
            subcategory.toJson(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }

        // Save room gifts
        for (final gift in config.roomGifts) {
          await txn.insert(
            _tableRoomGifts,
            gift.toJson(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }

        // Save family tasks
        for (final task in config.familyTasks) {
          await txn.insert(
            _tableFamilyTasks,
            task.toJson(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }

        for (final entry in config.infoDescriptions.entries) {
          final descriptionType = entry.key;
          for (final description in entry.value) {
            await txn.insert(_tableInfoDescriptions, {
              'description_type': descriptionType,
              'title': description.title,
              'content': description.content,
              'created_at': DateTime.now().toIso8601String(),
            }, conflictAlgorithm: ConflictAlgorithm.replace);
          }
        }
        for (final vipLevel in config.vipLevels) {
          await txn.insert(
            _vipLevels,
            vipLevel.toJson(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
        for (final vipIdentification in config.vipLevelIdentifications) {
          await txn.insert(
            _vipLevelIdentification,
            vipIdentification.toJson(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
        for (final vipPrivilege in config.vipLevelPrivileges) {
          await txn.insert(
            _vipLevelPrivileges,
            vipPrivilege.toJson(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }

        // Save payment types
        for (final paymentType in config.paymentTypes) {
          await txn.insert(
            _tablePaymentTypes,
            paymentType.toJson(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }

        // Ecommerce: table columns `id, key, value, updated_at` — poora JSON [value] mein
        if (config.eComConfig.isNotEmpty) {
          final eComConfig = config.eComConfig.first;
          await txn.insert(
            _tableEComConfig,
            {
              'id': _eComConfigRowId,
              'key': _eComConfigKey,
              'value': jsonEncode(eComConfig.toJson()),
              'updated_at': DateTime.now().toIso8601String(),
            },
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      });
    } catch (e) {
      rethrow;
    }
  }

  /// Get config data from local database
  Future<ConfigResponse?> getConfig() async {
    final db = await database;
    await _dbManager.ensureEcomConfigTable();

    try {
      // Get app config
      final appConfigList = await db.query(_tableConfig);
      List<AppConfig> appConfigs = [];
      if (appConfigList.isNotEmpty) {
        appConfigs = [AppConfig.fromJson(appConfigList.first)];
      }

      // Get interests
      final interestsList = await db.query(_tableInterests);
      final interests = interestsList.map((e) => Interest.fromJson(e)).toList();

      // Get occupations
      final occupationsList = await db.query(_tableOccupations);
      final occupations = occupationsList
          .map((e) => Occupation.fromJson(e))
          .toList();

      // Get education
      final educationList = await db.query(_tableEducation);
      final education = educationList
          .map((e) => Education.fromJson(e))
          .toList();

      // Get languages
      final languagesList = await db.query(_tableLanguages);
      final languages = languagesList.map((e) => Language.fromJson(e)).toList();

      // Get avatars (male and female)
      final avatarsList = await db.query(_tableAvatars);
      final allAvatars = avatarsList.map((e) => Avatar.fromJson(e)).toList();

      // Filter avatars by type
      final avatars = allAvatars
          .where((avatar) => avatar.type.toLowerCase() != 'female')
          .toList();
      final femaleAvatars = allAvatars
          .where((avatar) => avatar.type.toLowerCase() == 'female')
          .toList();

      // Get countries
      final countriesList = await db.query(_tableCountries);
      final countries = countriesList
          .map((e) => ConfigCountry.fromJson(e))
          .toList();

      // Get profile questions
      final questionsList = await db.query(_tableProfileQuestions);
      final profileQuestions = <ProfileQuestion>[];
      for (final questionData in questionsList) {
        final questionId = questionData['question_id'] as int;
        final optionsList = await db.query(
          _tableProfileQuestionOptions,
          where: 'question_id = ?',
          whereArgs: [questionId],
        );
        final options = optionsList
            .map(
              (e) => ProfileQuestionOption.fromJson(e as Map<String, dynamic>),
            )
            .toList();
        profileQuestions.add(
          ProfileQuestion(
            questionId: questionId,
            question: questionData['question'] as String? ?? '',
            options: options,
          ),
        );
      }

      final universitiesList = await db.query(_tableUniversities);
      final universities = universitiesList.isEmpty
          ? University.defaultSeed()
          : universitiesList.map((e) => University.fromJson(e)).toList();

      // Get tags
      final tagsList = await db.query(_tableTags);
      final tags = tagsList.map((e) => Tag.fromJson(e)).toList();

      final roomTypesList = await db.query(_tableRoomTypes);
      final roomTypes = roomTypesList.isEmpty
          ? RoomType.defaultSeed()
          : roomTypesList.map((e) => RoomType.fromJson(e)).toList();

      final roomThemesList = await db.query(_tableRoomThemes);
      final roomThemes = roomThemesList.isEmpty
          ? RoomTheme.defaultSeed()
          : roomThemesList.map((e) => RoomTheme.fromJson(e)).toList();

      // Get call connected requirements
      final callConnectedRequirementsList = await db.query(
        _tableCallConnectedRequirements,
      );
      final callConnectedRequirements = callConnectedRequirementsList
          .map((e) => CallConnectedRequirement.fromJson(e))
          .toList();

      // Get personality tests
      final personalityTestsList = await db.query(_tablePersonalityTests);
      final personalityTests = personalityTestsList
          .map((e) => PersonalityTest.fromJson(e))
          .toList();

      // Get splash images
      final splashImgsList = await db.query(_tableSplashImgs);
      final splashImgs = splashImgsList
          .map((e) => SplashImg.fromJson(e))
          .toList();

      // Get voice texts
      final voiceTextsList = await db.query(_tableVoiceTexts);
      final voiceTexts = voiceTextsList
          .map((e) => VoiceText.fromJson(e))
          .toList();

      // Get profile backgrounds
      final profileBackgroundsList = await db.query(_tableProfileBackgrounds);
      final profileBackgrounds = profileBackgroundsList
          .map((e) => ProfileBackground.fromJson(e))
          .toList();

      // Get home banners
      final homeBannersList = await db.query(_tableHomeBanners);
      final homeBanners = homeBannersList
          .map((e) => HomeBanner.fromJson(e))
          .toList();

      // Get voice test questions (only if tables exist)
      final voiceTestQuestions = <VoiceTestQuestion>[];
      try {
        final voiceTestQuestionsList = await db.query(_tableVoiceTestQuestions);
        for (final questionData in voiceTestQuestionsList) {
          final questionId = questionData['id'] as int;
          final optionsList = await db.query(
            _tableVoiceTestQuestionOptions,
            where: 'question_id = ?',
            whereArgs: [questionId],
          );
          final options = optionsList
              .map(
                (e) =>
                    VoiceTestQuestionOption.fromJson(e as Map<String, dynamic>),
              )
              .toList();
          voiceTestQuestions.add(
            VoiceTestQuestion(
              id: questionId,
              question: questionData['question'] as String? ?? '',
              status: questionData['status'] as int? ?? 1,
              createdAt: questionData['created_at'] as String? ?? '',
              options: options,
            ),
          );
        }
      } catch (e) {
        // Voice test tables might not exist in older database versions
        print(
          '[ConfigLocalDataSource] Voice test tables not available for reading, skipping: $e',
        );
      }

      if (appConfigs.isEmpty &&
          interests.isEmpty &&
          occupations.isEmpty &&
          education.isEmpty &&
          languages.isEmpty &&
          avatars.isEmpty &&
          countries.isEmpty &&
          profileQuestions.isEmpty &&
          universities.isEmpty &&
          tags.isEmpty) {
        return null;
      }

      // Get gift categories
      final giftCategoriesList = await db.query(
        _tableGiftCategories,
        orderBy: 'sort_order ASC',
      );
      final giftCategories = giftCategoriesList
          .map((e) => GiftCategory.fromJson(e))
          .toList();

      // Get gift subcategories
      final giftSubcategoriesList = await db.query(
        _tableGiftSubcategories,
        orderBy: 'sort_order ASC',
      );
      final giftSubcategories = giftSubcategoriesList
          .map((e) => GiftSubcategory.fromJson(e))
          .toList();

      // Get gifts
      final giftsList = await db.query(_tableGifts, orderBy: 'coin_value ASC');
      final gifts = giftsList.map((e) => Gift.fromJson(e)).toList();

      // Get gift combos
      final giftCombosList = await db.query(
        _tableGiftCombos,
        orderBy: 'combo_count ASC',
      );
      final giftCombos = giftCombosList
          .map((e) => GiftCombo.fromJson(e))
          .toList();

      // Get diamond packages
      final diamondPackagesList = await db.query(
        _tableDiamondPackages,
        orderBy: 'diamonds ASC',
      );
      final diamondPackages = diamondPackagesList
          .map((e) => DiamondPackage.fromJson(e))
          .toList();

      final goldPackagesList = await db.query(
        _tableGoldPackages,
        orderBy: 'golds ASC',
      );
      final goldPackages = goldPackagesList
          .map((e) => GoldPackage.fromJson(e))
          .toList();

      // Get room gift categories
      final roomGiftCategoriesList = await db.query(
        _tableRoomGiftCategories,
        orderBy: 'sort_order ASC',
      );
      final roomGiftCategories = roomGiftCategoriesList
          .map((e) => RoomGiftCategory.fromJson(e))
          .toList();

      // Get room gift subcategories
      final roomGiftSubcategoriesList = await db.query(
        _tableRoomGiftSubcategories,
        orderBy: 'sort_order ASC',
      );
      final roomGiftSubcategories = roomGiftSubcategoriesList
          .map((e) => RoomGiftSubcategory.fromJson(e))
          .toList();

      // Get room gifts
      final roomGiftsList = await db.query(
        _tableRoomGifts,
        orderBy: 'coin_value ASC',
      );
      final roomGifts = roomGiftsList.map((e) => RoomGift.fromJson(e)).toList();

      // Get info descriptions
      final infoDescriptionsList = await db.query(_tableInfoDescriptions);
      final Map<String, List<VipDescription>> infoDescriptions = {};
      for (final item in infoDescriptionsList) {
        final descriptionType = item['description_type'] as String;
        final description = VipDescription(
          title: item['title'] as String? ?? '',
          content: item['content'] as String,
        );

        if (!infoDescriptions.containsKey(descriptionType)) {
          infoDescriptions[descriptionType] = [];
        }
        infoDescriptions[descriptionType]!.add(description);
      }
      final vipLevels = await db.query(_vipLevels);
      final vipLevelsList = vipLevels
          .map((e) => VIPLevelsModel.fromJson(e))
          .toList();
      final vipLevelIdentifications = await db.query(_vipLevelIdentification);
      final vipLevelIdentificationsList = vipLevelIdentifications
          .map((e) => VIPLevelIdentificationModel.fromJson(e))
          .toList();
      final vipLevelPrivileges = await db.query(_vipLevelPrivileges);
      final vipLevelPrivilegesList = vipLevelPrivileges
          .map((e) => VIPLevelPrivileges.fromJson(e))
          .toList();

      // Get payment types
      final paymentTypesList = <PaymentType>[];
      try {
        final paymentTypesRows = await db.query(_tablePaymentTypes);
        paymentTypesList.addAll(
          paymentTypesRows.map((e) => PaymentType.fromJson(e)),
        );
      } catch (e) {
        debugPrint(
          '[ConfigLocalDataSource] payment_types table not available: $e',
        );
      }

      // Get family tasks
      List<FamilyTask> familyTasks = [];

      // ECommerce
      var eComConfigs = <EComConfig>[];
      try {
        final eComConfigRows = await db.query(
          _tableEComConfig,
          where: 'id = ?',
          whereArgs: [_eComConfigRowId],
        );
        if (eComConfigRows.isNotEmpty) {
          final raw = eComConfigRows.first['value'] as String?;
          if (raw != null && raw.isNotEmpty) {
            eComConfigs = [
              EComConfig.fromJson(jsonDecode(raw) as Map<String, dynamic>),
            ];
          }
        }
      } catch (e) {
        debugPrint('[ConfigLocalDataSource] ecom_config read skipped: $e');
      }

      try {
        final rows = await db.query(_tableFamilyTasks, orderBy: 'id ASC');
        familyTasks = rows.map((e) => FamilyTask.fromJson(e)).toList();
      } catch (e) {
        debugPrint(
          '[ConfigLocalDataSource] family_tasks table not available: $e',
        );
      }

      return ConfigResponse(
        success: true,
        appConfig: appConfigs,
        interests: interests,
        occupations: occupations,
        education: education,
        languages: languages,
        avatars: avatars,
        femaleAvatars: femaleAvatars,
        country: countries,
        profileQuestion: profileQuestions,
        universities: universities,
        tags: tags,
        roomTypes: roomTypes,
        roomThemes: roomThemes,
        splashImg: splashImgs,
        voiceTexts: voiceTexts,
        profileBackground: profileBackgrounds,
        callConnectedRequirement: callConnectedRequirements,
        personalityTests: personalityTests,
        voiceTestQuestions: voiceTestQuestions,
        homeBanner: homeBanners,
        giftCategories: giftCategories,
        giftSubcategories: giftSubcategories,
        gifts: gifts,
        giftCombos: giftCombos,
        diamondPackages: diamondPackages,
        goldPackages: goldPackages,
        roomGiftCategories: roomGiftCategories,
        roomGiftSubcategories: roomGiftSubcategories,
        roomGifts: roomGifts,
        infoDescriptions: infoDescriptions,
        vipLevels: vipLevelsList,
        vipLevelIdentifications: vipLevelIdentificationsList,
        vipLevelPrivileges: vipLevelPrivilegesList,
        paymentTypes: paymentTypesList,
        familyTasks: familyTasks,
        eComConfig: eComConfigs,
      );
    } catch (e) {
      return null;
    }
  }

  /// Clear all config data
  Future<void> clearConfig() async {
    final db = await database;
    await _dbManager.ensureEcomConfigTable();

    try {
      await db.transaction((txn) async {
        await txn.delete(_tableConfig);
        await txn.delete(_tableInterests);
        await txn.delete(_tableOccupations);
        await txn.delete(_tableEducation);
        await txn.delete(_tableLanguages);
        await txn.delete(_tableProfileQuestionOptions);
        await txn.delete(_tableProfileQuestions);
        await txn.delete(_tableAvatars);
        await txn.delete(_tableCountries);
        await txn.delete(_tableUniversities);
        await txn.delete(_tableTags);
        await txn.delete(_tableRoomTypes);
        await txn.delete(_tableRoomThemes);
        await txn.delete(_tableCallConnectedRequirements);
        await txn.delete(_tablePersonalityTests);
        await txn.delete(_tableSplashImgs);
        await txn.delete(_tableVoiceTexts);
        await txn.delete(_tableProfileBackgrounds);
        await txn.delete(_tableHomeBanners);
        await txn.delete(_tableGiftCategories);
        await txn.delete(_tableGiftSubcategories);
        await txn.delete(_tableGifts);
        await txn.delete(_tableGiftCombos);
        await txn.delete(_tableDiamondPackages);
        await txn.delete(_tableGoldPackages);
        await txn.delete(_tableRoomGiftCategories);
        await txn.delete(_tableRoomGiftSubcategories);
        await txn.delete(_tableRoomGifts);
        await txn.delete(_tableInfoDescriptions);
        await txn.delete(_vipLevels);
        await txn.delete(_vipLevelIdentification);
        await txn.delete(_vipLevelPrivileges);
        await txn.delete(_tablePaymentTypes);
        await txn.delete(_tableFamilyTasks);

        // Ecommerce

        await txn.delete(_tableEComConfig);
        // Delete voice test tables (only if they exist)
        try {
          await txn.delete(_tableVoiceTestQuestionOptions);
          await txn.delete(_tableVoiceTestQuestions);
        } catch (e) {
          // Voice test tables might not exist in older database versions
          print(
            '[ConfigLocalDataSource] Voice test tables not available for deletion, skipping: $e',
          );
        }
      });
    } catch (e) {
      rethrow;
    }
  }
}

import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:state_notifier/state_notifier.dart';
import '../models/payment_type.dart';
import '../models/pk_config.dart';
import '../models/room_type.dart';
import '../models/room_theme.dart';
import '../models/gift_combo.dart';
import '../models/home_banner.dart';
import '../repository/config_repository.dart';
import 'config_state.dart';
import '../../family/models/family_task.dart';

class ConfigController extends StateNotifier<ConfigState> {
  ConfigController() : super(const ConfigState()) {
    _initialize();
  }

  final ConfigRepository _repository = ConfigRepository();

  /// Initialize by loading from local database
  Future<void> _initialize() async {

    // Try to load from local database first
    final localConfig = await _repository.getLocalConfig();
    if (localConfig != null) {
      state = ConfigState(
        status: ConfigStatus.loaded,
        config: localConfig,
      );
    }
  }

  /// Fetch config from API and update local database
  Future<void> fetchConfig() async {

    state = state.copyWith(
      status: ConfigStatus.loading,
      errorMessage: null,
    );

    try {
      final response = await _repository.fetchAndSaveConfig();

      if (response.isSuccess && response.data != null) {
        final config = response.requiredData;

        // Debug logging for giftCombos
        print('[ConfigController] Config loaded successfully');
        print('[ConfigController] GiftCombos count: ${config.giftCombos.length}');
        if (config.giftCombos.isNotEmpty) {
          print('[ConfigController] First giftCombo: ${config.giftCombos.first.comboName} - ${config.giftCombos.first.comboCount}');
        }

        state = ConfigState(
          status: ConfigStatus.loaded,
          config: config,
        );
      } else {
        state = state.copyWith(
          status: ConfigStatus.error,
          errorMessage: response.error?.message ?? 'Failed to fetch config',
        );
      }
    } catch (e) {
      state = state.copyWith(
        status: ConfigStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  /// Refresh config (fetch from API)
  Future<void> refreshConfig() async {
    // Reset the fetch flags to force a refresh
    _repository.resetFetchFlags();
    await fetchConfig();
  }
}

final configControllerProvider =
    StateNotifierProvider<ConfigController, ConfigState>(
  (ref) => ConfigController(),
);

// Convenience providers for accessing specific config data
final configProvider = Provider((ref) {
  final state = ref.watch(configControllerProvider);
  return state.config;
});

final interestsProvider = Provider((ref) {
  final config = ref.watch(configProvider);
  return config?.interests ?? [];
});

final occupationsProvider = Provider((ref) {
  final config = ref.watch(configProvider);
  return config?.occupations ?? [];
});

final educationProvider = Provider((ref) {
  final config = ref.watch(configProvider);
  return config?.education ?? [];
});

final languagesProvider = Provider((ref) {
  final config = ref.watch(configProvider);
  return config?.languages ?? [];
});

final appConfigProvider = Provider((ref) {
  final config = ref.watch(configProvider);
  return config?.appConfig.isNotEmpty == true ? config!.appConfig.first : null;
});

final avatarsProvider = Provider((ref) {
  final config = ref.watch(configProvider);
  return config?.avatars ?? [];
});

final femaleAvatarsProvider = Provider((ref) {
  final config = ref.watch(configProvider);
  return config?.femaleAvatars ?? [];
});

final countriesProvider = Provider((ref) {
  final config = ref.watch(configProvider);
  return config?.country ?? [];
});

final profileQuestionsProvider = Provider((ref) {
  final config = ref.watch(configProvider);
  return config?.profileQuestion ?? [];
});

final universitiesProvider = Provider((ref) {
  final config = ref.watch(configProvider);
  return config?.universities ?? [];
});

final tagsProvider = Provider((ref) {
  final config = ref.watch(configProvider);
  return config?.tags ?? [];
});

final roomTypesProvider = Provider((ref) {
  final config = ref.watch(configProvider);
  return config?.roomTypes ?? RoomType.defaultSeed();
});

final roomThemesProvider = Provider((ref) {
  final config = ref.watch(configProvider);
  return config?.roomThemes ?? RoomTheme.defaultSeed();
});

final splashImgProvider = Provider((ref) {
  final config = ref.watch(configProvider);
  return config?.splashImg ?? [];
});

final voiceTextsProvider = Provider((ref) {
  final config = ref.watch(configProvider);
  return config?.voiceTexts ?? [];
});

final profileBackgroundProvider = Provider((ref) {
  final config = ref.watch(configProvider);
  return config?.profileBackground ?? [];
});

// final getRandomBg= Provider((ref){
//   final profileProvider = ref.watch(profileBackgroundProvider);
//   final random = Random();
//   final index = random.nextInt(profileProvider.length);
//   final bgImage = profileProvider[index].url;
//   return bgImage;
// });

final getRandomBgProvider = Provider(
      (ref) => () {
    final list = ref.read(profileBackgroundProvider);
    if (list.isEmpty) return null;

    return list[Random().nextInt(list.length)].url;
  },
);

final callConnectedRequirementProvider = Provider((ref) {
  final config = ref.watch(configProvider);
  return config?.callConnectedRequirement ?? [];
});

final personalityTestsProvider = Provider((ref) {
  final config = ref.watch(configProvider);
  return config?.personalityTests ?? [];
});

final voiceTestQuestionsProvider = Provider((ref) {
  final config = ref.watch(configProvider);
  return config?.voiceTestQuestions ?? [];
});

final homeBannersProvider = Provider((ref) {
  final config = ref.watch(configProvider);
  final allBanners = config?.homeBanner ?? [];
  return allBanners.where((b) => b.type == 'home').toList();
});

/// Banners filtered by type. Use for wallet, room_section, profile etc.
/// Example: ref.watch(bannersByTypeProvider('wallet'))
final bannersByTypeProvider = Provider.family<List<HomeBanner>, String>((ref, type) {
  final config = ref.watch(configProvider);
  final allBanners = config?.homeBanner ?? [];
  return allBanners.where((b) => b.type == type).toList();
});

final diamondPackagesProvider = Provider((ref) {
  final config = ref.watch(configProvider);
  return config?.diamondPackages ?? [];
});
final goldPackagesProvider = Provider((ref) {
  final config = ref.watch(configProvider);
  return config?.goldPackages ?? [];
});

final pkConfigProvider = Provider((ref) {
  final config = ref.watch(configProvider);
  return config?.pkConfig ?? PkConfig.defaultConfig;
});

final pkModesProvider = Provider((ref) {
  final pkConfig = ref.watch(pkConfigProvider);
  return pkConfig.modes;
});

final pkTimeOptionsProvider = Provider((ref) {
  final pkConfig = ref.watch(pkConfigProvider);
  return pkConfig.timeOptions;
});

final pkRulesProvider = Provider((ref) {
  final pkConfig = ref.watch(pkConfigProvider);
  return pkConfig.rules;
});
final roomGiftCategoriesProvider = Provider((ref) {
  final config = ref.watch(configProvider);
  return config?.roomGiftCategories ?? [];
});

final roomGiftSubcategoriesProvider = Provider((ref) {
  final config = ref.watch(configProvider);
  return config?.roomGiftSubcategories ?? [];
});

final roomGiftsProvider = Provider((ref) {
  final config = ref.watch(configProvider);
  return config?.roomGifts ?? [];
});

/// Family tasks from config API (root key: familyTask)
final familyTasksProvider = Provider<List<FamilyTask>>((ref) {
  final config = ref.watch(configProvider);
  return config?.familyTasks ?? [];
});

final giftCombosProvider = Provider<List<GiftCombo>>((ref) {
  final config = ref.watch(configProvider);
  if (config == null) {
    print('[giftCombosProvider] Config is null');
    return <GiftCombo>[];
  }
  print('[giftCombosProvider] Returning ${config.giftCombos.length} giftCombos');
  return config.giftCombos;
}
);


final vipDescriptionsProvider = Provider((ref) {
  final config = ref.watch(configProvider);
  return config?.infoDescriptions ?? {};
});

final vipDescProvider = Provider((ref) {
  final infoDescriptions = ref.watch(vipDescriptionsProvider);
  return infoDescriptions['vip_desc'] ?? [];
});

final vipLevelProvider = Provider((ref) {
  final config = ref.watch(configProvider);
  return config?.vipLevels ?? [];
});

final vipLevelIdentifierProvider = Provider((ref) {
  final config = ref.watch(configProvider);
  return config?.vipLevelIdentifications ?? [];
});

final vipLevelPrivilegeProvider = Provider((ref) {
  final config = ref.watch(configProvider);
  return config?.vipLevelPrivileges ?? [];
});

final paymentTypesProvider = Provider<List<PaymentType>>((ref) {
  final config = ref.watch(configProvider);
  return config?.paymentTypes ?? [];
});

final playStoreUrlProvider = Provider<String>((ref) {
  final appConfig = ref.watch(appConfigProvider);
  return appConfig?.playStoreUrl ?? '';
});

final familyCreateCostProvider = Provider<int>((ref) {
  final appConfig = ref.watch(appConfigProvider);
  return appConfig?.familyCreateCost ?? 50000;
});
import 'pk_mode.dart';
import 'pk_rules.dart';
import 'pk_time_option.dart';

/// PK configuration from config API response
class PkConfig {
  final List<PkMode> modes;
  final List<PkTimeOption> timeOptions;
  final PkRules rules;

  const PkConfig({
    required this.modes,
    required this.timeOptions,
    required this.rules,
  });

  factory PkConfig.fromJson(Map<String, dynamic> json) {
    final rawModes = json['pk_modes'] as List<dynamic>?;
    final rawTimes =
        json['pk_times_option'] ?? json['pkTimesOption'] as List<dynamic>?;
    final rulesJson = json['rules'] as Map<String, dynamic>?;

    PkRules rules = rulesJson != null
        ? PkRules.fromJson(rulesJson)
        : PkRules.defaultRules;

    final allModes = List<PkMode>.from(
      (rawModes ?? []).map((e) => PkMode.fromJson(e as Map<String, dynamic>)),
    );
    final modes = allModes.where((m) => m.isActiveBool).toList();

    final allTimeOptions = List<PkTimeOption>.from(
      (rawTimes ?? []).map((e) => PkTimeOption.fromJson(e as Map<String, dynamic>)),
    );
    final timeOptions = allTimeOptions.where((t) => t.isActiveBool).toList();

    // Fallback: if rules have empty modeRules but we have modes, build mode rules from them
    if (rules.modeRules.isEmpty && modes.isNotEmpty) {
      rules = PkRules(
        whatIsPk: rules.whatIsPk,
        whoCanStart: rules.whoCanStart,
        modeRules: modes
            .map(
              (m) => PkModeRule(
                mode: m.code,
                title: m.label,
                howItWorks: m.description.isNotEmpty ? [m.description] : [],
              ),
            )
            .toList(),
        additionalNotes: rules.additionalNotes,
      );
    }

    return PkConfig(modes: modes, timeOptions: timeOptions, rules: rules);
  }

  Map<String, dynamic> toJson() {
    return {
      'pk_modes': modes.map((e) => e.toJson()).toList(),
      'pk_times_option': timeOptions.map((e) => e.toJson()).toList(),
      'rules': {
        'pk_info': {
          'what_is_pk': rules.whatIsPk,
          'who_can_start': rules.whoCanStart,
        },
        'pk_modes': rules.modeRules
            .map(
              (r) => {
                'mode': r.mode,
                'title': r.title,
                'how_it_works': r.howItWorks,
              },
            )
            .toList(),
        'additional_notes': rules.additionalNotes,
      },
    };
  }

  static PkConfig get defaultConfig => PkConfig(
    rules: PkRules.defaultRules,
    modes: const [
      PkMode(
        id: 1,
        status: 2,
        code: '1V1',
        label: '1 vs 1 PK',
        description: 'Two users compete individually',
        isActive: 1,
        createdAt: '',
        updatedAt: '',
      ),
      PkMode(
        id: 2,
        status: 4,
        code: '4V4',
        label: '4 vs 4 PK',
        description: 'Two teams compete with 4 members each',
        isActive: 1,
        createdAt: '',
        updatedAt: '',
      ),
    ],
    timeOptions: const [
      PkTimeOption(
        id: 1,
        durationMinutes: 5,
        label: '5 mins',
        isActive: 1,
        createdAt: '',
        updatedAt: '',
      ),
      PkTimeOption(
        id: 2,
        durationMinutes: 10,
        label: '10 mins',
        isActive: 1,
        createdAt: '',
        updatedAt: '',
      ),
      PkTimeOption(
        id: 3,
        durationMinutes: 30,
        label: '30 mins',
        isActive: 1,
        createdAt: '',
        updatedAt: '',
      ),
    ],
  );
}

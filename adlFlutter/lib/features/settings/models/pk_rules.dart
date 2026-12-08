/// PK rules from config - pk_info, pk_modes (with how_it_works), additional_notes
class PkRules {
  final String whatIsPk;
  final String whoCanStart;
  final List<PkModeRule> modeRules;
  final List<String> additionalNotes;

  const PkRules({
    required this.whatIsPk,
    required this.whoCanStart,
    required this.modeRules,
    required this.additionalNotes,
  });

  factory PkRules.fromJson(Map<String, dynamic> json) {
    final pkInfo = json['pk_info'] as Map<String, dynamic>? ?? {};
    final rawModesRaw = json['pk_modes'] ?? json['pkModes'];
    final rawModes = rawModesRaw is List ? List<dynamic>.from(rawModesRaw) : <dynamic>[];
    final rawNotesRaw = json['additional_notes'] ?? json['additionalNotes'];
    final rawNotes = rawNotesRaw is List ? List<dynamic>.from(rawNotesRaw) : <dynamic>[];

    final modeRules = rawModes
        .whereType<Map>()
        .map((e) => PkModeRule.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    final noteStrings =
        List<String>.from(rawNotes.map((e) => e?.toString() ?? ''));
    final additionalNotes = noteStrings.where((s) => s.isNotEmpty).toList();

    return PkRules(
      whatIsPk: pkInfo['what_is_pk'] ?? pkInfo['whatIsPk'] as String? ?? '',
      whoCanStart: pkInfo['who_can_start'] ?? pkInfo['whoCanStart'] as String? ?? '',
      modeRules: modeRules,
      additionalNotes: additionalNotes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pk_info': {
        'what_is_pk': whatIsPk,
        'who_can_start': whoCanStart,
      },
      'pk_modes': modeRules
          .map((r) => {
                'mode': r.mode,
                'title': r.title,
                'how_it_works': r.howItWorks,
              })
          .toList(),
      'additional_notes': additionalNotes,
    };
  }

  static PkRules get defaultRules => const PkRules(
        whatIsPk:
            'PK is a competition mode where users or teams compete by receiving gifts during a fixed time. The winner is decided based on the total gift value.',
        whoCanStart: 'Only the room owner or room admin can start a PK.',
        modeRules: [
          PkModeRule(
            mode: '1V1',
            title: 'One vs One PK (1V1)',
            howItWorks: [
              'The room owner or admin selects two users from the room.',
              'Both users must accept the PK invitation to start.',
              'Once PK starts, both users receive gifts from audience members.',
              'The user who receives the higher total gift value wins the PK.',
            ],
          ),
          PkModeRule(
            mode: '4V4',
            title: 'Four vs Four PK (4V4)',
            howItWorks: [
              'The room owner or admin starts the PK.',
              'Participants are automatically divided into two teams: Red Team and Blue Team.',
              'Each team has 4 members.',
              'Once PK starts, teams receive gifts from audience members.',
              'The team with the higher total gift value wins the PK.',
            ],
          ),
        ],
        additionalNotes: [
          'PK results are decided only by gift value.',
          'PK mode works the same on all devices.',
          'PK mode has no relation to iPhone or Google platforms.',
        ],
      );
}

/// PK mode rule with how_it_works steps (from rules.pk_modes)
class PkModeRule {
  final String mode;
  final String title;
  final List<String> howItWorks;

  const PkModeRule({
    required this.mode,
    required this.title,
    required this.howItWorks,
  });

  factory PkModeRule.fromJson(Map<String, dynamic> json) {
    final rawSteps = json['how_it_works'] ?? json['howItWorks'] as List<dynamic>? ?? [];
    final steps = rawSteps is List ? rawSteps : <dynamic>[];
    return PkModeRule(
      mode: json['mode'] as String? ?? '',
      title: json['title'] as String? ?? '',
      howItWorks: List<String>.from(steps.map((e) => e.toString())),
    );
  }
}

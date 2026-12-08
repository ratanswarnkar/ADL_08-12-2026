class AgencyDashboard {
  final int status;
  final String agencyStatus;
  final DashboardPersonal personal;
  final DashboardAgency agency;
  final DashboardWallet wallet;
  final DashboardMonthlyEarnings monthlyEarnings;
  final int rewards;
  final int pendingWithdrawals;
  final int? ranking;
  final Map<String, dynamic>? currentTarget;
  final Map<String, dynamic>? latestTargetProgress;

  const AgencyDashboard({
    required this.status,
    required this.agencyStatus,
    required this.personal,
    required this.agency,
    required this.wallet,
    required this.monthlyEarnings,
    required this.rewards,
    required this.pendingWithdrawals,
    this.ranking,
    this.currentTarget,
    this.latestTargetProgress,
  });

  bool isOwnedBy(int? userId) {
    if (userId == null) return false;
    return agency.owner.id == userId;
  }

  factory AgencyDashboard.fromJson(Map<String, dynamic> json) {
    final agencyJson = (json['agency'] as Map<String, dynamic>?) ?? const {};
    final agencyOwnerJson =
        (json['agency_owner'] as Map<String, dynamic>?) ?? const {};
    final members = _asInt(json['members']);
    final monthlyEarningsJson =
        (json['monthly_earnings'] as Map<String, dynamic>?) ?? const {};
    final walletJson = (json['wallet'] as Map<String, dynamic>?) ?? const {};
    final rewards = _asInt(json['rewards']);
    final agencyStatus = (agencyJson['status'] ?? json['status'] ?? '')
        .toString();

    return AgencyDashboard(
      status: _asInt(
        json['status'] ??
            (agencyStatus.toLowerCase() == 'active' ||
                    agencyStatus.toLowerCase() == 'approved'
                ? 1
                : 0),
      ),
      agencyStatus: agencyStatus,
      personal: DashboardPersonal.fromJson(
        (json['personal'] as Map<String, dynamic>?) ?? const {},
      ),
      agency: DashboardAgency.fromJson({
        ...agencyJson,
        'agency_id': agencyJson['agency_id'] ?? agencyJson['id'],
        'owner': agencyJson['owner'] ??
            {
              'id': agencyOwnerJson['id'] ??
                  agencyJson['owner_user_id'] ??
                  agencyJson['owner_id'],
              'name': agencyOwnerJson['name'] ??
                  agencyOwnerJson['username'] ??
                  agencyJson['agency_name'] ??
                  '',
              'image': agencyOwnerJson['avatar_url'] ??
                  agencyJson['owner_avatar'] ??
                  '',
              'username': agencyOwnerJson['username'],
              'phone': agencyOwnerJson['phone'],
            },
        'totalAnchors': json['totalAnchors'] ?? members,
        'totalEnergy': json['totalEnergy'] ?? rewards,
        'totalEarning':
            json['totalEarning'] ?? monthlyEarningsJson['agency_income'],
        'hosts': json['hosts'] ?? const [],
        'hostEarnings': json['hostEarnings'] ?? const [],
      }),
      wallet: DashboardWallet.fromJson(walletJson),
      monthlyEarnings: DashboardMonthlyEarnings.fromJson(monthlyEarningsJson),
      rewards: rewards,
      pendingWithdrawals: _asInt(json['pending_withdrawals']),
      ranking: _asIntOrNull(json['ranking']),
      currentTarget: json['current_target'] is Map<String, dynamic>
          ? json['current_target'] as Map<String, dynamic>
          : null,
      latestTargetProgress:
          json['latest_target_progress'] is Map<String, dynamic>
          ? json['latest_target_progress'] as Map<String, dynamic>
          : null,
    );
  }
}

class DashboardWallet {
  final String availableBalance;
  final String holdBalance;
  final String totalIncome;
  final String totalWithdraw;

  const DashboardWallet({
    required this.availableBalance,
    required this.holdBalance,
    required this.totalIncome,
    required this.totalWithdraw,
  });

  factory DashboardWallet.fromJson(Map<String, dynamic> json) {
    return DashboardWallet(
      availableBalance: _asMoney(json['available_balance']),
      holdBalance: _asMoney(json['hold_balance']),
      totalIncome: _asMoney(json['total_income']),
      totalWithdraw: _asMoney(json['total_withdraw']),
    );
  }
}

class DashboardMonthlyEarnings {
  final String agencyIncome;
  final String agencyIncomeSuperbeans;
  final String agencyIncomeDollar;
  final String hostIncome;
  final String hostIncomeSuperbeans;
  final String hostIncomeDollar;
  final String superbeansRate;

  const DashboardMonthlyEarnings({
    required this.agencyIncome,
    required this.agencyIncomeSuperbeans,
    required this.agencyIncomeDollar,
    required this.hostIncome,
    required this.hostIncomeSuperbeans,
    required this.hostIncomeDollar,
    required this.superbeansRate,
  });

  factory DashboardMonthlyEarnings.fromJson(Map<String, dynamic> json) {
    return DashboardMonthlyEarnings(
      agencyIncome: _asMoney(json['agency_income']),
      agencyIncomeSuperbeans: _asMoney(json['agency_income_superbeans']),
      agencyIncomeDollar: _asMoney(json['agency_income_dollar']),
      hostIncome: _asMoney(json['host_income']),
      hostIncomeSuperbeans: _asMoney(json['host_income_superbeans']),
      hostIncomeDollar: _asMoney(json['host_income_dollar']),
      superbeansRate: _asMoney(json['superbeans_rate']),
    );
  }
}

class DashboardPersonal {
  final DashboardToday today;
  final DashboardWeek week;

  const DashboardPersonal({required this.today, required this.week});

  factory DashboardPersonal.fromJson(Map<String, dynamic> json) {
    return DashboardPersonal(
      today: DashboardToday.fromJson(
        (json['today'] as Map<String, dynamic>?) ?? const {},
      ),
      week: DashboardWeek.fromJson(
        (json['week'] as Map<String, dynamic>?) ?? const {},
      ),
    );
  }
}

class DashboardToday {
  final int energyPoints;
  final int workingMinutes;

  const DashboardToday({
    required this.energyPoints,
    required this.workingMinutes,
  });

  factory DashboardToday.fromJson(Map<String, dynamic> json) {
    return DashboardToday(
      energyPoints: _asInt(json['energy_points']),
      workingMinutes: _asInt(json['working_minutes']),
    );
  }
}

class DashboardWeek {
  final int energy;
  final int minutes;

  const DashboardWeek({required this.energy, required this.minutes});

  factory DashboardWeek.fromJson(Map<String, dynamic> json) {
    return DashboardWeek(
      energy: _asInt(json['energy']),
      minutes: _asInt(json['minutes']),
    );
  }
}

class DashboardAgency {
  final int agencyId;
  final String agencyName;
  final String agencyCode;
  final String status;
  final String commissionPercentage;
  final DashboardOwner owner;
  final int totalAnchors;
  final int totalEnergy;
  final int totalEarning;
  final List<DashboardHost> hosts;
  final List<DashboardHostEarning> hostEarnings;

  const DashboardAgency({
    required this.agencyId,
    required this.agencyName,
    required this.agencyCode,
    required this.status,
    required this.commissionPercentage,
    required this.owner,
    required this.totalAnchors,
    required this.totalEnergy,
    required this.totalEarning,
    required this.hosts,
    required this.hostEarnings,
  });

  factory DashboardAgency.fromJson(Map<String, dynamic> json) {
    return DashboardAgency(
      agencyId: _asInt(json['agency_id'] ?? json['id']),
      agencyName: (json['agency_name'] ?? '').toString(),
      agencyCode: (json['agency_code'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      commissionPercentage: _asMoney(json['commission_percentage']),
      owner: DashboardOwner.fromJson(
        (json['owner'] as Map<String, dynamic>?) ?? const {},
      ),
      totalAnchors: _asInt(json['totalAnchors']),
      totalEnergy: _asInt(json['totalEnergy']),
      totalEarning: _asInt(json['totalEarning']),
      hosts: ((json['hosts'] as List?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(DashboardHost.fromJson)
          .toList(),
      hostEarnings: ((json['hostEarnings'] as List?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(DashboardHostEarning.fromJson)
          .toList(),
    );
  }
}

class DashboardOwner {
  final int id;
  final String name;
  final String image;
  final String? username;
  final String? phone;

  const DashboardOwner({
    required this.id,
    required this.name,
    required this.image,
    this.username,
    this.phone,
  });

  factory DashboardOwner.fromJson(Map<String, dynamic> json) {
    return DashboardOwner(
      id: _asInt(json['id']),
      name: (json['name'] ?? json['username'] ?? '').toString(),
      image: (json['image'] ?? json['avatar_url'] ?? '').toString(),
      username: json['username']?.toString(),
      phone: json['phone']?.toString(),
    );
  }
}

class DashboardHost {
  final int id;
  final String name;
  final String image;

  const DashboardHost({
    required this.id,
    required this.name,
    required this.image,
  });

  factory DashboardHost.fromJson(Map<String, dynamic> json) {
    return DashboardHost(
      id: _asInt(json['id'] ?? json['userId']),
      name: (json['name'] ?? json['username'] ?? '').toString(),
      image: (json['image'] ?? json['avatar_url'] ?? '').toString(),
    );
  }
}

class DashboardHostEarning {
  final int hostId;
  final String hostName;
  final String image;
  final int earning;

  const DashboardHostEarning({
    required this.hostId,
    required this.hostName,
    required this.image,
    required this.earning,
  });

  factory DashboardHostEarning.fromJson(Map<String, dynamic> json) {
    return DashboardHostEarning(
      hostId: _asInt(json['hostId'] ?? json['id']),
      hostName: (json['hostName'] ?? json['name'] ?? '').toString(),
      image: (json['image'] ?? json['avatar_url'] ?? '').toString(),
      earning: _asInt(json['earning'] ?? json['totalEarning']),
    );
  }
}

int _asInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) {
    return int.tryParse(value) ?? double.tryParse(value)?.toInt() ?? 0;
  }
  return 0;
}

int? _asIntOrNull(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

String _asMoney(dynamic value) {
  if (value == null) return '0.00';
  if (value is num) return value.toStringAsFixed(2);
  final raw = value.toString().trim();
  if (raw.isEmpty) return '0.00';
  final parsed = double.tryParse(raw);
  if (parsed == null) return raw;
  return parsed.toStringAsFixed(2);
}

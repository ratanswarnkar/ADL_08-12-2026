class AgencyLeaderboardEntry {
  final int rank;
  final int agencyId;
  final String agencyName;
  final String status;
  final String ownerName;
  final String ownerImage;
  final int totalHosts;
  final String totalEarningRaw;
  final double totalEarning;

  const AgencyLeaderboardEntry({
    required this.rank,
    required this.agencyId,
    required this.agencyName,
    required this.status,
    required this.ownerName,
    required this.ownerImage,
    required this.totalHosts,
    required this.totalEarningRaw,
    required this.totalEarning,
  });

  factory AgencyLeaderboardEntry.fromJson(Map<String, dynamic> json) {
    final rankRaw = json['rank'];
    final idRaw = json['id'] ?? json['agency_id'];
    final hostRaw = json['total_hosts'];
    final earningRaw = (json['total_earning'] ?? '0').toString();

    return AgencyLeaderboardEntry(
      rank: rankRaw is int ? rankRaw : int.tryParse('$rankRaw') ?? 0,
      agencyId: idRaw is int ? idRaw : int.tryParse('$idRaw') ?? 0,
      agencyName: (json['agency_name'] ?? '').toString().trim(),
      status: (json['status'] ?? '').toString().trim(),
      ownerName: (json['owner_name'] ?? '').toString().trim(),
      ownerImage: (json['owner_image'] ?? '').toString().trim(),
      totalHosts: hostRaw is int ? hostRaw : int.tryParse('$hostRaw') ?? 0,
      totalEarningRaw: earningRaw,
      totalEarning: double.tryParse(earningRaw) ?? 0,
    );
  }
}

class AgencyLeaderboardPage {
  final List<AgencyLeaderboardEntry> entries;
  final int page;
  final int limit;
  final int total;
  final int totalPages;
  final bool hasMore;

  const AgencyLeaderboardPage({
    required this.entries,
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
    required this.hasMore,
  });
}

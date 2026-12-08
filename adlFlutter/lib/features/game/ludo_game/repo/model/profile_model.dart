
class ProfileModel {
  ProfileModel({
    required this.id,
    required this.username,
    required this.mobile,
    required this.avatar,
    required this.coins,
    required this.wallet,
    required this.createdAt,
    required this.stats,
    required this.avatars,
  });

  final int? id;
  final String? username;
  final String? mobile;
  final String? avatar;
  final dynamic coins;
  final String? wallet;
  final DateTime? createdAt;
  final Stats? stats;
  final List<Avatar> avatars;

  factory ProfileModel.fromJson(Map<String, dynamic> json){
    return ProfileModel(
      id: json["id"],
      username: json["username"],
      mobile: json["mobile"],
      avatar: json["avatar"],
      coins: json["coins"],
      wallet: json["wallet"],
      createdAt: DateTime.tryParse(json["created_at"] ?? ""),
      stats: json["stats"] == null ? null : Stats.fromJson(json["stats"]),
      avatars: json["avatars"] == null ? [] : List<Avatar>.from(json["avatars"]!.map((x) => Avatar.fromJson(x))),
    );
  }

}

class Avatar {
  Avatar({
    required this.id,
    required this.name,
    required this.avatar,
    required this.price,
    required this.isDefault,
    required this.isSelected,
  });

  final int? id;
  final String? name;
  final String? avatar;
  final dynamic price;
  final int? isDefault;
  final int? isSelected;

  factory Avatar.fromJson(Map<String, dynamic> json){
    return Avatar(
      id: json["id"],
      name: json["name"],
      avatar: json["avatar"],
      price: json["price"],
      isDefault: json["is_default"],
      isSelected: json["is_selected"],
    );
  }

}

class Stats {
  Stats({
    required this.totalPlayed,
    required this.totalWon,
    required this.totalLost,
    required this.winRate,
    required this.level,
  });

  final dynamic totalPlayed;
  final dynamic totalWon;
  final dynamic totalLost;
  final dynamic winRate;
  final dynamic level;

  factory Stats.fromJson(Map<String, dynamic> json){
    return Stats(
      totalPlayed: json["total_played"],
      totalWon: json["total_won"],
      totalLost: json["total_lost"],
      winRate: json["win_rate"],
      level: json["level"],
    );
  }

}

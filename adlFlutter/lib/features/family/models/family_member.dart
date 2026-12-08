import 'family.dart';

class FamilyMember {
  final int id;
  final String name;
  final String? avatarUrl;
  final String? familyTag;
  final double exp;
  final int rank;
  final String? countryFlag;

  FamilyMember({
    required this.id,
    required this.name,
    this.avatarUrl,
    this.familyTag,
    required this.exp,
    required this.rank,
    this.countryFlag,
  });

  /// Map from Family (API model) to FamilyMember (UI model)
  factory FamilyMember.fromFamily(Family family, int rank) {
    return FamilyMember(
      id: family.id,
      name: family.name,
      avatarUrl: family.logo,
      familyTag: family.ownerName.isNotEmpty ? family.ownerName : 'Lvl ${family.level}',
      exp: family.expPoints.toDouble(),
      rank: rank,
      countryFlag: null,
    );
  }

  factory FamilyMember.fromJson(Map<String, dynamic> json) {
    return FamilyMember(
      id: json['id'] as int,
      name: json['name'] as String,
      avatarUrl: json['avatar_url'] as String?,
      familyTag: json['family_tag'] as String?,
      exp: (json['exp'] as num?)?.toDouble() ?? 0.0,
      rank: json['rank'] as int? ?? 0,
      countryFlag: json['country_flag'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'avatar_url': avatarUrl,
      'family_tag': familyTag,
      'exp': exp,
      'rank': rank,
      'country_flag': countryFlag,
    };
  }
}

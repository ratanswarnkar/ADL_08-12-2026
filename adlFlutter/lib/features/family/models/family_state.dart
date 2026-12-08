import 'family_member.dart';

enum FamilyStatus { initial, loading, loaded, error }

class FamilyState {
  final FamilyStatus status;
  final List<FamilyMember> families;
  final String? errorMessage;

  const FamilyState({
    this.status = FamilyStatus.initial,
    this.families = const [],
    this.errorMessage,
  });

  FamilyState copyWith({
    FamilyStatus? status,
    List<FamilyMember>? families,
    String? errorMessage,
  }) {
    return FamilyState(
      status: status ?? this.status,
      families: families ?? this.families,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  List<FamilyMember> get topThree {
    return families.take(3).toList();
  }

  List<FamilyMember> get restOfFamilies {
    return families.skip(3).toList();
  }
}

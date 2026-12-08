import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/features/family/models/family_members_response.dart';
import 'package:grandMastii/features/family/repository/family_members_repository.dart';

final _familyMembersRepositoryProvider = Provider<FamilyMembersRepository>((ref) {
  return FamilyMembersRepository();
});

final familyMembersProvider =
    FutureProvider.family<FamilyMembersData?, int>((ref, familyId) async {
  final repository = ref.read(_familyMembersRepositoryProvider);
  final response = await repository.fetchFamilyMembers(familyId);

  if (!response.isSuccess || response.data == null) {
    return null;
  }

  return response.data!.data;
});

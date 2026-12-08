import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandMastii/features/family/models/family_history_response.dart';
import 'package:grandMastii/features/family/repository/family_history_repository.dart';

final _familyHistoryRepositoryProvider = Provider<FamilyHistoryRepository>((ref) {
  return FamilyHistoryRepository();
});

final familyHistoryProvider =
    FutureProvider.family<List<FamilyHistoryItem>?, int>((ref, familyId) async {
  final repository = ref.read(_familyHistoryRepositoryProvider);
  final response = await repository.getFamilyHistory(familyId);

  if (!response.isSuccess || response.data == null) {
    return null;
  }

  return response.data!.data;
});

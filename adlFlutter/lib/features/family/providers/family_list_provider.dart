import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/family.dart';
import '../repository/family_list_repository.dart';

/// Provider for FamilyListRepository
final familyListRepositoryProvider = Provider<FamilyListRepository>((ref) {
  return FamilyListRepository();
});

/// Result: (families, errorMessage). When API fails, errorMessage is set.
typedef FamilyListResult = ({List<Family> families, String? errorMessage});

/// Async provider for family list - fetches data when invoked
final familyListProvider =
    FutureProvider.autoDispose<FamilyListResult>((ref) async {
  final repository = ref.watch(familyListRepositoryProvider);
  final response = await repository.fetchFamilyList();

  if (response.isSuccess && response.data != null) {
    return (families: response.data!.data, errorMessage: null);
  } else {
    return (
      families: <Family>[],
      errorMessage: response.error?.message ?? 'Failed to load family list',
    );
  }
});

/// Provider to force refresh family list (call ref.invalidate to refresh)
final familyListRefreshProvider =
    StateProvider.autoDispose<int>((ref) => 0);

/// Combined provider that refetches when refresh is triggered
final familyListWithRefreshProvider =
    FutureProvider.autoDispose<FamilyListResult>((ref) async {
  ref.watch(familyListRefreshProvider);
  final repository = ref.watch(familyListRepositoryProvider);
  final response = await repository.fetchFamilyList();

  if (response.isSuccess && response.data != null) {
    return (families: response.data!.data, errorMessage: null);
  } else {
    return (
      families: <Family>[],
      errorMessage: response.error?.message ?? 'Failed to load family list',
    );
  }
});

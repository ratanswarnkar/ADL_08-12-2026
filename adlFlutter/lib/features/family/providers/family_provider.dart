import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:state_notifier/state_notifier.dart';
import '../models/family_member.dart';
import '../models/family_state.dart';

class FamilyController extends StateNotifier<FamilyState> {
  FamilyController() : super(const FamilyState()) {
    _initialize();
  }

  Future<void> _initialize() async {
    await loadFamilies();
  }

  Future<void> loadFamilies() async {
    state = state.copyWith(status: FamilyStatus.loading);

    try {
      await Future.delayed(const Duration(milliseconds: 500));

      final families = <FamilyMember>[];

      state = state.copyWith(
        status: FamilyStatus.loaded,
        families: families,
        errorMessage: null,
      );
    } catch (e) {
      state = state.copyWith(
        status: FamilyStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> refreshFamilies() async {
    await loadFamilies();
  }
}

// Providers
final familyControllerProvider =
    StateNotifierProvider<FamilyController, FamilyState>(
  (ref) => FamilyController(),
);

final familiesProvider = Provider<List<FamilyMember>>((ref) {
  final state = ref.watch(familyControllerProvider);
  return state.families;
});

final topThreeFamiliesProvider = Provider<List<FamilyMember>>((ref) {
  final state = ref.watch(familyControllerProvider);
  return state.topThree;
});

final restOfFamiliesProvider = Provider<List<FamilyMember>>((ref) {
  final state = ref.watch(familyControllerProvider);
  return state.restOfFamilies;
});

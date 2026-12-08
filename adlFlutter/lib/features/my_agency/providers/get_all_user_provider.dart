


import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:grandMastii/features/my_agency/controllers/get_all_user_controller.dart';
import 'package:grandMastii/features/my_agency/state/get_all_user_state.dart';

final getAllUserControllerProvider =
StateNotifierProvider<GetAllUserController, GetAllUserState>(
      (ref) => GetAllUserController(),
);

final getAllUserListProvider = Provider((ref) {
  final state = ref.watch(getAllUserControllerProvider);
  return state.users;
});
import 'package:state_notifier/state_notifier.dart';
import '../repository/get_all_user_repo.dart';
import '../state/get_all_user_state.dart';

class GetAllUserController extends StateNotifier<GetAllUserState> {
  final GetAllUserRepository _repository = GetAllUserRepository();

  GetAllUserController() : super(const GetAllUserState());

  Future<void> fetchUsers() async {
    state = state.copyWith(status: GetAllUserStatus.loading);

    final response = await _repository.getAllUsers();

    if (response.data != null) {
      state = state.copyWith(
        status: GetAllUserStatus.loaded,
        users: response.data!,
      );
    } else {
      state = state.copyWith(
        status: GetAllUserStatus.error,
        errorMessage: response.error?.message ?? 'Something went wrong',
      );
    }
  }
}
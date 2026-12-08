import '../models/get_all_user_model.dart';

enum GetAllUserStatus { initial, loading, loaded, error }

class GetAllUserState {
  final GetAllUserStatus status;
  final List<GetAllUserModel> users;
  final String? errorMessage;

  const GetAllUserState({
    this.status = GetAllUserStatus.initial,
    this.users = const [],
    this.errorMessage,
  });

  GetAllUserState copyWith({
    GetAllUserStatus? status,
    List<GetAllUserModel>? users,
    String? errorMessage,
  }) {
    return GetAllUserState(
      status: status ?? this.status,
      users: users ?? this.users,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
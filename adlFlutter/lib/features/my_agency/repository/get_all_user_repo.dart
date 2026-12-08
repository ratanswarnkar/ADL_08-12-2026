import 'package:grandMastii/core/api/models/api_response.dart';
import '../data_source/get_all_user_deta_source.dart';
import '../models/get_all_user_model.dart';


class GetAllUserRepository {
  final GetAllUserDataSource _dataSource = GetAllUserDataSource();

  Future<ApiResponse<List<GetAllUserModel>>> getAllUsers() async {
    final response = await _dataSource.getAllUsers();

    if ( response.data != null) {
      final userList = response.data!['data']?['userlist'] as List? ?? [];

      final users = userList
          .map((e) => GetAllUserModel.fromJson(e))
          .toList();

      return ApiResponse.success(users);
    } else {
      return ApiResponse.error(response.error!);
    }
  }
}
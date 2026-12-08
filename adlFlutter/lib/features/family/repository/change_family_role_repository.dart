import 'package:grandMastii/core/api/models/api_response.dart';
import 'package:grandMastii/features/family/data_source/change_family_role_remote_data_source.dart';
import 'package:grandMastii/features/family/models/change_family_role_request.dart';
import 'package:grandMastii/features/family/models/change_family_role_response.dart';

class ChangeFamilyRoleRepository {
  final ChangeFamilyRoleRemoteDataSource _remoteDataSource =
      ChangeFamilyRoleRemoteDataSource();

  Future<ApiResponse<ChangeFamilyRoleResponse>> changeRole(
    ChangeFamilyRoleRequest request,
  ) {
    return _remoteDataSource.changeRole(request);
  }
}

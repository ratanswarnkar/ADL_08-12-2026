import 'package:grandMastii/core/api/models/api_response.dart';
import 'package:grandMastii/features/family/data_source/add_family_member_remote_data_source.dart';
import 'package:grandMastii/features/family/models/add_family_member_request.dart';
import 'package:grandMastii/features/family/models/add_family_member_response.dart';

class AddFamilyMemberRepository {
  final AddFamilyMemberRemoteDataSource _remoteDataSource =
      AddFamilyMemberRemoteDataSource();

  /// Add a member to a family
  Future<ApiResponse<AddFamilyMemberResponse>> addFamilyMember(
    AddFamilyMemberRequest request,
  ) async {
    return _remoteDataSource.addFamilyMember(request);
  }
}

import 'package:grandMastii/core/api/models/api_response.dart';
import 'package:grandMastii/features/family/data_source/remove_family_member_remote_data_source.dart';
import 'package:grandMastii/features/family/models/remove_family_member_request.dart';
import 'package:grandMastii/features/family/models/remove_family_member_response.dart';

class RemoveFamilyMemberRepository {
  final RemoveFamilyMemberRemoteDataSource _remoteDataSource =
      RemoveFamilyMemberRemoteDataSource();

  Future<ApiResponse<RemoveFamilyMemberResponse>> removeMember(
    RemoveFamilyMemberRequest request,
  ) {
    return _remoteDataSource.removeMember(request);
  }
}

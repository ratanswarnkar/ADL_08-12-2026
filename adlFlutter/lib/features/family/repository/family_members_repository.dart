import 'package:grandMastii/core/api/models/api_response.dart';
import 'package:grandMastii/features/family/data_source/family_members_remote_data_source.dart';
import 'package:grandMastii/features/family/models/family_members_response.dart';

class FamilyMembersRepository {
  final FamilyMembersRemoteDataSource _remoteDataSource =
      FamilyMembersRemoteDataSource();

  Future<ApiResponse<FamilyMembersResponse>> fetchFamilyMembers(
    int familyId,
  ) {
    return _remoteDataSource.getFamilyMembers(familyId);
  }
}

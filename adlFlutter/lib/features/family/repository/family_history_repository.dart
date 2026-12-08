import 'package:grandMastii/core/api/models/api_response.dart';
import 'package:grandMastii/features/family/data_source/family_history_remote_data_source.dart';
import 'package:grandMastii/features/family/models/family_history_response.dart';

class FamilyHistoryRepository {
  final FamilyHistoryRemoteDataSource _remoteDataSource =
      FamilyHistoryRemoteDataSource();

  Future<ApiResponse<FamilyHistoryResponse>> getFamilyHistory(
    int familyId,
  ) {
    return _remoteDataSource.getFamilyHistory(familyId);
  }
}

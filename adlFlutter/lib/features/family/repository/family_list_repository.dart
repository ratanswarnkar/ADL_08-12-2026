import 'package:grandMastii/core/api/models/api_response.dart';
import '../data_source/family_list_remote_data_source.dart';
import '../models/family_list_response.dart';

class FamilyListRepository {
  final FamilyListRemoteDataSource _remoteDataSource =
      FamilyListRemoteDataSource();

  /// Fetch family list from API
  Future<ApiResponse<FamilyListResponse>> fetchFamilyList() async {
    return _remoteDataSource.getFamilyList();
  }
}

import 'package:grandMastii/core/api/models/api_response.dart';
import 'package:grandMastii/features/family/data_source/create_family_remote_data_source.dart';
import 'package:grandMastii/features/family/models/create_family_request.dart';
import 'package:grandMastii/features/family/models/create_family_response.dart';

class CreateFamilyRepository {
  final CreateFamilyRemoteDataSource _remoteDataSource =
      CreateFamilyRemoteDataSource();

  /// Create a new family
  Future<ApiResponse<CreateFamilyResponse>> createFamily(
    CreateFamilyRequest request,
  ) async {
    return _remoteDataSource.createFamily(request);
  }
}

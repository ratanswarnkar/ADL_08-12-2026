import 'package:grandMastii/core/api/models/api_response.dart';
import 'package:grandMastii/features/profile/data_source/add_profile_backgrounds_remote_data_source.dart';
import 'package:grandMastii/features/profile/models/add_profile_backgrounds_request.dart';
import 'package:grandMastii/features/profile/models/add_profile_backgrounds_response.dart';

class AddProfileBackgroundsRepository {
  final AddProfileBackgroundsRemoteDataSource _remoteDataSource =
      AddProfileBackgroundsRemoteDataSource();

  /// Add profile background images for a user
  Future<ApiResponse<AddProfileBackgroundsResponse>> addProfileBackgrounds(
    AddProfileBackgroundsRequest request,
  ) async {
    return _remoteDataSource.addProfileBackgrounds(request);
  }
}

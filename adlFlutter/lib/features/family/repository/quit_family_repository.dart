import 'package:grandMastii/core/api/models/api_response.dart';
import 'package:grandMastii/features/family/data_source/quit_family_remote_data_source.dart';
import 'package:grandMastii/features/family/models/quit_family_request.dart';
import 'package:grandMastii/features/family/models/quit_family_response.dart';

class QuitFamilyRepository {
  final QuitFamilyRemoteDataSource _remoteDataSource =
      QuitFamilyRemoteDataSource();

  /// Quit / leave a family
  Future<ApiResponse<QuitFamilyResponse>> quitFamily(
    QuitFamilyRequest request,
  ) async {
    return _remoteDataSource.quitFamily(request);
  }
}

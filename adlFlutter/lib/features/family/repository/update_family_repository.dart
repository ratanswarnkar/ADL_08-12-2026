import 'package:grandMastii/core/api/models/api_response.dart';
import 'package:grandMastii/features/family/data_source/update_family_remote_data_source.dart';
import 'package:grandMastii/features/family/models/update_family_announcement_request.dart';
import 'package:grandMastii/features/family/models/update_family_request.dart';
import 'package:grandMastii/features/family/models/update_family_response.dart';

class UpdateFamilyRepository {
  final UpdateFamilyRemoteDataSource _remoteDataSource =
      UpdateFamilyRemoteDataSource();

  Future<ApiResponse<UpdateFamilyResponse>> updateFamily(
    UpdateFamilyRequest request,
  ) async {
    return _remoteDataSource.updateFamily(request);
  }

  Future<ApiResponse<UpdateFamilyResponse>> updateFamilyAnnouncement(
    UpdateFamilyAnnouncementRequest request,
  ) async {
    return _remoteDataSource.updateFamilyAnnouncement(request);
  }
}


import '../../../../core/api/models/api_response.dart';
import '../data_source/agency_remote_data_source.dart';
import '../models/agency.dart';
import '../models/agency_dashboard.dart';
import '../models/agency_leaderboard_entry.dart';
import '../models/agency_level.dart';
import '../models/agency_member.dart';
import '../models/agency_registration.dart';

class AgencyRepository {
  final AgencyRemoteDataSource _remoteDataSource = AgencyRemoteDataSource();

  Future<ApiResponse<Map<String, dynamic>>> registerAgency(
    AgencyRegistration registration,
  ) async {
    return _remoteDataSource.registerAgency(registration);
  }

  Future<ApiResponse<Agency>> fetchAgencyDetails(int agencyId) async {
    return _remoteDataSource.fetchAgencyDetails(agencyId);
  }

  Future<ApiResponse<Map<String, dynamic>>> fetchAllAgencies({
    int page = 1,
    int limit = 10,
    String? search,
    String? status,
  }) async {
    return _remoteDataSource.fetchAllAgencies(
      page: page,
      limit: limit,
      search: search,
      status: status,
    );
  }

  Future<ApiResponse<Map<String, dynamic>>> joinAgency({
    required int userId,
    required int agencyId,
    String? type,
  }) async {
    return _remoteDataSource.joinAgency(
      userId: userId,
      agencyId: agencyId,
      type: type,
    );
  }

  Future<ApiResponse<Map<String, dynamic>>> quitAgency({
    required int userId,
    required int agencyId,
  }) async {
    return _remoteDataSource.quitAgency(
      userId: userId,
      agencyId: agencyId,
    );
  }

  Future<ApiResponse<AgencyDashboard>> fetchAgencyDashboard() async {
    return _remoteDataSource.fetchAgencyDashboard();
  }

  Future<ApiResponse<List<AgencyMember>>> fetchAgencyMembers(
    int agencyId, {
    int page = 1,
    int limit = 50,
  }) async {
    return _remoteDataSource.fetchAgencyMembers(
      agencyId,
      page: page,
      limit: limit,
    );
  }

  Future<ApiResponse<Map<String, dynamic>>> approveJoinRequest({
    required int agencyId,
    required int targetUserId,
  }) async {
    return _remoteDataSource.approveJoinRequest(
      agencyId: agencyId,
      targetUserId: targetUserId,
    );
  }

  Future<ApiResponse<Map<String, dynamic>>> removeAgencyMember({
    required int agencyId,
    required int targetUserId,
  }) async {
    return _remoteDataSource.removeAgencyMember(
      agencyId: agencyId,
      targetUserId: targetUserId,
    );
  }

  Future<ApiResponse<AgencyLeaderboardPage>> fetchAgencyLeaderboard({
    int page = 1,
    int limit = 10,
  }) async {
    return _remoteDataSource.fetchAgencyLeaderboard(
      page: page,
      limit: limit,
    );
  }

  Future<ApiResponse<AgencyLevelInfo>> fetchAgencyLevel(int agencyId) async {
    return _remoteDataSource.fetchAgencyLevel(agencyId);
  }
}

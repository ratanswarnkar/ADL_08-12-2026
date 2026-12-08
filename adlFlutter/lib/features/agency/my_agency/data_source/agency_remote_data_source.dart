import '../../../../core/api/api_client.dart';
import '../../../../core/api/api_config.dart';
import '../../../../core/api/models/api_response.dart';
import '../models/agency.dart';
import '../models/agency_dashboard.dart';
import '../models/agency_leaderboard_entry.dart';
import '../models/agency_level.dart';
import '../models/agency_member.dart';
import '../models/agency_registration.dart';

class AgencyRemoteDataSource {
  final ApiClient _apiClient = ApiClient();

  Future<ApiResponse<Map<String, dynamic>>> registerAgency(
    AgencyRegistration registration,
  ) async {
    if (!_apiClient.isInitialized) {
      await _apiClient.initialize();
    }

    return _apiClient.post<Map<String, dynamic>>(
      ApiConfig.registerAgency,
      data: registration.toJson(),
    );
  }

  Future<ApiResponse<Agency>> fetchAgencyDetails(int agencyId) async {
    if (!_apiClient.isInitialized) {
      await _apiClient.initialize();
    }

    final response = await _apiClient.get<Map<String, dynamic>>(
      ApiConfig.agencyDetails(agencyId),
    );

    if (response.isSuccess && response.data != null) {
      final raw = response.data!;
      final data = raw['data'];
      final map = data is Map<String, dynamic> ? data : raw;

      return ApiResponse.success(
        Agency.fromJson(map),
        response.statusCode,
      );
    }

    return ApiResponse.error(
      response.error ??
          const ApiError(
            message: 'Failed to fetch agency details',
            code: 'AGENCY_DETAILS_ERROR',
            statusCode: 500,
          ),
      response.statusCode,
    );
  }

  Future<ApiResponse<Map<String, dynamic>>> fetchAllAgencies({
    int page = 1,
    int limit = 10,
    String? search,
    String? status,
  }) async {
    if (!_apiClient.isInitialized) {
      await _apiClient.initialize();
    }

    final queryParameters = <String, dynamic>{
      'page': page,
      'limit': limit,
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      if (status != null && status.trim().isNotEmpty) 'status': status.trim(),
    };

    return _apiClient.get<Map<String, dynamic>>(
      ApiConfig.fetchAllAgencies,
      queryParameters: queryParameters,
    );
  }

  Future<ApiResponse<Map<String, dynamic>>> joinAgency({
    required int userId,
    required int agencyId,
    String? type,
  }) async {
    if (!_apiClient.isInitialized) {
      await _apiClient.initialize();
    }

    return _apiClient.post<Map<String, dynamic>>(
      ApiConfig.joinAgency,
      data: {
        'userId': userId,
        'agencyId': agencyId,
        if (type != null && type.isNotEmpty) 'type': type,
      },
    );
  }

  Future<ApiResponse<Map<String, dynamic>>> quitAgency({
    required int userId,
    required int agencyId,
  }) async {
    if (!_apiClient.isInitialized) {
      await _apiClient.initialize();
    }

    return _apiClient.post<Map<String, dynamic>>(
      ApiConfig.quitAgency,
      data: {
        'user_id': userId,
        'agency_id': agencyId,
      },
    );
  }

  Future<ApiResponse<AgencyDashboard>> fetchAgencyDashboard() async {
    if (!_apiClient.isInitialized) {
      await _apiClient.initialize();
    }

    final response = await _apiClient.get<Map<String, dynamic>>(
      ApiConfig.agencyDashboard,
    );

    if (response.isSuccess && response.data != null) {
      final raw = response.data!;
      final data = raw['data'];
      return ApiResponse.success(
        AgencyDashboard.fromJson(
          data is Map<String, dynamic> ? data : raw,
        ),
        response.statusCode,
      );
    }

    return ApiResponse.error(
      response.error ??
          const ApiError(
            message: 'Failed to fetch agency dashboard',
            code: 'AGENCY_DASHBOARD_ERROR',
            statusCode: 500,
          ),
      response.statusCode,
    );
  }

  Future<ApiResponse<List<AgencyMember>>> fetchAgencyMembers(
    int agencyId, {
    int page = 1,
    int limit = 50,
  }) async {
    if (!_apiClient.isInitialized) {
      await _apiClient.initialize();
    }

    final response = await _apiClient.get<Map<String, dynamic>>(
      ApiConfig.agencyMembers(agencyId),
      queryParameters: {'page': page, 'limit': limit},
    );

    if (response.isSuccess && response.data != null) {
      final listRaw = response.data!['data'];
      final members = listRaw is List
          ? listRaw
                .whereType<Map<String, dynamic>>()
                .map(AgencyMember.fromJson)
                .toList()
          : <AgencyMember>[];
      return ApiResponse.success(members, response.statusCode);
    }

    return ApiResponse.error(
      response.error ??
          const ApiError(
            message: 'Failed to fetch agency members',
            code: 'AGENCY_MEMBERS_ERROR',
            statusCode: 500,
          ),
      response.statusCode,
    );
  }

  Future<ApiResponse<Map<String, dynamic>>> approveJoinRequest({
    required int agencyId,
    required int targetUserId,
  }) async {
    if (!_apiClient.isInitialized) {
      await _apiClient.initialize();
    }

    return _apiClient.post<Map<String, dynamic>>(
      ApiConfig.agencyApproveJoin,
      data: {
        'agency_id': agencyId,
        'target_user_id': targetUserId,
      },
    );
  }

  Future<ApiResponse<Map<String, dynamic>>> removeAgencyMember({
    required int agencyId,
    required int targetUserId,
  }) async {
    if (!_apiClient.isInitialized) {
      await _apiClient.initialize();
    }

    return _apiClient.post<Map<String, dynamic>>(
      ApiConfig.agencyRemoveMember,
      data: {
        'agency_id': agencyId,
        'target_user_id': targetUserId,
      },
    );
  }

  Future<ApiResponse<AgencyLeaderboardPage>> fetchAgencyLeaderboard({
    int page = 1,
    int limit = 10,
  }) async {
    if (!_apiClient.isInitialized) {
      await _apiClient.initialize();
    }

    final response = await _apiClient.get<Map<String, dynamic>>(
      ApiConfig.agencyLeaderboard,
      queryParameters: {
        'page': page,
        'limit': limit,
      },
    );

    if (response.isSuccess && response.data != null) {
      final raw = response.data!;
      final listRaw = raw['data'];
      final entries = listRaw is List
          ? listRaw
                .whereType<Map<String, dynamic>>()
                .map(AgencyLeaderboardEntry.fromJson)
                .toList()
          : <AgencyLeaderboardEntry>[];

      entries.sort((a, b) => a.rank.compareTo(b.rank));

      final pagination = raw['pagination'];
      int parsedPage = page;
      int parsedLimit = limit;
      int total = entries.length;
      int totalPages = 1;
      bool hasMore = entries.length >= limit;

      if (pagination is Map<String, dynamic>) {
        parsedPage = pagination['page'] is int
            ? pagination['page'] as int
            : int.tryParse('${pagination['page']}') ?? page;
        parsedLimit = pagination['limit'] is int
            ? pagination['limit'] as int
            : int.tryParse('${pagination['limit']}') ?? limit;
        total = pagination['total'] is int
            ? pagination['total'] as int
            : int.tryParse('${pagination['total']}') ?? entries.length;
        totalPages = pagination['totalPages'] is int
            ? pagination['totalPages'] as int
            : int.tryParse('${pagination['totalPages']}') ?? 1;
        hasMore = parsedPage < totalPages;
      }

      return ApiResponse.success(
        AgencyLeaderboardPage(
          entries: entries,
          page: parsedPage,
          limit: parsedLimit,
          total: total,
          totalPages: totalPages,
          hasMore: hasMore,
        ),
        response.statusCode,
      );
    }

    return ApiResponse.error(
      response.error ??
          const ApiError(
            message: 'Failed to fetch agency leaderboard',
            code: 'AGENCY_LEADERBOARD_ERROR',
            statusCode: 500,
          ),
      response.statusCode,
    );
  }

  Future<ApiResponse<AgencyLevelInfo>> fetchAgencyLevel(int agencyId) async {
    if (!_apiClient.isInitialized) {
      await _apiClient.initialize();
    }

    final response = await _apiClient.get<Map<String, dynamic>>(
      ApiConfig.agencyLevel(agencyId),
    );

    if (response.isSuccess && response.data != null) {
      final raw = response.data!;
      final data = raw['data'];
      return ApiResponse.success(
        AgencyLevelInfo.fromJson(
          data is Map<String, dynamic> ? data : raw,
        ),
        response.statusCode,
      );
    }

    return ApiResponse.error(
      response.error ??
          const ApiError(
            message: 'Failed to fetch agency level',
            code: 'AGENCY_LEVEL_ERROR',
            statusCode: 500,
          ),
      response.statusCode,
    );
  }
}

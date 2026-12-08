import 'package:grandMastii/core/api/services/token_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import 'api_config.dart';
import 'error_handler_service.dart';
import 'models/api_response.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/cache_interceptor.dart';
import 'interceptors/connectivity_interceptor.dart';
import 'services/socket_service.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  ApiClient._internal();

  static ApiClient get instance => _instance;

  late Dio _dio;
  late AuthInterceptor _authInterceptor;
  final Logger _logger = Logger();
  final TokenService _tokenService = TokenService();
  final SocketService _socketService = SocketService();
  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    _dio = Dio();
    await _setupDio();
    _isInitialized = true;
  }

  Future<void> _setupDio() async {
    _dio.options.baseUrl = ApiConfig.baseUrlByEnvironment;
    _dio.options.connectTimeout = ApiConfig.connectTimeout;
    _dio.options.receiveTimeout = ApiConfig.receiveTimeout;
    _dio.options.headers = ApiConfig.defaultHeaders;

    // Add Connectivity Interceptor FIRST to check internet before any request
    _dio.interceptors.add(ConnectivityInterceptor(logger: _logger));

    // Add Cache Interceptor (before auth) for optimal caching
    if (ApiConfig.enableCaching) {
      _dio.interceptors.add(CacheInterceptor(_logger));
    }

    // Add Auth Interceptor with JWT token management and navigation
    _authInterceptor = AuthInterceptor(
      logger: _logger,
      tokenService: _tokenService,
      dio: _dio,
    );
    _dio.interceptors.add(_authInterceptor);

    // Add logging interceptor LAST (in debug mode only)
    if (kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(requestBody: true, responseBody: true, error: true),
      );
    }
  }

  /// Make a GET request
  Future<ApiResponse<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
  }) async {
    try {
      final response = await _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: Options(headers: headers),
      );

      return ApiResponse.success(response.data as T, response.statusCode);
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }

  /// Make a POST request
  Future<ApiResponse<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    bool Function(int?)? validateStatus,
  }) async {
    try {
      final response = await _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: Options(headers: headers, validateStatus: validateStatus),
      );

      return ApiResponse.success(response.data as T, response.statusCode);
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }

  /// Make a PUT request
  Future<ApiResponse<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
  }) async {
    try {
      final response = await _dio.put<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: Options(headers: headers),
      );

      return ApiResponse.success(response.data as T, response.statusCode);
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }

  /// Make a PATCH request
  Future<ApiResponse<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
  }) async {
    try {
      final response = await _dio.patch<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: Options(headers: headers),
      );

      return ApiResponse.success(response.data as T, response.statusCode);
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }

  /// Make a DELETE request
  Future<ApiResponse<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
  }) async {
    try {
      final response = await _dio.delete<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: Options(headers: headers),
      );

      return ApiResponse.success(response.data as T, response.statusCode);
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }

  /// Handle Dio errors using centralized error handler
  ApiResponse<T> _handleDioError<T>(DioException e) {
    final errorHandler = ErrorHandlerService.instance;
    final apiError = errorHandler.convertDioExceptionToApiError(e);
    return ApiResponse.error(apiError);
  }

  /// Get the Dio instance
  Dio get dio => _dio;

  /// Check if client is initialized
  bool get isInitialized => _isInitialized;

  /// Get the auth interceptor
  AuthInterceptor get authInterceptor => _authInterceptor;

  /// Get the token service
  TokenService get tokenService => _tokenService;

  /// Access the shared socket service
  SocketService get socketService => _socketService;

  /// Socket helpers exposed similar to REST helpers so repositories/providers
  /// can drive real-time flows without importing [SocketService] directly.
  Future<void> connectSocket({bool forceNewConnection = false}) =>
      _socketService.connect(forceNewConnection: forceNewConnection);

  void disconnectSocket() => _socketService.disconnect();

  void emitHomeSubscribe({int? userId, Map<String, dynamic>? payload}) =>
      _socketService.emitHomeSubscribe(userId: userId, payload: payload);

  Future<void> emitHomeFetchTab({
    required String tab,
    required int page,
    required int viewerUserId,
  }) => _socketService.emitHomeFetchTab(
    tab: tab,
    page: page,
    viewerUserId: viewerUserId,
  );

  void onHomeTabData(
    void Function(dynamic data) handler, {
    bool replaceExisting = true,
  }) => _socketService.onHomeTabData(handler, replaceExisting: replaceExisting);

  void offHomeTabData([void Function(dynamic data)? handler]) =>
      _socketService.offHomeTabData(handler);

  Future<void> emitHomeGetActiveUsers() =>
      _socketService.emitHomeGetActiveUsers();

  void onHomeActiveUsers(
    void Function(dynamic data) handler, {
    bool replaceExisting = true,
  }) => _socketService.onHomeActiveUsers(
    handler,
    replaceExisting: replaceExisting,
  );

  void offHomeActiveUsers([void Function(dynamic data)? handler]) =>
      _socketService.offHomeActiveUsers(handler);

  void onHomeNewPost(
    void Function(dynamic data) handler, {
    bool replaceExisting = true,
  }) => _socketService.onHomeNewPost(handler, replaceExisting: replaceExisting);

  void offHomeNewPost([void Function(dynamic data)? handler]) =>
      _socketService.offHomeNewPost(handler);

  void onHomePostDeleted(
    void Function(dynamic data) handler, {
    bool replaceExisting = true,
  }) => _socketService.onHomePostDeleted(
    handler,
    replaceExisting: replaceExisting,
  );

  void offHomePostDeleted([void Function(dynamic data)? handler]) =>
      _socketService.offHomePostDeleted(handler);

  // Live Rooms Socket Methods
  Future<void> emitRoomGetActiveRooms() =>
      _socketService.emitRoomGetActiveRooms();

  void onRoomActiveRooms(
    void Function(dynamic data) handler, {
    bool replaceExisting = true,
  }) => _socketService.onRoomActiveRooms(
    handler,
    replaceExisting: replaceExisting,
  );

  void offRoomActiveRooms([void Function(dynamic data)? handler]) =>
      _socketService.offRoomActiveRooms(handler);

  void onRoomNewRoom(
    void Function(dynamic data) handler, {
    bool replaceExisting = true,
  }) => _socketService.onRoomNewRoom(handler, replaceExisting: replaceExisting);

  void offRoomNewRoom([void Function(dynamic data)? handler]) =>
      _socketService.offRoomNewRoom(handler);

  /// Listen for room:update events (general room updates)
  void onRoomUpdate(
    void Function(dynamic data) handler, {
    bool replaceExisting = true,
  }) => _socketService.onRoomUpdate(handler, replaceExisting: replaceExisting);

  void onRoomUpdateNewRoom(
    void Function(dynamic data) handler, {
    bool replaceExisting = true,
  }) => _socketService.onRoomUpdateNewRoom(
    handler,
    replaceExisting: replaceExisting,
  );

  void offRoomUpdate([void Function(dynamic data)? handler]) =>
      _socketService.offRoomUpdate(handler);

  void onRoomUpdateGameStatus(
    void Function(dynamic data) handler, {
    bool replaceExisting = true,
  }) => _socketService.onRoomUpdateGameStatus(
    handler,
    replaceExisting: replaceExisting,
  );

  void offRoomUpdateGameStatus([void Function(dynamic data)? handler]) =>
      _socketService.offRoomUpdateGameStatus(handler);

  void emitRoomUpdateGameStatus({
    required int roomId,
    required int userId,
    Map<String, dynamic>? gameData,
  }) => _socketService.emitRoomUpdateGameStatus(
    roomId: roomId,
    userId: userId,
    gameData: gameData,
  );

  void offRoomUpdateNewRoom([void Function(dynamic data)? handler]) =>
      _socketService.offRoomUpdateNewRoom(handler);

  Future<void> emitPostDetailsSubscribe({
    required int userId,
    required int postId,
  }) => _socketService.emitPostDetailsSubscribe(userId: userId, postId: postId);

  void cancelPostDetailsSubscribe(int postId) =>
      _socketService.cancelPostDetailsSubscribe(postId);

  void onPostDetailsData(
    void Function(dynamic data) handler, {
    bool replaceExisting = false,
  }) => _socketService.onPostDetailsData(
    handler,
    replaceExisting: replaceExisting,
  );

  void offPostDetailsData([void Function(dynamic data)? handler]) =>
      _socketService.offPostDetailsData(handler);

  Future<bool> testHomeSubscribe({
    int? userId,
    Map<String, dynamic>? payload,
    String? ackEventName,
    Duration? timeout,
  }) => _socketService.testHomeSubscribe(
    userId: userId,
    payload: payload,
    ackEventName: ackEventName,
    timeout: timeout,
  );

  // Voice Call Socket Methods
  void emitVoiceMatchRequest(dynamic request) =>
      _socketService.emitVoiceMatchRequest(request);

  void onVoiceMatchFound(
    void Function(dynamic data) handler, {
    bool replaceExisting = true,
  }) => _socketService.onVoiceMatchFound(
    handler,
    replaceExisting: replaceExisting,
  );

  void onCallConnectTimer(
    void Function(dynamic data) handler, {
    bool replaceExisting = true,
  }) =>
      _socketService.onTimerStarted(handler, replaceExisting: replaceExisting);

  void offVoiceMatchFound([void Function(dynamic data)? handler]) =>
      _socketService.offVoiceMatchFound(handler);

  void emitVoiceMatchConnected(String callId) =>
      _socketService.emitVoiceMatchConnected(callId);

  void onVoiceMatchConnected(
    void Function(String callId) handler, {
    bool replaceExisting = true,
  }) => _socketService.onVoiceMatchConnected(
    handler,
    replaceExisting: replaceExisting,
  );

  void offVoiceMatchConnected([SocketDataHandler? handler]) =>
      _socketService.offVoiceMatchConnected(handler);

  void emitVoiceMatchEnded(dynamic update) =>
      _socketService.emitVoiceMatchEnded(update);

  void onVoiceMatchEnded(
    void Function(dynamic data) handler, {
    bool replaceExisting = true,
  }) => _socketService.onVoiceMatchEnded(
    handler,
    replaceExisting: replaceExisting,
  );

  void offVoiceMatchEnded([void Function(dynamic data)? handler]) =>
      _socketService.offVoiceMatchEnded(handler);

  void emitVoiceMatchCancel(int userId) =>
      _socketService.emitVoiceMatchCancel(userId);

  void onVoiceMatchTimeout(
    void Function(int userId) handler, {
    bool replaceExisting = true,
  }) => _socketService.onVoiceMatchTimeout(
    handler,
    replaceExisting: replaceExisting,
  );

  void offVoiceMatchTimeout([SocketDataHandler? handler]) =>
      _socketService.offVoiceMatchTimeout(handler);

  /// Clear all authentication data
  Future<void> clearAuth() async {
    await _authInterceptor.clearAuthData();
  }

  // ================= LIVE STREAM SOCKET =================

  /// Emit: request all live streams
  Future<void> emitGetLiveStreams() async {
    await _socketService.connect();
    _socketService.emitGetLiveStreams();
  }

  /// Emit: join live stream
  void emitJoinLive({required String liveId, required String userId}) {
    _socketService.emitJoinLive(liveId: liveId, userId: userId);
  }

  /// Listen: live stream list
  void onLiveStreamList(SocketDataHandler handler) {
    _socketService.onLiveStreamList(handler);
  }

  /// Remove listener: live stream list
  void offLiveStreamList([SocketDataHandler? handler]) {
    _socketService.offLiveStreamList(handler);
  }

  /// Listen: live users inside a stream
  void onLiveUsers(SocketDataHandler handler) {
    _socketService.onLiveUsers(handler);
  }

  void offLiveUsers() {
    _socketService.offLiveUsers();
  }

  void emitGetLiveUsers(String liveId) {
    _socketService.emitGetLiveUsers(liveId);
  }

  Future<List<Map<String, dynamic>>?> fetchLiveUsersOnce(String liveId) =>
      _socketService.fetchLiveUsersOnce(liveId);

  // LIVE GIFT HELPERS
  void emitLiveGift({
    required int liveId,
    required int senderId,
    required int giftId,
  }) {
    _socketService.emitLiveGift(
      liveId: liveId,
      senderId: senderId,
      giftId: giftId,
    );
  }

  void onLiveGiftReceived(void Function(dynamic data) handler) {
    _socketService.onLiveGiftReceived(handler);
  }

  void offLiveGiftReceived() {
    _socketService.offLiveGiftReceived();
  }

  void emitLiveVideoFilter({
    required int liveId,
    required int userId,
    required String preset,
    required double intensity,
  }) {
    _socketService.emitLiveVideoFilter(
      liveId: liveId,
      userId: userId,
      preset: preset,
      intensity: intensity,
    );
  }

  void onLiveVideoFilter(void Function(dynamic data) handler) {
    _socketService.onLiveVideoFilter(handler);
  }

  void offLiveVideoFilter() {
    _socketService.offLiveVideoFilter();
  }

  // ================= LIVE CHAT HELPERS =================

  void emitLiveChatSend({
    required String userId,
    required String liveId,
    required String message,
    required String type,
    String? userName,
    String? userImage,
  }) {
    _socketService.emitLiveChatSend(
      userId: userId,
      liveId: liveId,
      message: message,
      type: type,
      userName: userName,
      userImage: userImage,
    );
  }

  void onLiveChatReceived(Function(Map<String, dynamic>?) handler) {
    socketService.rawSocket?.on(ApiConfig.liveChatSendEvent, (data) {
      if (data is Map<String, dynamic>) {
        handler(data);
      } else {
        try {
          handler(Map<String, dynamic>.from(data));
        } catch (_) {}
      }
    });
  }

  void offLiveChatReceived() {
    _socketService.offLiveChatReceived();
  }

  // ================= PK LIVE HELPERS =================
  Future<Map<String, dynamic>?> emitPkRequestLive({
    required String liveId,
    required String userA,
    required String userB,
    int duration = 300,
  }) => _socketService.emitPkRequestLive(
    liveId: liveId,
    userA: userA,
    userB: userB,
    duration: duration,
  );

  /// Voice party / room PK — `pk:accept`.
  Future<Map<String, dynamic>?> emitPkAccept({required String pkUid}) =>
      _socketService.emitPkAccept(pkUid: pkUid);

  /// Live PK only — `pk:accept_live`.
  Future<Map<String, dynamic>?> emitPkAcceptLive({required String pkUid}) =>
      _socketService.emitPkAcceptLive(pkUid: pkUid);

  /// Live PK only — `pk:reject_live`.
  Future<Map<String, dynamic>?> emitPkRejectLive({required String pkUid}) =>
      _socketService.emitPkRejectLive(pkUid: pkUid);

  /// Live PK gift payload for `pk:gift_live`.
  Future<Map<String, dynamic>?> emitPkGiftLive({
    required String liveId,
    required String team,
    required int giftValue,
    int? senderId,
    int? receiverId,
    int? giftId,
  }) => _socketService.emitPkGiftLive(
    liveId: liveId,
    team: team,
    giftValue: giftValue,
    senderId: senderId,
    receiverId: receiverId,
    giftId: giftId,
  );

  void emitRequestLiveJoin({
    required String liveId,
    required String userId,
    required String type,
  }) {
    _socketService.emitRequestLiveJoin(
      liveId: liveId,
      userId: userId,
      type: type,
    );
  }

  // Live Join Socket Wrappers
  void approveLiveJoinRequest({
    required String liveId,
    required String targetUserId,
    String? type,
  }) {
    socketService.emitApproveLiveRequest(
      liveId: liveId,
      targetUserId: targetUserId,
      type: type,
    );
  }

  void rejectLiveJoinRequest({
    required String liveId,
    required String targetUserId,
  }) {
    socketService.emitRejectLiveRequest(
      liveId: liveId,
      targetUserId: targetUserId,
    );
  }

  void cancelLiveJoinRequest({required String liveId, required String userId}) {
    socketService.emitCancelLiveRequest(liveId: liveId, userId: userId);
  }

  void onLiveRequestAccepted(void Function(dynamic data) handler) {
    _socketService.onLiveRequestAccepted(handler);
  }

  void offLiveRequestAccepted() {
    _socketService.offLiveRequestAccepted();
  }

  // // Bahar se invite bhejne ke liye method
  // void inviteUserToCrossRoomPk({
  //   required String liveId,
  //   required String invitedUserId,
  // }) {
  //   _socketService.emitCrossRoomPkInvite(
  //     liveId: liveId,
  //     invitedUserId: invitedUserId,
  //   );
  // }

  // ================= CROSS-ROOM PK (BAHAR WALA PK) =================

  /// Cross-room notify after [emitPkRequestLive] created `pk_uid` (same order as voice-party PK).
  void inviteUserToCrossRoomPk({
    required String liveId,
    required String invitedUserId,
    required String inviterId,
    String? userA,
    String? userB,
    String? pkUid,
    int? durationSeconds,
    String? message,
  }) {
    _socketService.emitInviteJoinPk(
      liveId: liveId,
      invitedUserId: invitedUserId,
      inviterId: inviterId,
      userA: userA ?? inviterId,
      userB: userB ?? invitedUserId,
      pkUid: pkUid,
      durationSeconds: durationSeconds,
      message: message ?? 'You have received a PK join invitation',
    );
  }

  /// 2. ON: Jab aapko globally koi invite mile (Receiver Side)
  void listenToCrossRoomPk(void Function(Map<String, dynamic>) handler) {
    _socketService.onPkJoinInvite(handler);
  }

  /// 3. OFF: Listener band karne ke liye
  void stopListeningToCrossRoomPk() {
    _socketService.offPkJoinInvite();
  }

  /// Register socket to user room — required for `pk_join_invite` (`io.to(userId)`).
  void identifyUser(String userId) {
    debugPrint('🆔 Registering socket user for PK: $userId');
    _socketService.registerSocketUser(userId);
  }
  // void listenToCrossRoomPk(void Function(Map<String, dynamic>) handler) {
  //   _socketService.onPkJoinInvite(handler);
  // }

  void inviteUserToPk({required String liveId, required String invitedUserId}) {
    _socketService.emitInviteJoinPk(
      liveId: liveId,
      invitedUserId: invitedUserId,
    );
  }

  // Receiver ke liye (Response sunne ke liye)
  void onPkJoinInvite(void Function(Map<String, dynamic>) handler) {
    _socketService.onPkJoinInvite(handler);
  }

  void offPkJoinInvite() {
    _socketService.offPkJoinInvite();
  }
  // void inviteUserToPk({required String liveId, required String invitedUserId}) {
  //   socketService.emitInviteJoinPk(
  //     liveId: liveId,
  //     invitedUserId: invitedUserId,
  //   );
  // }

  // ================= CHESS ONLINE GAME HELPERS =================

  /// Create/match chess lobby — `{ userId, name }` only matches backend `findOrCreateGame` / `createGame`.
  Future<void> emitChessFindOrCreateGame({
    required String userId,
    required String name,
    String? roomId,
  }) => _socketService.emitChessFindOrCreateGame(
    userId: userId,
    name: name,
    roomId: roomId,
  );

  /// Join by shared chess `roomId` from host — matches backend `joinByRoomId`.
  Future<void> emitChessJoinByRoomId({
    required String userId,
    required String name,
    required String roomId,
  }) => _socketService.emitChessJoinByRoomId(
    userId: userId,
    name: name,
    roomId: roomId,
  );

  void onChessRoomJoined(
    void Function(dynamic data) handler, {
    bool replaceExisting = true,
  }) => _socketService.onChessRoomJoined(
    handler,
    replaceExisting: replaceExisting,
  );

  void offChessRoomJoined() => _socketService.offChessRoomJoined();

  void onChessWaitingForOpponent(
    void Function(dynamic data) handler, {
    bool replaceExisting = true,
  }) => _socketService.onChessWaitingForOpponent(
    handler,
    replaceExisting: replaceExisting,
  );

  void offChessWaitingForOpponent() =>
      _socketService.offChessWaitingForOpponent();

  void emitChessMakeMove({
    required String roomId,
    required String userId,
    required List<int> from,
    required List<int> to,
    String? promotion,
    List<dynamic>? board,
    List<int>? checkedKingSquare,
    List<List<int>>? checkingSquares,
    String? declareDrawReason,
    int? halfmoveClock,
    bool? isCheck,
    bool? isCheckmate,
    bool? isDraw,
    bool? isCapture,
    String? winnerId,
    String? loserId,
  }) => _socketService.emitChessMakeMove(
    roomId: roomId,
    userId: userId,
    from: from,
    to: to,
    promotion: promotion,
    board: board,
    checkedKingSquare: checkedKingSquare,
    checkingSquares: checkingSquares,
    declareDrawReason: declareDrawReason,
    halfmoveClock: halfmoveClock,
    isCheck: isCheck,
    isCheckmate: isCheckmate,
    isDraw: isDraw,
    isCapture: isCapture,
    winnerId: winnerId,
    loserId: loserId,
  );

  void emitChessMakeMoveAlgebraic({
    required String roomId,
    required String userId,
    required String from,
    required String to,
    String? promotion,
    List<dynamic>? board,
    List<int>? checkedKingSquare,
    List<List<int>>? checkingSquares,
    String? declareDrawReason,
    int? halfmoveClock,
    bool? isCheck,
    bool? isCheckmate,
    bool? isDraw,
    bool? isCapture,
    String? winnerId,
    String? loserId,
  }) => _socketService.emitChessMakeMoveAlgebraic(
    roomId: roomId,
    userId: userId,
    from: from,
    to: to,
    promotion: promotion,
    board: board,
    checkedKingSquare: checkedKingSquare,
    checkingSquares: checkingSquares,
    declareDrawReason: declareDrawReason,
    halfmoveClock: halfmoveClock,
    isCheck: isCheck,
    isCheckmate: isCheckmate,
    isDraw: isDraw,
    isCapture: isCapture,
    winnerId: winnerId,
    loserId: loserId,
  );

  /// Same socket name as listening [onChessDraw] — server handles client-initiated draws.
  void emitChessDraw({
    required String roomId,
    required String userId,
    required String reason,
  }) => _socketService.emitChessDraw(
    roomId: roomId,
    userId: userId,
    reason: reason,
  );

  void onChessMoveMade(
    void Function(dynamic data) handler, {
    bool replaceExisting = true,
  }) =>
      _socketService.onChessMoveMade(handler, replaceExisting: replaceExisting);

  void offChessMoveMade() => _socketService.offChessMoveMade();

  void onChessMoveUpdate(
    void Function(dynamic data) handler, {
    bool replaceExisting = true,
  }) => _socketService.onChessMoveUpdate(
    handler,
    replaceExisting: replaceExisting,
  );

  void offChessMoveUpdate() => _socketService.offChessMoveUpdate();

  void onChessGameOver(
    void Function(dynamic data) handler, {
    bool replaceExisting = true,
  }) =>
      _socketService.onChessGameOver(handler, replaceExisting: replaceExisting);

  void offChessGameOver() => _socketService.offChessGameOver();

  void onChessCheckmate(
    void Function(dynamic data) handler, {
    bool replaceExisting = true,
  }) => _socketService.onChessCheckmate(
    handler,
    replaceExisting: replaceExisting,
  );

  void offChessCheckmate() => _socketService.offChessCheckmate();

  void onChessDraw(
    void Function(dynamic data) handler, {
    bool replaceExisting = true,
  }) => _socketService.onChessDraw(handler, replaceExisting: replaceExisting);

  void offChessDraw() => _socketService.offChessDraw();

  void onChessCheck(
    void Function(dynamic data) handler, {
    bool replaceExisting = true,
  }) => _socketService.onChessCheck(handler, replaceExisting: replaceExisting);

  void offChessCheck() => _socketService.offChessCheck();

  void emitChessGameOver({
    required String roomId,
    required String winnerId,
    required String loserId,
    String? roomCode,
    int? voiceRoomId,
    String reason = 'opponent_left',
  }) => _socketService.emitChessGameOver(
    roomId: roomId,
    winnerId: winnerId,
    loserId: loserId,
    roomCode: roomCode,
    voiceRoomId: voiceRoomId,
    reason: reason,
  );

  void emitChessResign({required String roomId, required String userId}) =>
      _socketService.emitChessResign(roomId: roomId, userId: userId);

  void onChessOpponentLeft(
    void Function(dynamic data) handler, {
    bool replaceExisting = true,
  }) => _socketService.onChessOpponentLeft(
    handler,
    replaceExisting: replaceExisting,
  );

  void offChessOpponentLeft() => _socketService.offChessOpponentLeft();

  void emitChessLeaveRoom({required String roomId, required String userId}) =>
      _socketService.emitChessLeaveRoom(roomId: roomId, userId: userId);

  void offAllChessListeners() => _socketService.offAllChessListeners();
}

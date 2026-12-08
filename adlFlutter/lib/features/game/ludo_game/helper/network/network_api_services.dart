// ignore_for_file: depend_on_referenced_packages

import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';

import '../../../../../core/api/api_client.dart';
import '../../../../../core/api/services/token_service.dart';
import '../../../../../core/api/services/token_refresh_service.dart';
import '../app_exception.dart';
import 'base_api_services.dart'; // navigatorKey, globalUserProvider, globalAuthProvider

class NetworkApiServices extends BaseApiServices {
  final TokenService _tokenService = TokenService();
  final Logger _logger = Logger();

  // ── Token Bearer header ──
  Future<Map<String, String>> get _headers async {
    final headers = <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
    };
    final authHeader = await TokenService().getAuthorizationHeader();
    if (authHeader != null && authHeader.isNotEmpty) {
      headers['Authorization'] = authHeader;
      if (kDebugMode) print('🔑 Auth header attached');
    }
    return headers;
  }

  // ── GET ──
  @override
  Future<dynamic> getGetApiResponse(
    String url, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      // Query params URL mein add karo agar hain
      final uri = _buildUri(url, queryParameters);
      if (kDebugMode) print('📡 GET: $uri');
      final response = await _sendWithAuthRetry(
        (headers) =>
            http.get(uri, headers: headers).timeout(const Duration(seconds: 10)),
      );

      return _returnRequest(response);
    } on SocketException {
      throw FetchDataException('No Internet Connection');
    }
  }

  // ── POST ──
  @override
  Future<dynamic> getPostApiResponse(
    String url,
    dynamic data, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final uri = _buildUri(url, queryParameters);
      if (kDebugMode) print('📡 POST: $uri | body: $data');
      final response = await _sendWithAuthRetry(
        (headers) => http
            .post(uri, headers: headers, body: jsonEncode(data))
            .timeout(const Duration(seconds: 10)),
      );

      return _returnRequest(response);
    } on SocketException {
      throw FetchDataException('No Internet Connection');
    }
  }

  // ── PUT ──
  @override
  Future<dynamic> getPutApiResponse(
    String url,
    dynamic data, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final uri = _buildUri(url, queryParameters);
      if (kDebugMode) print('📡 PUT: $uri');
      final response = await _sendWithAuthRetry(
        (headers) => http
            .put(uri, headers: headers, body: jsonEncode(data))
            .timeout(const Duration(seconds: 10)),
      );

      return _returnRequest(response);
    } on SocketException {
      throw FetchDataException('No Internet Connection');
    }
  }

  // ── PATCH ──
  @override
  Future<dynamic> getPatchApiResponse(
    String url,
    dynamic data, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final uri = _buildUri(url, queryParameters);
      if (kDebugMode) print('📡 PATCH: $uri');
      final response = await _sendWithAuthRetry(
        (headers) => http
            .patch(uri, headers: headers, body: jsonEncode(data))
            .timeout(const Duration(seconds: 10)),
      );

      return _returnRequest(response);
    } on SocketException {
      throw FetchDataException('No Internet Connection');
    }
  }

  // ── DELETE ──
  @override
  Future<dynamic> getDeleteApiResponse(
    String url, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final uri = _buildUri(url, queryParameters);
      if (kDebugMode) print('📡 DELETE: $uri');
      final response = await _sendWithAuthRetry((headers) async {
        final request = http.Request('DELETE', uri);
        request.headers.addAll(headers);
        if (data != null) request.body = jsonEncode(data);

        final streamedResponse = await request.send().timeout(
          const Duration(seconds: 10),
        );
        return http.Response.fromStream(streamedResponse);
      });

      return _returnRequest(response);
    } on SocketException {
      throw FetchDataException('No Internet Connection');
    }
  }

  // ── URI builder with query params ──
  Uri _buildUri(String url, Map<String, dynamic>? queryParameters) {
    final uri = Uri.parse(url);
    if (queryParameters == null || queryParameters.isEmpty) return uri;
    return uri.replace(
      queryParameters: queryParameters.map((k, v) => MapEntry(k, v.toString())),
    );
  }

  // ── Response handler ──
  dynamic _returnRequest(http.Response response) {
    if (kDebugMode) {
      print('📥 Status: ${response.statusCode}');
      print('📥 Body: ${response.body}');
    }
    final decoded = _tryDecodeJsonBody(response.body);

    switch (response.statusCode) {
      case 200:
      case 201:
      case 202:
        return ApiResponse.fromMap(decoded, response.statusCode);
      case 400:
        return ApiResponse.fromMap(decoded, response.statusCode);
      case 401:
      case 403:
        // ✅ Token expire — logout + login screen pe auto navigate
        _handleUnauthorized();
        throw UnauthorisedException('Session expired. Please login again.');

      case 404:
        throw NotFoundException(response.body.toString());

      case 409:
        throw ConflictException(response.statusCode.toString());

      case 429:
        throw TooManyRequestsException();

      case 500:
        throw FetchDataException('Server Error: ${response.body}');

      case 502:
        throw BadGatewayException();

      case 503:
        throw ServiceUnavailableException();

      case 504:
        throw GatewayTimeoutException();

      default:
        throw FetchDataException(
          'Unexpected Error [${response.statusCode}]: ${response.body}',
        );
    }
  }

  /// HTML/plain error pages (404, etc.) must not go through [jsonDecode].
  dynamic _tryDecodeJsonBody(String body) {
    if (body.isEmpty) return null;
    final t = body.trimLeft();
    if (!t.startsWith('{') && !t.startsWith('[')) return null;
    try {
      return jsonDecode(body);
    } catch (_) {
      return null;
    }
  }

  Future<http.Response> _sendWithAuthRetry(
    Future<http.Response> Function(Map<String, String> headers) send,
  ) async {
    var headers = await _headers;
    var response = await send(headers);

    // Token expired/invalid aaye to refresh karke 1 retry.
    if (response.statusCode == 401) {
      final canRetry = _isTokenExpiredResponse(response.body);
      if (canRetry) {
        final refreshToken = await _tokenService.getRefreshToken();
        if (refreshToken == null || refreshToken.isEmpty) {
          // Project ke current auth flow me mostly refresh token save nahi hota.
          // Is case me direct retry ka koi fayda nahi; caller ko relogin prompt dikhne do.
          return response;
        }
        final refreshService = TokenRefreshService(
          dio: ApiClient.instance.dio,
          tokenService: _tokenService,
          logger: _logger,
        );
        final refreshed = await refreshService.refreshAccessToken();
        if (refreshed) {
          headers = await _headers;
          response = await send(headers);
        }
      }
    }

    return response;
  }

  bool _isTokenExpiredResponse(String body) {
    if (body.isEmpty) return false;
    final lower = body.toLowerCase();
    return lower.contains('token invalid') ||
        lower.contains('expired') ||
        lower.contains('unauthorised') ||
        lower.contains('unauthorized');
  }

  // ── 401 / 403 handler ──
  void _handleUnauthorized() async {
    if (kDebugMode) print('🔒 401 — Session expired, logging out...');

    // 1. Prefs clear karo
    // await globalUserProvider?.logout();

    // 2. AuthProvider reset karo
    // globalAuthProvider?.reset();

    // 3. Login screen pe navigate karo
    // navigatorKey.currentState?.pushAndRemoveUntil(
    //   MaterialPageRoute(builder: (_) => PremiumLudoLogin()),
    //   (_) => false,
    // );
  }
}

class ApiResponse<T> {
  final int statusCode;
  final String message;
  final T? data;
  final bool bodySuccess;

  ApiResponse({
    required this.statusCode,
    required this.message,
    this.data,
    this.bodySuccess = true,
  });

  bool get isSuccess =>
      (statusCode == 200 || statusCode == 201 || statusCode == 202) &&
      bodySuccess;

  factory ApiResponse.fromMap(
    dynamic map,
    int statusCode, {
    T Function(dynamic json)? parser,
  }) {
    if (map == null)
      return ApiResponse<T>(
        statusCode: statusCode,
        message: "No data found",
        bodySuccess: statusCode == 200 || statusCode == 201 || statusCode == 202,
      );

    final msg = _bestResponseMessage(map);
    final rawData = (map is Map && map.containsKey('data')) ? map['data'] : map;
    final bodySuccess = _bodyIndicatesSuccess(map, statusCode);

    try {
      if (parser != null && rawData != null) {
        return ApiResponse<T>(
          statusCode: statusCode,
          message: msg,
          data: parser(rawData),
          bodySuccess: bodySuccess,
        );
      }
      return ApiResponse<T>(
        statusCode: statusCode,
        message: msg,
        data: rawData as T?,
        bodySuccess: bodySuccess,
      );
    } catch (e) {
      print("❌ PARSING ERROR: $e");
      return ApiResponse<T>(
        statusCode: statusCode,
        message: "Parse Error: $e",
        bodySuccess: false,
      );
    }
  }

  static String _bestResponseMessage(dynamic map) {
    if (map is! Map) return "Success";
    final nested = map['data'];
    if (nested is Map && _nestedIndicatesFailure(nested)) {
      final nestedMsg = nested['message'] ?? nested['msg'];
      if (nestedMsg != null) {
        final text = nestedMsg.toString().trim();
        if (text.isNotEmpty) return text;
      }
    }
    return (map['message'] ?? map['msg'] ?? "Success").toString();
  }

  static bool _nestedIndicatesFailure(Map nested) {
    if (nested.containsKey('success')) {
      return !_flagIsSuccess(nested['success']);
    }
    if (nested.containsKey('status')) {
      return !_flagIsSuccess(nested['status']);
    }
    return false;
  }

  static bool _bodyIndicatesSuccess(dynamic map, int statusCode) {
    final httpOk =
        statusCode == 200 || statusCode == 201 || statusCode == 202;
    if (!httpOk) return false;
    if (map is! Map) return true;

    final nested = map['data'];
    if (nested is Map &&
        (nested.containsKey('success') || nested.containsKey('status'))) {
      if (nested.containsKey('success')) {
        return _flagIsSuccess(nested['success']);
      }
      return _flagIsSuccess(nested['status']);
    }

    if (map.containsKey('status')) {
      return _flagIsSuccess(map['status']);
    }
    if (map.containsKey('success')) {
      return _flagIsSuccess(map['success']);
    }
    return true;
  }

  static bool _flagIsSuccess(dynamic value) {
    if (value == false || value == 0) return false;
    if (value == true || value == 1) return true;
    if (value is num) {
      final n = value.toInt();
      if (n == 0) return false;
      if (n == 1) return true;
      if (n >= 400) return false;
      if (n >= 200 && n < 300) return true;
      return false;
    }
    if (value is String) {
      final v = value.trim().toLowerCase();
      if (v == 'false' || v == 'failed' || v == 'error' || v == '0') {
        return false;
      }
      if (v == 'true' || v == 'success' || v == 'ok' || v == '1') {
        return true;
      }
    }
    return true;
  }

  //
  // factory ApiResponse.fromMap(
  //     dynamic map,
  //     int statusCode, {
  //       T Function(dynamic json)? parser,
  //     })
  // {
  //   if (map == null) {
  //     return ApiResponse<T>(statusCode: statusCode, message: "No data found");
  //   }
  //
  //   // // Agar direct list hai
  //   if (map is List) {
  //     return ApiResponse<T>(
  //       statusCode: statusCode,
  //       message: "Success",
  //       data: parser != null ? parser(map) : map as T?,
  //     );
  //   }
  //   print("model data=>: $map");
  //   // print("message is: ${map['data']}");
  //   // Normal Map: {"message": "...", "data": {...}}
  //   final msg = map['message'] ?? map['msg'] ?? "Success......";
  //   final rawData = map['data'];
  //
  //   return ApiResponse<T>(
  //     statusCode: statusCode,
  //     message: msg,
  //     data: (parser != null && rawData != null)
  //         ? parser(rawData)
  //         : rawData as T?,
  //   );
  // }
}

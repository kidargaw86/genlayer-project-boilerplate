import 'dart:io';

import 'package:dio/dio.dart';
import 'package:mobile/core/session_store.dart';

const String apiBaseUrlFromEnv = String.fromEnvironment('API_BASE_URL');

class ApiClient {
  ApiClient({SessionStore? sessionStore})
      : _sessionStore = sessionStore ?? SessionStore(),
        _dio = Dio(
          BaseOptions(
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 20),
            contentType: Headers.jsonContentType,
            responseType: ResponseType.json,
            validateStatus: (code) => code != null && code < 600,
            headers: <String, dynamic>{
              Headers.acceptHeader: Headers.jsonContentType,
            },
          ),
        );

  final SessionStore _sessionStore;
  final Dio _dio;

  static Future<bool>? _refreshInFlight;

  Future<void> _applyBearerIfNeeded(
    Map<String, String> headers, {
    required bool withAuth,
  }) async {
    if (!withAuth) {
      return;
    }
    final token = await _sessionStore.getAccessToken();
    if (token == null || token.isEmpty) {
      throw Exception(
        'You are not signed in. Please log in to continue.',
      );
    }
    headers['Authorization'] = 'Bearer $token';
  }

  /// Calls `/oauth/token` via API proxy; updates stored tokens on success.
  Future<bool> _tryRefreshAccessToken() async {
    final refresh = await _sessionStore.getRefreshToken();
    if (refresh == null || refresh.isEmpty) {
      return false;
    }

    _refreshInFlight ??= _performRefresh(refresh);
    final ok = await _refreshInFlight!;
    _refreshInFlight = null;
    return ok;
  }

  Future<bool> _performRefresh(String refresh) async {
    final url = '${_baseUrl()}/api/auth/refresh';
    try {
      final response = await _dio.post<dynamic>(
        url,
        data: {'refresh_token': refresh},
        options: Options(
          contentType: Headers.jsonContentType,
          headers: {Headers.acceptHeader: Headers.jsonContentType},
        ),
      );
      final data = response.data;
      if (data is! Map<String, dynamic>) {
        return false;
      }
      if (data['success'] != true) {
        return false;
      }
      final inner = data['data'];
      if (inner is! Map<String, dynamic>) {
        return false;
      }
      final access = inner['token']?.toString() ?? '';
      if (access.isEmpty) {
        return false;
      }
      final nextRefresh = inner['refresh_token']?.toString();
      await _sessionStore.saveTokens(
        accessToken: access,
        refreshToken: (nextRefresh != null && nextRefresh.isNotEmpty)
            ? nextRefresh
            : refresh,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>> _send(
    Future<Response<dynamic>> Function(Map<String, String> headers) run, {
    required String url,
    required bool withAuth,
  }) async {
    for (var attempt = 0; attempt < 2; attempt++) {
      final headers = <String, String>{};
      await _applyBearerIfNeeded(headers, withAuth: withAuth);
      try {
        final response = await run(headers);
        final data = response.data;
        final code = response.statusCode ?? 0;

        if (code == 401 &&
            withAuth &&
            attempt == 0 &&
            await _sessionStore.getRefreshToken() != null) {
          final refreshed = await _tryRefreshAccessToken();
          if (refreshed) {
            continue;
          }
          await _sessionStore.clearAllTokens();
        }

        if (data is Map<String, dynamic>) {
          return data;
        }
        throw Exception('Unexpected response format from $url');
      } on DioException catch (e) {
        final responseData = e.response?.data;
        final status = e.response?.statusCode ?? 0;
        if (status == 401 &&
            withAuth &&
            attempt == 0 &&
            await _sessionStore.getRefreshToken() != null) {
          final refreshed = await _tryRefreshAccessToken();
          if (refreshed) {
            continue;
          }
          await _sessionStore.clearAllTokens();
        }
        if (responseData is Map<String, dynamic>) {
          return responseData;
        }
        final details = e.message ?? e.error?.toString() ?? 'unknown Dio error';
        throw Exception('HTTP error to $url: $details');
      } catch (e) {
        throw Exception('HTTP error to $url: $e');
      }
    }
    throw Exception('HTTP error to $url: authentication failed');
  }

  Future<Map<String, dynamic>> get(
    String path, {
    bool withAuth = false,
  }) async {
    final url = '${_baseUrl()}$path';
    return _send(
      (headers) => _dio.get<dynamic>(
        url,
        options: Options(headers: headers),
      ),
      url: url,
      withAuth: withAuth,
    );
  }

  Future<Map<String, dynamic>> post(
    String path,
    Map<String, dynamic> payload, {
    bool withAuth = false,
  }) async {
    final url = '${_baseUrl()}$path';
    return _send(
      (headers) => _dio.post<dynamic>(
        url,
        data: payload,
        options: Options(headers: headers),
      ),
      url: url,
      withAuth: withAuth,
    );
  }

  Future<Map<String, dynamic>> put(
    String path,
    Map<String, dynamic> payload, {
    bool withAuth = false,
  }) async {
    final url = '${_baseUrl()}$path';
    return _send(
      (headers) => _dio.put<dynamic>(
        url,
        data: payload,
        options: Options(headers: headers),
      ),
      url: url,
      withAuth: withAuth,
    );
  }

  Future<Map<String, dynamic>> delete(
    String path, {
    Map<String, dynamic>? body,
    bool withAuth = false,
  }) async {
    final url = '${_baseUrl()}$path';
    return _send(
      (headers) => _dio.delete<dynamic>(
        url,
        data: body,
        options: Options(headers: headers),
      ),
      url: url,
      withAuth: withAuth,
    );
  }

  static String _baseUrl() {
    final fallbackHost = Platform.isAndroid ? '10.0.2.2' : 'localhost';
    final fallbackBaseUrl = 'http://$fallbackHost:8800';
    return apiBaseUrlFromEnv.isNotEmpty ? apiBaseUrlFromEnv : fallbackBaseUrl;
  }

  static String debugBaseUrl() {
    return _baseUrl();
  }
}

String buildConnectionErrorMessage(Object error) {
  return 'Unable to connect to the server.\n'
      'Base URL: ${ApiClient.debugBaseUrl()}\n'
      'Details: $error';
}

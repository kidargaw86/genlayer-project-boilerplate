import 'dart:async';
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
            headers: <String, dynamic>{
              Headers.acceptHeader: Headers.jsonContentType,
            },
          ),
        );

  final SessionStore _sessionStore;
  final Dio _dio;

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

  Future<Map<String, dynamic>> get(
    String path, {
    bool withAuth = false,
  }) async {
    final url = '${_baseUrl()}$path';
    try {
      final headers = <String, String>{};
      await _applyBearerIfNeeded(headers, withAuth: withAuth);
      final response = await _dio.get<dynamic>(
        url,
        options: Options(headers: headers),
      );
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return data;
      }
      throw Exception('Unexpected response format from $url');
    } on DioException catch (e) {
      final responseData = e.response?.data;
      if (responseData is Map<String, dynamic>) {
        return responseData;
      }
      final details = e.message ?? e.error?.toString() ?? 'unknown Dio error';
      throw Exception('HTTP error to $url: $details');
    } catch (e) {
      throw Exception('HTTP error to $url: $e');
    }
  }

  Future<Map<String, dynamic>> post(
    String path,
    Map<String, dynamic> payload, {
    bool withAuth = false,
  }) async {
    final url = '${_baseUrl()}$path';
    try {
      final headers = <String, String>{};
      await _applyBearerIfNeeded(headers, withAuth: withAuth);
      final response = await _dio.post<dynamic>(
        url,
        data: payload,
        options: Options(headers: headers),
      );
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return data;
      }
      throw Exception('Unexpected response format from $url');
    } on DioException catch (e) {
      final responseData = e.response?.data;
      if (responseData is Map<String, dynamic>) {
        return responseData;
      }

      final details = e.message ?? e.error?.toString() ?? 'unknown Dio error';
      throw Exception('HTTP error to $url: $details');
    } catch (e) {
      throw Exception('HTTP error to $url: $e');
    }
  }

  Future<Map<String, dynamic>> put(
    String path,
    Map<String, dynamic> payload, {
    bool withAuth = false,
  }) async {
    final url = '${_baseUrl()}$path';
    try {
      final headers = <String, String>{};
      await _applyBearerIfNeeded(headers, withAuth: withAuth);
      final response = await _dio.put<dynamic>(
        url,
        data: payload,
        options: Options(headers: headers),
      );
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return data;
      }
      throw Exception('Unexpected response format from $url');
    } on DioException catch (e) {
      final responseData = e.response?.data;
      if (responseData is Map<String, dynamic>) {
        return responseData;
      }
      final details = e.message ?? e.error?.toString() ?? 'unknown Dio error';
      throw Exception('HTTP error to $url: $details');
    } catch (e) {
      throw Exception('HTTP error to $url: $e');
    }
  }

  Future<Map<String, dynamic>> delete(
    String path, {
    Map<String, dynamic>? body,
    bool withAuth = false,
  }) async {
    final url = '${_baseUrl()}$path';
    try {
      final headers = <String, String>{};
      await _applyBearerIfNeeded(headers, withAuth: withAuth);
      final response = await _dio.delete<dynamic>(
        url,
        data: body,
        options: Options(headers: headers),
      );
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return data;
      }
      throw Exception('Unexpected response format from $url');
    } on DioException catch (e) {
      final responseData = e.response?.data;
      if (responseData is Map<String, dynamic>) {
        return responseData;
      }
      final details = e.message ?? e.error?.toString() ?? 'unknown Dio error';
      throw Exception('HTTP error to $url: $details');
    } catch (e) {
      throw Exception('HTTP error to $url: $e');
    }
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

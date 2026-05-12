import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../data/models/app_models.dart';
import '../../domain/entities/app_entities.dart';
import '../error/app_exception.dart';
import '../storage/token_storage.dart';

enum AuthMode { none, optional, required }

class ApiClient {
  ApiClient({required this.storage, String? baseUrl})
    : baseUrl = _resolveBaseUrl(baseUrl);

  final TokenStorage storage;
  final String baseUrl;

  AuthTokens? _tokens;
  VoidCallback? onTokensChanged;

  AuthTokens? get tokens => _tokens;

  Future<void> loadStoredTokens() async {
    final stored = await storage.read();
    if (stored == null) {
      _tokens = null;
      return;
    }
    _tokens = AuthTokens(
      token: stored.token,
      refreshToken: stored.refreshToken,
      profileCompleted: stored.profileCompleted,
    );
  }

  Future<void> updateTokens(AuthTokens? tokens) async {
    _tokens = tokens;
    await storage.write(
      tokens == null ? null : AuthTokensMapper.toStored(tokens),
    );
    onTokensChanged?.call();
  }

  Future<dynamic> getJson(
    String path, {
    Map<String, String?> query = const {},
    AuthMode authMode = AuthMode.none,
  }) {
    return _requestJson('GET', path, query: query, authMode: authMode);
  }

  Future<dynamic> postJson(
    String path, {
    Map<String, String?> query = const {},
    Object? body,
    AuthMode authMode = AuthMode.none,
  }) {
    return _requestJson(
      'POST',
      path,
      query: query,
      body: body,
      authMode: authMode,
    );
  }

  Future<dynamic> putJson(
    String path, {
    Map<String, String?> query = const {},
    Object? body,
    AuthMode authMode = AuthMode.none,
  }) {
    return _requestJson(
      'PUT',
      path,
      query: query,
      body: body,
      authMode: authMode,
    );
  }

  Future<dynamic> patchJson(
    String path, {
    Map<String, String?> query = const {},
    Object? body,
    AuthMode authMode = AuthMode.none,
  }) {
    return _requestJson(
      'PATCH',
      path,
      query: query,
      body: body,
      authMode: authMode,
    );
  }

  Future<dynamic> deleteJson(
    String path, {
    Map<String, String?> query = const {},
    Object? body,
    AuthMode authMode = AuthMode.none,
  }) {
    return _requestJson(
      'DELETE',
      path,
      query: query,
      body: body,
      authMode: authMode,
    );
  }

  Future<dynamic> _requestJson(
    String method,
    String path, {
    Map<String, String?> query = const {},
    Object? body,
    required AuthMode authMode,
  }) async {
    final response = await _sendRaw(
      method,
      path,
      query: query,
      body: body,
      authMode: authMode,
      allowRefresh: true,
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AppException(
        await _extractErrorMessage(response),
        statusCode: response.statusCode,
      );
    }

    if (response.body.isEmpty) {
      return null;
    }

    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  Future<http.Response> _sendRaw(
    String method,
    String path, {
    Map<String, String?> query = const {},
    Object? body,
    required AuthMode authMode,
    required bool allowRefresh,
  }) async {
    final hasToken = _tokens?.token.isNotEmpty == true;
    if (authMode == AuthMode.required && !hasToken) {
      throw const AppException('Требуется авторизация');
    }

    final headers = <String, String>{'Accept': 'application/json'};
    if (authMode != AuthMode.none && hasToken) {
      headers['Authorization'] = 'Bearer ${_tokens!.token}';
    }
    if (body != null) {
      headers['Content-Type'] = 'application/json';
    }

    final response = await _dispatch(
      method: method,
      uri: _buildUri(path, query),
      headers: headers,
      body: body,
    );

    if (allowRefresh &&
        (response.statusCode == 401 || response.statusCode == 403) &&
        authMode != AuthMode.none &&
        !path.contains('/auth/refresh') &&
        await _tryRefresh()) {
      return _sendRaw(
        method,
        path,
        query: query,
        body: body,
        authMode: authMode,
        allowRefresh: false,
      );
    }

    return response;
  }

  Future<http.Response> _dispatch({
    required String method,
    required Uri uri,
    required Map<String, String> headers,
    Object? body,
  }) {
    final encodedBody = body == null ? null : jsonEncode(body);
    switch (method) {
      case 'POST':
        return http.post(uri, headers: headers, body: encodedBody);
      case 'PUT':
        return http.put(uri, headers: headers, body: encodedBody);
      case 'PATCH':
        return http.patch(uri, headers: headers, body: encodedBody);
      case 'DELETE':
        return http.delete(uri, headers: headers, body: encodedBody);
      default:
        return http.get(uri, headers: headers);
    }
  }

  Future<bool> _tryRefresh() async {
    final refreshToken = _tokens?.refreshToken ?? '';
    if (refreshToken.isEmpty) {
      return false;
    }

    final response = await http.post(
      _buildUri('/api/v1/auth/refresh', const {}),
      headers: const {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'refreshToken': refreshToken}),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      await updateTokens(null);
      return false;
    }

    final decoded =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    await updateTokens(AuthTokensMapper.fromJson(decoded));
    return true;
  }

  Uri _buildUri(String path, Map<String, String?> query) {
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse(
      '${baseUrl.replaceAll(RegExp(r'/$'), '')}$normalizedPath',
    );
    final normalizedQuery = <String, String>{};
    for (final entry in query.entries) {
      final value = entry.value;
      if (value != null && value.isNotEmpty) {
        normalizedQuery[entry.key] = value;
      }
    }
    return uri.replace(
      queryParameters: normalizedQuery.isEmpty ? null : normalizedQuery,
    );
  }

  Future<String> _extractErrorMessage(http.Response response) async {
    if (response.body.isEmpty) {
      return 'Ошибка сети (${response.statusCode})';
    }
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) {
        final message = decoded['message']?.toString().trim() ?? '';
        if (message.isNotEmpty) {
          return message;
        }
        final error = decoded['error']?.toString().trim() ?? '';
        if (error.isNotEmpty) {
          return error;
        }
      }
      if (decoded is String && decoded.trim().isNotEmpty) {
        return decoded;
      }
    } catch (_) {
      final fallback = utf8.decode(response.bodyBytes).trim();
      if (fallback.isNotEmpty) {
        return fallback;
      }
    }
    return 'Ошибка сети (${response.statusCode})';
  }

  static String _resolveBaseUrl(String? override) {
    const fromDefine = String.fromEnvironment('API_BASE_URL');
    if (fromDefine.isNotEmpty) {
      return fromDefine;
    }
    if (override != null && override.isNotEmpty) {
      return override;
    }
    if (kIsWeb) {
      return 'http://localhost:8080';
    }
    return defaultTargetPlatform == TargetPlatform.android
        ? 'http://10.0.2.2:8080'
        : 'http://127.0.0.1:8080';
  }
}

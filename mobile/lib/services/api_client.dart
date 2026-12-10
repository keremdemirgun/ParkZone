import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'api_config.dart';

class ApiException implements Exception {
  final int? statusCode;
  final String message;

  const ApiException(this.message, {this.statusCode});

  bool get isUnauthorized => statusCode == 401;
  bool get isConflict => statusCode == 409;
  bool get isTooManyRequests => statusCode == 429;
  bool get isNotFound => statusCode == 404;

  @override
  String toString() => message;
}

class ApiClient {
  final http.Client _client;
  String _baseUrl;
  String? token;

  ApiClient({
    http.Client? client,
    String? baseUrl,
    this.token,
  })  : _client = client ?? http.Client(),
        _baseUrl = ApiConfig.normalizeBaseUrl(
          baseUrl ?? ApiConfig.defaultBaseUrl,
        );

  String get baseUrl => _baseUrl;

  set baseUrl(String value) {
    _baseUrl = ApiConfig.normalizeBaseUrl(value);
  }

  Uri _buildUri(String path, [Map<String, String>? queryParameters]) {
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('$_baseUrl$normalizedPath');
    if (queryParameters == null || queryParameters.isEmpty) return uri;
    return uri.replace(queryParameters: queryParameters);
  }

  Map<String, String> _headers({bool includeJson = true}) {
    final headers = <String, String>{
      'Accept': 'application/json',
    };
    if (includeJson) {
      headers['Content-Type'] = 'application/json';
    }
    final activeToken = token?.trim();
    if (activeToken != null && activeToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer $activeToken';
    }
    return headers;
  }

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? queryParameters,
  }) =>
      _send('GET', path, queryParameters: queryParameters);

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
  }) =>
      _send('POST', path, body: body);

  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? body,
  }) =>
      _send('PATCH', path, body: body);

  Future<Map<String, dynamic>> delete(String path) => _send('DELETE', path);

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, String>? queryParameters,
    Map<String, dynamic>? body,
  }) async {
    final uri = _buildUri(path, queryParameters);
    const timeout = Duration(seconds: 12);

    http.Response response;
    try {
      switch (method) {
        case 'GET':
          response = await _client
              .get(uri, headers: _headers(includeJson: false))
              .timeout(timeout);
        case 'POST':
          response = await _client
              .post(
                uri,
                headers: _headers(),
                body: jsonEncode(body ?? const <String, dynamic>{}),
              )
              .timeout(timeout);
        case 'PATCH':
          response = await _client
              .patch(
                uri,
                headers: _headers(),
                body: jsonEncode(body ?? const <String, dynamic>{}),
              )
              .timeout(timeout);
        case 'DELETE':
          response = await _client
              .delete(uri, headers: _headers(includeJson: false))
              .timeout(timeout);
        default:
          throw ApiException('Desteklenmeyen HTTP metodu: $method');
      }
    } on TimeoutException {
      throw const ApiException(
        'Sunucu yanıt vermedi (zaman aşımı). Bağlantını ve sunucu adresini kontrol et.',
      );
    } on SocketException {
      throw const ApiException(
        'Sunucuya bağlanılamadı. Backend sunucusunun çalıştığından emin ol.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Ağ bağlantısı hatası oluştu. Lütfen tekrar dene.',
      );
    }

    Map<String, dynamic> decoded = const {};
    if (response.bodyBytes.isNotEmpty) {
      final bodyText = utf8.decode(response.bodyBytes, allowMalformed: true).trim();
      if (bodyText.isNotEmpty) {
        try {
          final raw = jsonDecode(bodyText);
          if (raw is Map<String, dynamic>) {
            decoded = raw;
          }
        } catch (_) {
          if (response.statusCode >= 400) {
            throw ApiException(
              'Sunucudan beklenmeyen bir yanıt alındı (${response.statusCode}).',
              statusCode: response.statusCode,
            );
          }
        }
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    final message = decoded['message']?.toString().trim();
    throw ApiException(
      (message != null && message.isNotEmpty)
          ? message
          : 'İşlem başarısız oldu (${response.statusCode}).',
      statusCode: response.statusCode,
    );
  }
}

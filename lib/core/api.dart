import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// A failed call. [code] is the backend's error code, or `NETWORK`, `SESSION_EXPIRED` or `UNKNOWN`.
class ApiFailure implements Exception {
  const ApiFailure(this.code);
  final String code;

  @override
  String toString() => 'ApiFailure($code)';
}

class Api {
  Api({http.Client? client, String? baseUrl}) : _client = client ?? http.Client(), _base = baseUrl ?? _defaultBase;

  static const _configured = String.fromEnvironment('API_URL');

  // The Android emulator reaches the host machine through 10.0.2.2.
  static String get _defaultBase => _configured.isNotEmpty
      ? _configured
      : !kIsWeb && defaultTargetPlatform == TargetPlatform.android
      ? 'http://10.0.2.2:8090'
      : 'http://localhost:8090';

  final http.Client _client;
  final String _base;

  String? token;
  void Function()? onSessionExpired;

  Future<dynamic> get(String path, {Map<String, String>? query, bool public = false}) =>
      _send('GET', path, query: query, public: public);
  Future<dynamic> post(String path, [Object? body]) => _send('POST', path, body: body);
  Future<dynamic> put(String path, Object body) => _send('PUT', path, body: body);

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
    bool public = false,
  }) async {
    final request = http.Request(method, Uri.parse('$_base/api$path').replace(queryParameters: query));
    final sentToken = public ? null : token;
    if (sentToken != null) request.headers['Authorization'] = 'Bearer $sentToken';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    final http.Response response;
    try {
      response = await _client.send(request).then(http.Response.fromStream).timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw const ApiFailure('NETWORK');
    } on http.ClientException {
      throw const ApiFailure('NETWORK');
    }
    final text = utf8.decode(response.bodyBytes);
    if (response.statusCode < 300) return text.isEmpty ? null : jsonDecode(text);
    if (response.statusCode == 401 && sentToken != null) {
      onSessionExpired?.call();
      throw const ApiFailure('SESSION_EXPIRED');
    }
    throw ApiFailure(_code(text));
  }

  static String _code(String body) {
    try {
      return (jsonDecode(body) as Map)['code'] as String? ?? 'UNKNOWN';
    } on Object {
      return 'UNKNOWN'; // a proxy or crash page, not our JSON
    }
  }
}

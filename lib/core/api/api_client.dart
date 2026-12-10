import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// An API call that failed. [status] 0 means the server could not be reached.
class ApiException implements Exception {
  final int status;
  final String message;

  const ApiException(this.status, this.message);

  bool get isNetwork => status == 0;
  bool get isUnauthorized => status == 401;

  @override
  String toString() => message;
}

/// Small JSON client for the Spring Boot backend. Adds the login token to every call,
/// turns error responses into [ApiException] with the server's message, and reports
/// an expired/invalid login through [onUnauthorized].
class ApiClient {
  ApiClient({
    required this.baseUrl,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 20),
  }) : _http = httpClient ?? http.Client();

  /// Server address used when nothing has been configured. The Android emulator reaches the
  /// computer it runs on at 10.0.2.2; a real phone needs the computer's network address.
  static String get defaultBaseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080/api';
    }
    return 'http://localhost:8080/api';
  }

  /// Accepts "192.168.1.5:8080", "http://host:8080" or ".../api" and returns ".../api".
  static String normalizeBaseUrl(String input) {
    var url = input.trim();
    if (url.isEmpty) return defaultBaseUrl;
    if (!url.startsWith('http://') && !url.startsWith('https://')) url = 'http://$url';
    while (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    if (!url.endsWith('/api')) url = '$url/api';
    return url;
  }

  String baseUrl;
  String? token;
  final Duration timeout;
  final http.Client _http;

  /// Called when the server says the login is no longer valid.
  VoidCallback? onUnauthorized;

  Uri _uri(String path, [Map<String, String?>? query]) {
    final q = <String, String>{};
    query?.forEach((k, v) {
      if (v != null) q[k] = v;
    });
    final uri = Uri.parse('$baseUrl$path');
    return q.isEmpty ? uri : uri.replace(queryParameters: q);
  }

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  Future<dynamic> get(String path, {Map<String, String?>? query}) =>
      _send(() => _http.get(_uri(path, query), headers: _headers), path);

  Future<dynamic> post(String path, [Object? body]) => _send(
      () => _http.post(_uri(path), headers: _headers, body: jsonEncode(body ?? {})), path);

  Future<dynamic> put(String path, [Object? body]) => _send(
      () => _http.put(_uri(path), headers: _headers, body: jsonEncode(body ?? {})), path);

  Future<dynamic> delete(String path) =>
      _send(() => _http.delete(_uri(path), headers: _headers), path);

  /// Uploads one file as multipart field "file" (used for photos).
  Future<dynamic> upload(String path, List<int> bytes, String filename) => _send(() async {
        final req = http.MultipartRequest('POST', _uri(path));
        if (token != null) req.headers['Authorization'] = 'Bearer $token';
        req.files.add(http.MultipartFile.fromBytes('file', bytes, filename: filename));
        return http.Response.fromStream(await _http.send(req));
      }, path);

  /// Raw bytes of a file (photos); null when it does not exist.
  Future<Uint8List?> getBytes(String path) async {
    http.Response res;
    try {
      res = await _http.get(_uri(path), headers: {if (token != null) 'Authorization': 'Bearer $token'}).timeout(timeout);
    } catch (_) {
      return null;
    }
    if (res.statusCode == 401) onUnauthorized?.call();
    return res.statusCode == 200 ? res.bodyBytes : null;
  }

  Future<dynamic> _send(Future<http.Response> Function() request, String path) async {
    http.Response res;
    try {
      res = await request().timeout(timeout);
    } on TimeoutException {
      throw ApiException(0, 'The server at $baseUrl did not answer in time.');
    } catch (_) {
      throw ApiException(0, 'Cannot reach the server at $baseUrl. Check the internet and the server address.');
    }

    final text = utf8.decode(res.bodyBytes);
    dynamic data;
    if (text.isNotEmpty) {
      try {
        data = jsonDecode(text);
      } catch (_) {
        data = null;
      }
    }

    if (res.statusCode >= 200 && res.statusCode < 300) return data;

    final isAuthCall = path.startsWith('/users/login') || path.startsWith('/users/register');
    if (res.statusCode == 401 && !isAuthCall) {
      onUnauthorized?.call();
      throw const ApiException(401, 'Your login has expired. Please log in again.');
    }
    String message = '';
    if (data is Map && data['message'] is String) message = data['message'] as String;
    if (message.isEmpty) {
      message = switch (res.statusCode) {
        401 => 'Wrong mobile number / email or password.',
        403 => 'You do not have permission to do this.',
        404 => 'Not found.',
        409 => 'This already exists.',
        _ => 'Server error (${res.statusCode}).',
      };
    }
    throw ApiException(res.statusCode, message);
  }
}

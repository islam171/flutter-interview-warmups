
import 'dart:async';
import 'dart:convert';
import 'dart:developer' as dev;
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../storage/secure_store.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient(
      this._client, {
        required this.host,
        required SecureStore secureStore,
        this.timeout = const Duration(seconds: 10),
      }) : _secureStore = secureStore;

  final http.Client _client;
  final String host;
  final SecureStore _secureStore;
  final Duration timeout;

  Future<dynamic> get(String path, {Map<String, String>? query}) async {
    final uri = Uri.https(host, path, query);
    return _send('GET', uri);
  }

  Future<dynamic> post(String path, {Object? body}) async {
    final uri = Uri.https(host, path);
    return _send('POST', uri, body: body, expectedStatus: 201);
  }

  Future<dynamic> put(String path, {Object? body}) async {
    final uri = Uri.https(host, path);
    return _send('PUT', uri, body: body);
  }

  Future<void> delete(String path) async {
    final uri = Uri.https(host, path);
    await _send('DELETE', uri, expectEmpty: true);
  }

  Future<dynamic> _send(
      String method,
      Uri uri, {
        Object? body,
        int? expectedStatus,
        bool expectEmpty = false,
      }) async {
    final sw = Stopwatch()..start();
    final token = await _secureStore.readToken();
    final headers = <String, String>{
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    try {
      final http.Response response;
      switch (method) {
        case 'GET':
          response = await _client.get(uri, headers: headers).timeout(timeout);
        case 'POST':
          response = await _client
              .post(uri, headers: headers, body: jsonEncode(body))
              .timeout(timeout);
        case 'PUT':
          response = await _client
              .put(uri, headers: headers, body: jsonEncode(body))
              .timeout(timeout);
        case 'DELETE':
          response = await _client.delete(uri, headers: headers).timeout(timeout);
        default:
          throw ArgumentError('Unsupported HTTP method: $method');
      }

      if (kDebugMode) {
        dev.log(
          '$method ${uri.path} -> ${response.statusCode} (${sw.elapsedMilliseconds}ms)',
          name: 'api',
        );
      }

      _check(response, expectedStatus: expectedStatus);
      if (expectEmpty || response.body.isEmpty) return null;
      return _decode(response.body);
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException('Request timed out.');
    }
  }

  void _check(http.Response response, {int? expectedStatus}) {
    final code = response.statusCode;
    if (expectedStatus != null && code == expectedStatus) return;
    if (code >= 200 && code < 300) return;
    if (code == 401) throw const UnauthorizedException();
    if (code == 404) throw const NotFoundException();
    if (code >= 400 && code < 500) throw ClientRequestException(code);
    if (code >= 500) throw ServerException(code);
  }

  dynamic _decode(String raw) {
    try {
      return jsonDecode(raw);
    } on FormatException catch (e) {
      throw BadResponseException('Invalid JSON payload: ${e.message}');
    }
  }
}
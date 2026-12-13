import 'dart:async';
import 'dart:io';
import 'package:course_lab_app/core/api/api_client.dart';
import 'package:course_lab_app/core/api/api_exception.dart';
import 'package:course_lab_app/core/storage/secure_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('maps 404 to NotFoundException', () async {
    final mock = MockClient((_) async => http.Response('Not found', 404));
    final client = ApiClient(mock, host: 'example.com', secureStore: MemorySecureStore());
    expect(() => client.get('/missing'), throwsA(isA<NotFoundException>()));
  });

  test('maps 500 to ServerException', () async {
    final mock = MockClient((_) async => http.Response('Boom', 500));
    final client = ApiClient(mock, host: 'example.com', secureStore: MemorySecureStore());
    expect(() => client.get('/crash'), throwsA(isA<ServerException>()));
  });

  test('maps SocketException to NoConnectionException', () async {
    final mock = MockClient((_) async => throw const SocketException('Offline'));
    final client = ApiClient(mock, host: 'example.com', secureStore: MemorySecureStore());
    expect(() => client.get('/offline'), throwsA(isA<NoConnectionException>()));
  });

  test('injects Authorization Bearer token from SecureStore', () async {
    final store = MemorySecureStore();
    await store.writeToken('secret-jwt');
    String? seenHeader;
    final mock = MockClient((req) async {
      seenHeader = req.headers['Authorization'];
      return http.Response('[]', 200);
    });
    final client = ApiClient(mock, host: 'example.com', secureStore: store);
    await client.get('/courses');
    expect(seenHeader, 'Bearer secret-jwt');
  });

  test('throws NoConnectionException when request exceeds timeout', () async {
    final mock = MockClient((_) => Completer<http.Response>().future);
    final client = ApiClient(
      mock,
      host: 'example.com',
      secureStore: MemorySecureStore(),
      timeout: const Duration(milliseconds: 50),
    );
    expect(() => client.get('/hang'), throwsA(isA<NoConnectionException>()));
  });
}

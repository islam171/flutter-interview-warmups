import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/storage/secure_store.dart';
import 'auth_repository.dart';

class HttpAuthRepository implements AuthRepository {
  HttpAuthRepository(this._client, this._secureStore);

  final ApiClient _client;
  final SecureStore _secureStore;

  @override
  Future<void> login(String email, String password) async {
    final raw = await _client.post(
      '/auth/login',
      body: {'email': email, 'password': password},
    );
    if (raw is! Map<String, dynamic> || raw['token'] is! String) {
      throw const BadResponseException('Auth response missing token.');
    }
    await _secureStore.writeToken(raw['token'] as String);
  }

  @override
  Future<void> logout() => _secureStore.deleteToken();

  @override
  Future<bool> hasSession() async {
    final token = await _secureStore.readToken();
    return token != null && token.isNotEmpty;
  }
}

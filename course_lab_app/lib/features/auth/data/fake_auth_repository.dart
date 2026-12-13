import '../../../core/api/api_exception.dart';
import '../../../core/storage/secure_store.dart';
import 'auth_repository.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository(
      this._secureStore, {
        this.delay = const Duration(milliseconds: 500),
      });

  final SecureStore _secureStore;
  final Duration delay;
  ApiException? nextError;

  @override
  Future<void> login(String email, String password) async {
    await Future<void>.delayed(delay);
    if (nextError != null) {
      final err = nextError!;
      nextError = null;
      throw err;
    }
    if (password.length < 4) {
      throw const UnauthorizedException('Invalid email or password.');
    }
    await _secureStore.writeToken('fake-jwt-token-${email.hashCode}');
  }

  @override
  Future<void> logout() async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    await _secureStore.deleteToken();
  }

  @override
  Future<bool> hasSession() async {
    final token = await _secureStore.readToken();
    return token != null && token.isNotEmpty;
  }
}

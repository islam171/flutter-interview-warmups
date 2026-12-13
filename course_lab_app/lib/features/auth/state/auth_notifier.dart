import 'package:flutter/foundation.dart';
import '../../../core/api/api_exception.dart';
import '../data/auth_repository.dart';

class AuthNotifier extends ChangeNotifier {
  AuthNotifier(this._repository, {bool initialSignedIn = false})
      : _isSignedIn = initialSignedIn;

  final AuthRepository _repository;

  bool _isSignedIn;
  bool _isLoading = false;
  ApiException? _error;

  bool get isSignedIn => _isSignedIn;
  bool get isLoading => _isLoading;
  ApiException? get error => _error;

  Future<bool> signIn(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _repository.login(email, password);
      _isSignedIn = true;
      return true;
    } on ApiException catch (e) {
      _error = e;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await _repository.logout();
    _isSignedIn = false;
    notifyListeners();
  }
}

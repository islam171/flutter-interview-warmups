import 'package:flutter/foundation.dart';
import '../../../core/api/api_exception.dart';
import '../data/course_repository.dart';
import '../models/course.dart';

class CatalogueNotifier extends ChangeNotifier {
  CatalogueNotifier(this._repository, {String initialLevel = 'All'})
      : _selectedLevel = initialLevel;

  final CourseRepository _repository;

  bool _isLoading = false;
  ApiException? _error;
  List<Course> _courses = const [];
  bool _isStale = false;
  String _query = '';
  String _selectedLevel;
  int _requestToken = 0; // R12: ignores stale responses if popped or superseded

  bool get isLoading => _isLoading;
  ApiException? get error => _error;
  List<Course> get courses => _courses;
  bool get isStale => _isStale;
  String get query => _query;
  String get selectedLevel => _selectedLevel;

  Future<void> load({String? query, String? level}) async {
    if (query != null) _query = query;
    if (level != null) _selectedLevel = level;

    final currentToken = ++_requestToken;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _repository.getCourses(
        query: _query,
        level: _selectedLevel,
      );
      if (currentToken != _requestToken) return;
      _courses = result.courses;
      _isStale = result.isStale;
    } on ApiException catch (e) {
      if (currentToken != _requestToken) return;
      _error = e;
    } finally {
      if (currentToken == _requestToken) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  void cancelInFlight() {
    _requestToken++;
  }
}

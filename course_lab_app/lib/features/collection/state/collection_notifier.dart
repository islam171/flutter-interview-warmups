import 'package:flutter/foundation.dart';
import '../../../core/api/api_exception.dart';
import '../data/study_plan_repository.dart';
import '../models/study_entry.dart';

class CollectionNotifier extends ChangeNotifier {
  CollectionNotifier(this._repository);

  final StudyPlanRepository _repository;

  bool _isLoading = false;
  bool _isSaving = false;
  ApiException? _error;
  List<StudyEntry> _items = const [];

  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  ApiException? get error => _error;
  List<StudyEntry> get items => _items;
  int get count => _items.length;

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _items = await _repository.getAll();
    } on ApiException catch (e) {
      _error = e;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<StudyEntry> save(StudyEntry entry, {required bool isNew}) async {
    _isSaving = true;
    notifyListeners();

    try {
      final saved = isNew
          ? await _repository.create(entry)
          : await _repository.update(entry);
      if (isNew) {
        _items = [..._items, saved];
      } else {
        _items = _items.map((e) => e.id == saved.id ? saved : e).toList();
      }
      return saved;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<void> remove(String id) async {
    await _repository.delete(id);
    _items = _items.where((e) => e.id != id).toList();
    notifyListeners();
  }
}

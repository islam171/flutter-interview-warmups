
import '../../../core/api/api_exception.dart';
import '../models/study_entry.dart';
import 'study_plan_repository.dart';

class FakeStudyPlanRepository implements StudyPlanRepository {
  FakeStudyPlanRepository({this.delay = const Duration(milliseconds: 500)});

  final Duration delay;
  ApiException? nextError;

  final List<StudyEntry> _items = [
    StudyEntry(
      id: 'entry-1',
      courseId: 'cs-301',
      courseTitle: 'Mobile Application Engineering',
      status: 'in_progress',
      targetDate: DateTime.now().add(const Duration(days: 14)),
      hoursLogged: 12.5,
      rating: 5,
      notes: 'Complete Lab 2 REST API client & tests.',
    ),
    StudyEntry(
      id: 'entry-2',
      courseId: 'db-204',
      courseTitle: 'Relational Database Internals',
      status: 'planned',
      targetDate: DateTime.now().add(const Duration(days: 30)),
      hoursLogged: 2.0,
      rating: 4,
      notes: 'Review B-tree index lectures.',
    ),
  ];

  void _checkError() {
    if (nextError != null) {
      final err = nextError!;
      nextError = null;
      throw err;
    }
  }

  @override
  Future<List<StudyEntry>> getAll() async {
    await Future<void>.delayed(delay);
    _checkError();
    return List.unmodifiable(_items);
  }

  @override
  Future<StudyEntry> getById(String id) async {
    await Future<void>.delayed(delay);
    _checkError();
    final idx = _items.indexWhere((e) => e.id == id);
    if (idx == -1) throw const NotFoundException('Study entry not found.');
    return _items[idx];
  }

  @override
  Future<StudyEntry> create(StudyEntry entry) async {
    await Future<void>.delayed(delay);
    _checkError();
    final duplicate = _items.any((e) => e.courseId == entry.courseId);
    if (duplicate) {
      throw const ClientRequestException(409, 'Course is already in your study plan.');
    }
    final created = entry.copyWith(id: 'entry-${DateTime.now().millisecondsSinceEpoch}');
    _items.add(created);
    return created;
  }

  @override
  Future<StudyEntry> update(StudyEntry entry) async {
    await Future<void>.delayed(delay);
    _checkError();
    final idx = _items.indexWhere((e) => e.id == entry.id);
    if (idx == -1) throw const NotFoundException('Study entry not found.');
    _items[idx] = entry;
    return entry;
  }

  @override
  Future<void> delete(String id) async {
    await Future<void>.delayed(delay);
    _checkError();
    final before = _items.length;
    _items.removeWhere((e) => e.id == id);
    if (_items.length == before) throw const NotFoundException('Study entry not found.');
  }
}

import 'package:course_lab_app/features/catalogue/data/raw_courses.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/storage/cache_store.dart';
import 'course_repository.dart';

class FakeCourseRepository implements CourseRepository {
  FakeCourseRepository({
    CacheStore? cacheStore,
    this.delay = const Duration(milliseconds: 600),
  }) : _cacheStore = cacheStore;

  final CacheStore? _cacheStore;
  final Duration delay;
  ApiException? nextError;



  @override
  Future<CourseFetchResult> getCourses({String query = '', String? level}) async {
    await Future<void>.delayed(delay);

    if (nextError != null) {
      final err = nextError!;
      nextError = null;
      if (err is NoConnectionException && _cacheStore != null) {
        final cached = await _cacheStore.readCourses();
        if (cached != null) {
          return CourseFetchResult(courses: cached, isStale: true);
        }
      }
      throw err;
    }

    final q = query.trim().toLowerCase();
    final filtered = seed.where((c) {
      final matchesQuery = q.isEmpty ||
          c.title.toLowerCase().contains(q) ||
          c.code.toLowerCase().contains(q) ||
          c.instructor.name.toLowerCase().contains(q);
      final matchesLevel = level == null || level == 'All' || c.level == level;
      return matchesQuery && matchesLevel;
    }).toList();

    if (_cacheStore != null && q.isEmpty && (level == null || level == 'All')) {
      await _cacheStore.writeCourses(filtered);
    }

    return CourseFetchResult(courses: filtered, isStale: false);
  }
}
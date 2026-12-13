import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/storage/cache_store.dart';
import '../models/course.dart';
import 'course_repository.dart';

class HttpCourseRepository implements CourseRepository {
  HttpCourseRepository(this._client, this._cacheStore);

  final ApiClient _client;
  final CacheStore _cacheStore;

  @override
  Future<CourseFetchResult> getCourses({String query = '', String? level}) async {
    try {
      final params = <String, String>{
        if (query.trim().isNotEmpty) 'q': query.trim(),
        if (level != null && level != 'All') 'level': level,
      };
      final raw = await _client.get('/courses', query: params.isEmpty ? null : params);
      if (raw is! List<dynamic>) {
        throw const BadResponseException('Course list response must be a JSON array.');
      }
      final courses = raw
          .map((item) => Course.fromJson(item as Map<String, dynamic>))
          .toList();
      if (params.isEmpty) {
        await _cacheStore.writeCourses(courses);
      }
      return CourseFetchResult(courses: courses, isStale: false);
    } on NoConnectionException {
      final cached = await _cacheStore.readCourses();
      if (cached != null) {
        return CourseFetchResult(courses: cached, isStale: true);
      }
      rethrow;
    } on TypeError catch (e) {
      throw BadResponseException('Malformed course item in list: $e');
    }
  }
}

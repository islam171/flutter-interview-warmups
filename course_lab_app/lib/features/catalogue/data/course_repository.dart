import '../models/course.dart';

class CourseFetchResult {
  const CourseFetchResult({required this.courses, required this.isStale});
  final List<Course> courses;
  final bool isStale;
}

abstract interface class CourseRepository {
  Future<CourseFetchResult> getCourses({String query = '', String? level});
}
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../../features/catalogue/models/course.dart';

class CacheStore {
  Future<File> _cacheFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/courses_cache.json');
  }

  Future<void> writeCourses(List<Course> courses) async {
    final file = await _cacheFile();
    final payload = {
      'savedAt': DateTime.now().toIso8601String(),
      'items': courses.map((c) => c.toJson()).toList(),
    };
    await file.writeAsString(jsonEncode(payload));
  }

  Future<List<Course>?> readCourses() async {
    final file = await _cacheFile();
    if (!await file.exists()) return null;
    try {
      final raw = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      final items = raw['items'] as List<dynamic>;
      return items
          .map((e) => Course.fromJson(e as Map<String, dynamic>))
          .toList();
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }
}

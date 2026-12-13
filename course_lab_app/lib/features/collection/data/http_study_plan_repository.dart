
import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../models/study_entry.dart';
import 'study_plan_repository.dart';

class HttpStudyPlanRepository implements StudyPlanRepository {
  HttpStudyPlanRepository(this._client);

  final ApiClient _client;

  @override
  Future<List<StudyEntry>> getAll() async {
    final raw = await _client.get('/study-entries');
    if (raw is! List<dynamic>) {
      throw const BadResponseException('Study entries payload must be a JSON array.');
    }
    try {
      return raw
          .map((e) => StudyEntry.fromJson(e as Map<String, dynamic>))
          .toList();
    } on TypeError catch (e) {
      throw BadResponseException('Malformed StudyEntry in list: $e');
    }
  }

  @override
  Future<StudyEntry> getById(String id) async {
    final raw = await _client.get('/study-entries/$id');
    if (raw is! Map<String, dynamic>) {
      throw const BadResponseException('StudyEntry payload must be an object.');
    }
    return StudyEntry.fromJson(raw);
  }

  @override
  Future<StudyEntry> create(StudyEntry entry) async {
    final raw = await _client.post('/study-entries', body: entry.toJson());
    if (raw is! Map<String, dynamic>) {
      throw const BadResponseException('Created StudyEntry payload must be an object.');
    }
    return StudyEntry.fromJson(raw);
  }

  @override
  Future<StudyEntry> update(StudyEntry entry) async {
    final raw = await _client.put('/study-entries/${entry.id}', body: entry.toJson());
    if (raw is! Map<String, dynamic>) {
      throw const BadResponseException('Updated StudyEntry payload must be an object.');
    }
    return StudyEntry.fromJson(raw);
  }

  @override
  Future<void> delete(String id) => _client.delete('/study-entries/$id');
}
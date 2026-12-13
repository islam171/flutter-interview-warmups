import '../models/study_entry.dart';

abstract interface class StudyPlanRepository {
  Future<List<StudyEntry>> getAll();
  Future<StudyEntry> getById(String id);
  Future<StudyEntry> create(StudyEntry entry);
  Future<StudyEntry> update(StudyEntry entry);
  Future<void> delete(String id);
}

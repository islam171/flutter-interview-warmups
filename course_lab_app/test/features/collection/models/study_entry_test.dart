import 'package:course_lab_app/core/api/api_exception.dart';
import 'package:course_lab_app/features/collection/models/study_entry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('StudyEntry.fromJson parses valid payload', () {
    final json = {
      'id': 'e-1',
      'courseId': 'cs-101',
      'courseTitle': 'Intro to CS',
      'status': 'planned',
      'targetDate': '2026-12-31T00:00:00.000Z',
      'hoursLogged': 5,
      'rating': 5,
    };
    final entry = StudyEntry.fromJson(json);
    expect(entry.hoursLogged, 5.0);
  });

  test('StudyEntry.fromJson throws BadResponseException on invalid date', () {
    final badJson = {
      'id': 'e-1',
      'courseId': 'cs-101',
      'courseTitle': 'Intro to CS',
      'status': 'planned',
      'targetDate': 'not-a-date',
      'hoursLogged': 5,
      'rating': 5,
    };
    expect(() => StudyEntry.fromJson(badJson), throwsA(isA<BadResponseException>()));
  });
}

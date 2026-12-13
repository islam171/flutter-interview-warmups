
import '../../../core/api/api_exception.dart';

class StudyEntry {
  const StudyEntry({
    required this.id,
    required this.courseId,
    required this.courseTitle,
    required this.status,
    required this.targetDate,
    required this.hoursLogged,
    required this.rating,
    this.notes,
  });

  final String id;
  final String courseId;
  final String courseTitle;
  final String status; // 'planned' | 'in_progress' | 'completed'
  final DateTime targetDate;
  final double hoursLogged;
  final int rating;
  final String? notes;

  /// R16: Derived value on the model.
  int get daysRemaining => targetDate.difference(DateTime.now()).inDays;

  factory StudyEntry.fromJson(Map<String, dynamic> json) {
    try {
      final rawDate = json['targetDate'] as String;
      final parsedDate = DateTime.tryParse(rawDate);
      if (parsedDate == null) {
        throw const BadResponseException('StudyEntry.targetDate is not a valid ISO date.');
      }
      return StudyEntry(
        id: json['id'] as String,
        courseId: json['courseId'] as String,
        courseTitle: json['courseTitle'] as String,
        status: json['status'] as String,
        targetDate: parsedDate,
        hoursLogged: (json['hoursLogged'] as num).toDouble(),
        rating: (json['rating'] as num).toInt(),
        notes: json['notes'] as String?,
      );
    } on TypeError catch (e) {
      throw BadResponseException('StudyEntry.fromJson failed: $e');
    }
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'courseId': courseId,
    'courseTitle': courseTitle,
    'status': status,
    'targetDate': targetDate.toIso8601String(),
    'hoursLogged': hoursLogged,
    'rating': rating,
    'notes': notes,
  };

  StudyEntry copyWith({
    String? id,
    String? courseId,
    String? courseTitle,
    String? status,
    DateTime? targetDate,
    double? hoursLogged,
    int? rating,
    String? notes,
  }) {
    return StudyEntry(
      id: id ?? this.id,
      courseId: courseId ?? this.courseId,
      courseTitle: courseTitle ?? this.courseTitle,
      status: status ?? this.status,
      targetDate: targetDate ?? this.targetDate,
      hoursLogged: hoursLogged ?? this.hoursLogged,
      rating: rating ?? this.rating,
      notes: notes ?? this.notes,
    );
  }
}
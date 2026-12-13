import '../../../core/api/api_exception.dart';
import 'instructor.dart';

class Course {
  const Course({
    required this.id,
    required this.code,
    required this.title,
    required this.credits,
    required this.level,
    required this.syllabusUrl,
    required this.instructor,
    this.description,
  });

  final String id;
  final String code;
  final String title;
  final int credits;
  final String level;
  final String syllabusUrl;
  final Instructor instructor;
  final String? description;

  /// R16: Derived value computed on the model, never in build().
  int get estimatedStudyHours => credits * 15;

  factory Course.fromJson(Map<String, dynamic> json) {
    try {
      final instructorMap = json['instructor'] as Map<String, dynamic>;
      return Course(
        id: json['id'] as String,
        code: json['code'] as String,
        title: json['title'] as String,
        credits: (json['credits'] as num).toInt(),
        level: json['level'] as String,
        syllabusUrl: json['syllabusUrl'] as String,
        instructor: Instructor.fromJson(instructorMap),
        description: json['description'] as String?,
      );
    } on TypeError catch (e) {
      throw BadResponseException('Course.fromJson failed: $e');
    }
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'code': code,
    'title': title,
    'credits': credits,
    'level': level,
    'syllabusUrl': syllabusUrl,
    'instructor': instructor.toJson(),
    'description': description,
  };

  Course copyWith({
    String? id,
    String? code,
    String? title,
    int? credits,
    String? level,
    String? syllabusUrl,
    Instructor? instructor,
    String? description,
  }) {
    return Course(
      id: id ?? this.id,
      code: code ?? this.code,
      title: title ?? this.title,
      credits: credits ?? this.credits,
      level: level ?? this.level,
      syllabusUrl: syllabusUrl ?? this.syllabusUrl,
      instructor: instructor ?? this.instructor,
      description: description ?? this.description,
    );
  }
}

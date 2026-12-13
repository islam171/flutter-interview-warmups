import '../../../core/api/api_exception.dart';

class Instructor {
  const Instructor({
    required this.name,
    required this.department,
    this.email,
  });

  final String name;
  final String department;
  final String? email;

  factory Instructor.fromJson(Map<String, dynamic> json) {
    try {
      return Instructor(
        name: json['name'] as String,
        department: json['department'] as String,
        email: json['email'] as String?,
      );
    } on TypeError catch (e) {
      throw BadResponseException('Invalid Instructor field type: $e');
    }
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'department': department,
    'email': email,
  };

  Instructor copyWith({String? name, String? department, String? email}) {
    return Instructor(
      name: name ?? this.name,
      department: department ?? this.department,
      email: email ?? this.email,
    );
  }
}

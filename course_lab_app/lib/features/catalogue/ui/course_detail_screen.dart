
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/routing/app_routes.dart';
import '../../collection/models/study_entry.dart';
import '../models/course.dart';

class CourseDetailScreen extends StatelessWidget {
  const CourseDetailScreen({super.key, required this.course});

  final Course course;

  Future<void> _openUrl(BuildContext context, Uri uri) async {
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open ${uri.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = course.instructor.email;
    return Scaffold(
      appBar: AppBar(title: Text(course.code)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(course.title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text('${course.level} • ${course.credits} credits (~${course.estimatedStudyHours} hrs)'),
          const Divider(height: 24),
          Text('Instructor: ${course.instructor.name} (${course.instructor.department})'),
          if (email != null)
            TextButton.icon(
              onPressed: () => _openUrl(context, Uri(scheme: 'mailto', path: email)),
              icon: const Icon(Icons.email_outlined),
              label: Text(email),
            ),
          const SizedBox(height: 12),
          Text(course.description ?? 'No syllabus summary available.'),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () => _openUrl(context, Uri.parse(course.syllabusUrl)),
            icon: const Icon(Icons.open_in_new),
            label: const Text('Open Syllabus'),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () {
              final draft = StudyEntry(
                id: '',
                courseId: course.id,
                courseTitle: course.title,
                status: 'planned',
                targetDate: DateTime.now().add(const Duration(days: 30)),
                hoursLogged: 0,
                rating: 5,
              );
              Navigator.of(context).pushNamed(AppRoutes.entryForm, arguments: draft);
            },
            icon: const Icon(Icons.add),
            label: const Text('Add to my collection'),
          ),
        ],
      ),
    );
  }
}
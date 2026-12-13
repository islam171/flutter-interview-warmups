import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/widgets/resource_state_view.dart';
import '../models/course.dart';
import '../state/catalogue_notifier.dart';

class CatalogueListScreen extends StatefulWidget {
  const CatalogueListScreen({super.key});

  @override
  State<CatalogueListScreen> createState() => _CatalogueListScreenState();
}

class _CatalogueListScreenState extends State<CatalogueListScreen> {
  final _searchCtrl = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) context.read<CatalogueNotifier>().load(query: value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<CatalogueNotifier>();
    return Column(
      children: [
        if (notifier.isStale)
          MaterialBanner(
            content: const Text('Offline mode: showing cached catalogue.'),
            actions: [
              TextButton(
                onPressed: () => context.read<CatalogueNotifier>().load(),
                child: const Text('Refresh'),
              ),
            ],
          ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            controller: _searchCtrl,
            textInputAction: TextInputAction.search,
            onChanged: _onSearchChanged,
            onSubmitted: (v) => context.read<CatalogueNotifier>().load(query: v),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Search courses or instructors',
              border: OutlineInputBorder(),
            ),
          ),
        ),
        Expanded(
          child: ResourceStateView(
            isLoading: notifier.isLoading,
            error: notifier.error,
            isEmpty: notifier.courses.isEmpty,
            emptyMessage: 'No courses matched your query.',
            emptyActionLabel: 'Clear filter',
            onEmptyAction: () {
              _searchCtrl.clear();
              context.read<CatalogueNotifier>().load(query: '', level: 'All');
            },
            onRetry: () => context.read<CatalogueNotifier>().load(),
            child: RefreshIndicator(
              onRefresh: () => context.read<CatalogueNotifier>().load(),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 600;
                  return isWide
                      ? _CourseGrid(courses: notifier.courses)
                      : _CourseList(courses: notifier.courses);
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CourseList extends StatelessWidget {
  const _CourseList({required this.courses});
  final List<Course> courses;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: courses.length,
      itemBuilder: (context, index) => _CourseTile(course: courses[index]),
    );
  }
}

class _CourseGrid extends StatelessWidget {
  const _CourseGrid({required this.courses});
  final List<Course> courses;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 2.6,
      ),
      itemCount: courses.length,
      itemBuilder: (context, index) => _CourseTile(course: courses[index]),
    );
  }
}

class _CourseTile extends StatelessWidget {
  const _CourseTile({required this.course});
  final Course course;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        title: Text('${course.code}: ${course.title}'),
        subtitle: Text('${course.instructor.name} • ${course.level}'),
        trailing: Chip(label: Text('${course.credits} cr')),
        onTap: () => Navigator.of(context).pushNamed(
          AppRoutes.courseDetail,
          arguments: course,
        ),
      ),
    );
  }
}

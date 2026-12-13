import 'package:course_lab_app/core/api/api_exception.dart';
import 'package:course_lab_app/features/catalogue/data/fake_course_repository.dart';
import 'package:course_lab_app/features/catalogue/state/catalogue_notifier.dart';
import 'package:course_lab_app/features/catalogue/ui/catalogue_list_screen.dart';
import 'package:course_lab_app/features/collection/data/fake_study_plan_repository.dart';
import 'package:course_lab_app/features/collection/models/study_entry.dart';
import 'package:course_lab_app/features/collection/state/collection_notifier.dart';
import 'package:course_lab_app/features/collection/ui/collection_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  test('CatalogueNotifier loads data and captures NoConnectionException', () async {
    final repo = FakeCourseRepository(delay: Duration.zero);
    final notifier = CatalogueNotifier(repo);

    await notifier.load();
    expect(notifier.courses, isNotEmpty);
    expect(notifier.error, isNull);

    repo.nextError = const NoConnectionException();
    await notifier.load();
    expect(notifier.error, isA<NoConnectionException>());
  });

  test('CollectionNotifier prevents duplicate courseId on create', () async {
    final repo = FakeStudyPlanRepository(delay: Duration.zero);
    final notifier = CollectionNotifier(repo);
    await notifier.load();

    final dup = StudyEntry(
      id: '',
      courseId: 'cs-301',
      courseTitle: 'Mobile Application Engineering',
      status: 'planned',
      targetDate: DateTime(2027, 1, 1),
      hoursLogged: 0,
      rating: 5,
    );

    expect(
          () => notifier.save(dup, isNew: true),
      throwsA(isA<ClientRequestException>()),
    );
  });

  testWidgets('CatalogueListScreen shows error state and recovers on Retry', (tester) async {
    final repo = FakeCourseRepository(delay: Duration.zero)
      ..nextError = const ServerException(503);
    final notifier = CatalogueNotifier(repo);
    await notifier.load();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: notifier,
        child: const MaterialApp(home: Scaffold(body: CatalogueListScreen())),
      ),
    );

    expect(find.textContaining('503'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Mobile Application Engineering'), findsOneWidget);
  });

  testWidgets('CollectionListScreen shows error state and recovers on Retry', (tester) async {
    final repo = FakeStudyPlanRepository(delay: Duration.zero)
      ..nextError = const NoConnectionException();
    final notifier = CollectionNotifier(repo);
    await notifier.load();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: notifier,
        child: const MaterialApp(home: Scaffold(body: CollectionListScreen())),
      ),
    );

    expect(find.text('Retry'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Mobile Application Engineering'), findsOneWidget);
  });
}

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:drift_testing/data/cv_database.dart';
import 'package:drift_testing/data/drift_cv_repository.dart';
import 'package:drift_testing/screens/home_screen.dart';

void main() {
  group('CvDatabase', () {
    late CvDatabase database;

    setUp(() {
      database = CvDatabase(NativeDatabase.memory());
    });

    tearDown(() => database.close());

    test('seeds the bundled résumé on creation', () async {
      final profile = await database.watchProfile().first;
      expect(profile, isNotNull);
      expect(profile!.fullName, 'Fadel Farinsqi');
      expect(profile.openToWork, isTrue);

      final experiences = await database.watchExperiences().first;
      expect(experiences, hasLength(4));

      final highlights = await database
          .watchHighlightsFor(experiences.first.id)
          .first;
      expect(highlights, isNotEmpty);

      expect(await database.watchSkills().first, isNotEmpty);
      expect(await database.watchEducations().first, isNotEmpty);
      expect(await database.watchProjects().first, isNotEmpty);
    });

    test('toggling availability persists', () async {
      await database.setOpenToWork(false);

      final profile = await database.watchProfile().first;
      expect(profile!.openToWork, isFalse);
    });

    test('resetCvData restores the original content', () async {
      await database.setOpenToWork(false);
      await database.customStatement('DELETE FROM projects');

      await database.resetCvData();

      final profile = await database.watchProfile().first;
      expect(profile!.openToWork, isTrue);
      expect(await database.watchProjects().first, hasLength(2));
    });
  });

  testWidgets('home screen renders the résumé and reacts to edits', (
    tester,
  ) async {
    final database = CvDatabase(NativeDatabase.memory());
    addTearDown(database.close);

    final repository = DriftCvRepository(database);
    await tester.pumpWidget(
      MaterialApp(home: HomeScreen(repository: repository)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Fadel Farinsqi'), findsOneWidget);
    // Also the title of the first experience entry.
    expect(find.text('Mobile Developer Intern'), findsOneWidget);
    expect(find.text('Experience'), findsOneWidget);
    expect(find.text('Open to opportunities'), findsOneWidget);

    await tester.tap(find.text('Open to opportunities'));
    await tester.pumpAndSettle();

    expect(find.text('Not looking right now'), findsOneWidget);

    // Unmount the screen and let Drift run its deferred stream cleanup.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });
}

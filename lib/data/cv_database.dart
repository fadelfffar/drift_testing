import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'cv_database.g.dart';

/// The person behind the résumé. Kept as its own table so the rest of the
/// content can grow without duplicating personal details.
@DataClassName('Profile')
class Profiles extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get fullName => text().withLength(min: 1, max: 80)();
  TextColumn get headline => text().withLength(max: 140)();
  TextColumn get summary => text()();
  TextColumn get email => text()();
  TextColumn get phone => text()();
  TextColumn get location => text()();
  TextColumn get website => text().nullable()();
  TextColumn get github => text().nullable()();
  TextColumn get linkedin => text().nullable()();
  BoolColumn get openToWork => boolean().withDefault(const Constant(true))();
}

@DataClassName('Experience')
class Experiences extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get role => text()();
  TextColumn get company => text()();
  TextColumn get location => text().nullable()();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get endDate => dateTime().nullable()();
  BoolColumn get isCurrent => boolean().withDefault(const Constant(false))();
  TextColumn get description => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

/// Bullet points belonging to an experience, stored one row per bullet.
@DataClassName('ExperienceHighlight')
class ExperienceHighlights extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get experienceId =>
      integer().references(Experiences, #id, onDelete: KeyAction.cascade)();
  TextColumn get content => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

@DataClassName('Skill')
class Skills extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get category => text()();
  IntColumn get level => integer()
      .withDefault(const Constant(3))
      // Drift resolves this check against the column being defined.
      // ignore: recursive_getters
      .check(level.isBetweenValues(0, 5))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

@DataClassName('Education')
class Educations extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get school => text()();
  TextColumn get degree => text()();
  TextColumn get fieldOfStudy => text().nullable()();
  TextColumn get location => text().nullable()();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get endDate => dateTime().nullable()();
  TextColumn get description => text().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

@DataClassName('Project')
class Projects extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get description => text()();
  TextColumn get techStack => text()();
  TextColumn get url => text().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

@DriftDatabase(
  tables: [
    Profiles,
    Experiences,
    ExperienceHighlights,
    Skills,
    Educations,
    Projects,
  ],
)
class CvDatabase extends _$CvDatabase {
  CvDatabase([QueryExecutor? executor])
    : super(
        executor ??
            driftDatabase(
              name: 'cv_resume',
              web: DriftWebOptions(
                sqlite3Wasm: Uri.parse('sqlite3.wasm'),
                driftWorker: Uri.parse('drift_worker.js'),
              ),
            ),
      );

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator migrator) async {
      await migrator.createAll();
      await _seedCvData();
    },
    onUpgrade: (Migrator migrator, int from, int to) async {
      if (from < 2) {
        // The bundled résumé content changed; refresh the locally stored rows.
        await _clearContent();
        await _seedCvData();
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  // ---------------------------------------------------------------------------
  // Reactive queries used by the home screen.
  // ---------------------------------------------------------------------------

  // Streams are cached so widgets that rebuild (e.g. after a write) keep the
  // same subscription instead of briefly resetting to an empty state.
  Stream<Profile?>? _profileStream;
  Stream<List<Experience>>? _experiencesStream;
  Stream<List<Skill>>? _skillsStream;
  Stream<List<Education>>? _educationsStream;
  Stream<List<Project>>? _projectsStream;
  final Map<int, Stream<List<ExperienceHighlight>>> _highlightStreams = {};

  Stream<Profile?> watchProfile() =>
      _profileStream ??= (select(profiles)..limit(1)).watchSingleOrNull();

  Stream<List<Experience>> watchExperiences() => _experiencesStream ??=
      (select(experiences)..orderBy([
            (t) => OrderingTerm.asc(t.sortOrder),
            (t) => OrderingTerm.desc(t.startDate),
          ]))
          .watch();

  Stream<List<ExperienceHighlight>> watchHighlightsFor(int experienceId) =>
      _highlightStreams.putIfAbsent(
        experienceId,
        () =>
            (select(experienceHighlights)
                  ..where((t) => t.experienceId.equals(experienceId))
                  ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
                .watch(),
      );

  Stream<List<Skill>> watchSkills() => _skillsStream ??=
      (select(skills)..orderBy([
            (t) => OrderingTerm.asc(t.sortOrder),
            (t) => OrderingTerm.asc(t.name),
          ]))
          .watch();

  Stream<List<Education>> watchEducations() => _educationsStream ??=
      (select(educations)..orderBy([
            (t) => OrderingTerm.asc(t.sortOrder),
            (t) => OrderingTerm.desc(t.startDate),
          ]))
          .watch();

  Stream<List<Project>> watchProjects() => _projectsStream ??=
      (select(projects)..orderBy([
            (t) => OrderingTerm.asc(t.sortOrder),
            (t) => OrderingTerm.asc(t.name),
          ]))
          .watch();

  // ---------------------------------------------------------------------------
  // Writes.
  // ---------------------------------------------------------------------------

  Future<void> setOpenToWork(bool value) =>
      update(profiles).write(ProfilesCompanion(openToWork: Value(value)));

  /// Wipes the local content and restores the bundled résumé.
  Future<void> resetCvData() => transaction(() async {
    await _clearContent();
    await _seedCvData();
  });

  Future<void> _clearContent() async {
    await delete(experienceHighlights).go();
    await delete(experiences).go();
    await delete(skills).go();
    await delete(educations).go();
    await delete(projects).go();
    await delete(profiles).go();
  }

  // ---------------------------------------------------------------------------
  // Seed content.
  // ---------------------------------------------------------------------------

  Future<void> _seedCvData() async {
    await into(profiles).insert(
      ProfilesCompanion.insert(
        fullName: 'Fadel Farinsqi',
        headline: 'Flutter & Mobile App Developer',
        summary:
            'Computer Science graduate (GPA 3.62/4.0) from Universitas Amikom '
            'Yogyakarta who builds cross-platform mobile apps with Flutter and '
            'Dart. Shipped the Kallafriends merchant loyalty super-app to the '
            'App Store and Google Play during an internship at DOT Indonesia, '
            'and currently develops For Fajr, an invite-only social app backed '
            'by Supabase. Experienced with Supabase/PostgreSQL, Firebase, REST '
            'API integration, and Kotlin, with a focus on privacy, '
            'moderation-by-design, and maintainable UI.',
        email: 'fadelfffar@gmail.com',
        phone: '+62-813-2958-1110',
        location: 'Yogyakarta, Indonesia',
        website: const Value('g.dev/faddevlab'),
        github: const Value('github.com/fadelfffar'),
      ),
    );

    await _insertExperience(
      role: 'Mobile Developer Intern',
      company: 'DOT Indonesia (Kalla Group)',
      location: 'Remote',
      startDate: DateTime(2022, 9),
      endDate: DateTime(2022, 12),
      description:
          'Contributed to Kallafriends, a merchant loyalty and rewards '
          'super-app for Kalla Group, shipped to the App Store and Google Play.',
      sortOrder: 0,
      highlights: const [
        'Built the consumer-facing Flutter app for loyalty point earning and '
            'redemption via QR transactions at partner merchants, plus '
            'merchant deals, promotions, referral rewards, and '
            'dealership/service-center discovery.',
        'Collaborated remotely across 2+ time zones with designers, backend '
            'engineers, and product managers using asynchronous communication '
            '(Slack, Trello) and GitLab merge request reviews to keep '
            'development unblocked.',
        'Developed UI refinements and internationalization (i18n) for the '
            'super-app alongside cross-functional teams using Flutter, GitLab, '
            'Slack, and Trello.',
        'Improved user experience through responsive UI enhancements, '
            'aligning requirements in cross-timezone standups and documenting '
            'decisions in Trello for handoff continuity.',
      ],
    );

    await _insertExperience(
      role: 'Flutter Developer',
      company: 'DOT Indonesia',
      location: 'Remote',
      startDate: DateTime(2022, 8),
      endDate: DateTime(2022, 8),
      description:
          'Built a Flutter movie catalog app consuming The Movie Database '
          '(TMDB) REST API under mentor guidance at DOT Indonesia.',
      sortOrder: 1,
      highlights: const [
        'Rendered a browsable movie catalog with GridView builders and custom '
            'Card styling.',
        'Migrated state management from flutter_bloc to GetX, improving code '
            'structure and maintainability.',
        'Implemented offline data persistence using Hive local storage, and '
            'diagnosed and resolved caching bugs through debugging sessions '
            'and mentor discussions.',
        'Designed and developed a movie detail page with enhanced UI, and '
            'resolved multiple layout bugs on the main screen.',
      ],
    );

    await _insertExperience(
      role: "Presentation's Operational Team Leader",
      company: 'Campus Expo — High School Alumni Community',
      startDate: DateTime(2019, 9),
      endDate: DateTime(2023, 8),
      description:
          'Led the operational team for presentations, coordinating divisions '
          'and ensuring smooth execution of the event.',
      sortOrder: 2,
      highlights: const [],
    );

    await _insertExperience(
      role: 'University Class Leader',
      company: 'Universitas Amikom Yogyakarta',
      location: 'Yogyakarta, Indonesia',
      startDate: DateTime(2019, 9),
      endDate: DateTime(2023, 8),
      description: 'Primary liaison between students and faculty lecturers.',
      sortOrder: 3,
      highlights: const [
        'Managed administrative duties and fostered positive group dynamics '
            'on the university private class.',
      ],
    );

    await batch((batch) {
      batch.insertAll(skills, [
        SkillsCompanion.insert(
          name: 'Flutter',
          category: 'Mobile',
          level: const Value(5),
          sortOrder: const Value(0),
        ),
        SkillsCompanion.insert(
          name: 'Dart',
          category: 'Mobile',
          level: const Value(5),
          sortOrder: const Value(1),
        ),
        SkillsCompanion.insert(
          name: 'Kotlin',
          category: 'Mobile',
          level: const Value(4),
          sortOrder: const Value(2),
        ),
        SkillsCompanion.insert(
          name: 'Pub Dev Packages',
          category: 'Mobile',
          level: const Value(4),
          sortOrder: const Value(3),
        ),
        SkillsCompanion.insert(
          name: 'Supabase',
          category: 'Backend & Data',
          level: const Value(4),
          sortOrder: const Value(10),
        ),
        SkillsCompanion.insert(
          name: 'PostgreSQL',
          category: 'Backend & Data',
          level: const Value(4),
          sortOrder: const Value(11),
        ),
        SkillsCompanion.insert(
          name: 'Firebase',
          category: 'Backend & Data',
          level: const Value(4),
          sortOrder: const Value(12),
        ),
        SkillsCompanion.insert(
          name: 'REST API Integration',
          category: 'Backend & Data',
          level: const Value(4),
          sortOrder: const Value(13),
        ),
        SkillsCompanion.insert(
          name: 'Python',
          category: 'Backend & Data',
          level: const Value(3),
          sortOrder: const Value(14),
        ),
        SkillsCompanion.insert(
          name: 'NoSQL',
          category: 'Backend & Data',
          level: const Value(3),
          sortOrder: const Value(15),
        ),
        SkillsCompanion.insert(
          name: 'Indonesian',
          category: 'Languages',
          level: const Value(5),
          sortOrder: const Value(20),
        ),
        SkillsCompanion.insert(
          name: 'English',
          category: 'Languages',
          level: const Value(4),
          sortOrder: const Value(21),
        ),
        SkillsCompanion.insert(
          name: 'Communication',
          category: 'Soft Skills',
          level: const Value(5),
          sortOrder: const Value(30),
        ),
        SkillsCompanion.insert(
          name: 'Teamwork',
          category: 'Soft Skills',
          level: const Value(5),
          sortOrder: const Value(31),
        ),
        SkillsCompanion.insert(
          name: 'Problem-solving',
          category: 'Soft Skills',
          level: const Value(5),
          sortOrder: const Value(32),
        ),
        SkillsCompanion.insert(
          name: 'Leadership',
          category: 'Soft Skills',
          level: const Value(5),
          sortOrder: const Value(33),
        ),
        SkillsCompanion.insert(
          name: 'Time Management',
          category: 'Soft Skills',
          level: const Value(4),
          sortOrder: const Value(34),
        ),
        SkillsCompanion.insert(
          name: 'Community Engagement',
          category: 'Soft Skills',
          level: const Value(4),
          sortOrder: const Value(35),
        ),
      ]);
    });

    await batch((batch) {
      batch.insertAll(educations, [
        EducationsCompanion.insert(
          school: 'Universitas Amikom Yogyakarta',
          degree: 'Bachelor of Computer Science',
          fieldOfStudy: const Value('Informatics (International Program)'),
          location: const Value('Yogyakarta, Indonesia'),
          startDate: DateTime(2019, 9),
          endDate: Value(DateTime(2023, 8)),
          description: const Value(
            'GPA: 3.62/4.0. Relevant coursework: Algorithm and Programming, '
            'Linear Algebra and Matrices, Information System Analysis and '
            'Design, Mobile Application Programming, Professional Ethics, '
            'Advanced Programming, Database Programming, Strategic Management, '
            'Operation Research, Operating System, Data Structures. '
            'Campus Professional Path Publication.',
          ),
          sortOrder: const Value(0),
        ),
        EducationsCompanion.insert(
          school: 'Multimedia Community AMIKOM',
          degree: 'Certificate',
          fieldOfStudy: const Value('UI/UX Redesign Practice'),
          startDate: DateTime(2021, 1),
          endDate: Value(DateTime(2021, 12)),
          sortOrder: const Value(1),
        ),
        EducationsCompanion.insert(
          school: 'PT Digdaya Olah Teknologi Indonesia',
          degree: 'MSIB Participant',
          fieldOfStudy: const Value('3rd Generation'),
          startDate: DateTime(2022, 1),
          endDate: Value(DateTime(2022, 12)),
          sortOrder: const Value(2),
        ),
        EducationsCompanion.insert(
          school: 'Mastering Flutter 2.0',
          degree: 'Course',
          fieldOfStudy: const Value('Building Travel Application and Airplane'),
          startDate: DateTime(2021, 1),
          endDate: Value(DateTime(2021, 12)),
          sortOrder: const Value(3),
        ),
      ]);
    });

    await batch((batch) {
      batch.insertAll(projects, [
        ProjectsCompanion.insert(
          name: 'For Fajr — Text-based Social Media App',
          description:
              'An invite-only social app for youth safety built with Flutter, '
              'Dart, and Supabase, replacing engagement algorithms with a '
              'chronological feed as a moderation-by-design strategy. Features '
              'a real-time feed, threaded comments, audience-controlled '
              'posting with media attachments, profiles, blocked-user '
              'management, and privacy settings across Android, iOS, web, and '
              'desktop, with Row Level Security in Supabase.',
          techStack: 'Flutter, Dart, Supabase, PostgreSQL, Realtime, RPC',
          url: const Value('github.com/fadelfffar/for_fajr'),
          sortOrder: const Value(0),
        ),
        ProjectsCompanion.insert(
          name: 'Community App — Local Mosque',
          description:
              'A mobile community app built with project-management cycles '
              'using the Spiral Development Method, with UI/UX aligned to the '
              'design themes of the community’s previous website. Consumes a '
              'public JSON API and includes a scheduled push-notification '
              'service.',
          techStack: 'Flutter, Dart, REST API, Push Notifications',
          url: const Value('github.com/fadelfffar/muslim_project'),
          sortOrder: const Value(1),
        ),
      ]);
    });
  }

  Future<void> _insertExperience({
    required String role,
    required String company,
    String? location,
    required DateTime startDate,
    DateTime? endDate,
    bool isCurrent = false,
    required String description,
    required int sortOrder,
    required List<String> highlights,
  }) async {
    final id = await into(experiences).insert(
      ExperiencesCompanion.insert(
        role: role,
        company: company,
        location: Value(location),
        startDate: startDate,
        endDate: Value(endDate),
        isCurrent: Value(isCurrent),
        description: description,
        sortOrder: Value(sortOrder),
      ),
    );

    if (highlights.isEmpty) return;

    await batch((batch) {
      batch.insertAll(experienceHighlights, [
        for (var i = 0; i < highlights.length; i++)
          ExperienceHighlightsCompanion.insert(
            experienceId: id,
            content: highlights[i],
            sortOrder: Value(i),
          ),
      ]);
    });
  }
}

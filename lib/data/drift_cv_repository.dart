import 'package:drift/drift.dart';

import '../domain/cv_models.dart';
import '../domain/cv_repository.dart';
import 'cv_database.dart' as drift_db;

/// [CvRepository] backed by the local Drift database.
///
/// This is the only place where Drift rows are mapped to the plain models the
/// UI consumes.
class DriftCvRepository implements CvRepository {
  DriftCvRepository(this._database);

  final drift_db.CvDatabase _database;

  // Streams are cached so widgets that rebuild (e.g. after a write) keep the
  // same subscription instead of briefly resetting to an empty state.
  Stream<Profile?>? _profileStream;
  Stream<List<Experience>>? _experiencesStream;
  Stream<List<Skill>>? _skillsStream;
  Stream<List<Education>>? _educationsStream;
  Stream<List<Project>>? _projectsStream;

  // ---------------------------------------------------------------------------
  // Reactive queries.
  // ---------------------------------------------------------------------------

  @override
  Stream<Profile?> watchProfile() => _profileStream ??= _watchProfile();

  Stream<Profile?> _watchProfile() {
    return (_database.select(_database.profiles)..limit(1))
        .watchSingleOrNull()
        .map((row) => row == null ? null : _mapProfile(row));
  }

  @override
  Stream<List<Experience>> watchExperiences() =>
      _experiencesStream ??= _watchExperiences();

  Stream<List<Experience>> _watchExperiences() {
    final experiences = _database.experiences;
    final highlights = _database.experienceHighlights;

    final query =
        _database.select(experiences).join([
          leftOuterJoin(
            highlights,
            highlights.experienceId.equalsExp(experiences.id),
          ),
        ])..orderBy([
          OrderingTerm.asc(experiences.sortOrder),
          OrderingTerm.desc(experiences.startDate),
          OrderingTerm.asc(highlights.sortOrder),
        ]);

    return query.watch().map((rows) {
      final orderedIds = <int>[];
      final rowsById = <int, drift_db.Experience>{};
      final highlightsById = <int, List<String>>{};

      for (final row in rows) {
        final experience = row.readTable(experiences);
        if (!rowsById.containsKey(experience.id)) {
          rowsById[experience.id] = experience;
          orderedIds.add(experience.id);
        }

        final highlight = row.readTableOrNull(highlights);
        if (highlight != null) {
          highlightsById
              .putIfAbsent(experience.id, () => [])
              .add(highlight.content);
        }
      }

      return [
        for (final id in orderedIds)
          _mapExperience(rowsById[id]!, highlightsById[id] ?? const []),
      ];
    });
  }

  @override
  Stream<List<Skill>> watchSkills() => _skillsStream ??= _watchSkills();

  Stream<List<Skill>> _watchSkills() {
    return (_database.select(_database.skills)..orderBy([
          (t) => OrderingTerm.asc(t.sortOrder),
          (t) => OrderingTerm.asc(t.name),
        ]))
        .watch()
        .map((rows) => rows.map(_mapSkill).toList(growable: false));
  }

  @override
  Stream<List<Education>> watchEducations() =>
      _educationsStream ??= _watchEducations();

  Stream<List<Education>> _watchEducations() {
    return (_database.select(_database.educations)..orderBy([
          (t) => OrderingTerm.asc(t.sortOrder),
          (t) => OrderingTerm.desc(t.startDate),
        ]))
        .watch()
        .map((rows) => rows.map(_mapEducation).toList(growable: false));
  }

  @override
  Stream<List<Project>> watchProjects() => _projectsStream ??= _watchProjects();

  Stream<List<Project>> _watchProjects() {
    return (_database.select(_database.projects)..orderBy([
          (t) => OrderingTerm.asc(t.sortOrder),
          (t) => OrderingTerm.asc(t.name),
        ]))
        .watch()
        .map((rows) => rows.map(_mapProject).toList(growable: false));
  }

  // ---------------------------------------------------------------------------
  // Writes.
  // ---------------------------------------------------------------------------

  @override
  Future<void> setOpenToWork(bool value) => _database.setOpenToWork(value);

  @override
  Future<void> resetCvData() => _database.resetCvData();

  // ---------------------------------------------------------------------------
  // Row mapping.
  // ---------------------------------------------------------------------------

  Profile _mapProfile(drift_db.Profile row) => Profile(
    id: row.id,
    fullName: row.fullName,
    headline: row.headline,
    summary: row.summary,
    email: row.email,
    phone: row.phone,
    location: row.location,
    website: row.website,
    github: row.github,
    linkedin: row.linkedin,
    openToWork: row.openToWork,
  );

  Experience _mapExperience(drift_db.Experience row, List<String> highlights) =>
      Experience(
        id: row.id,
        role: row.role,
        company: row.company,
        location: row.location,
        startDate: row.startDate,
        endDate: row.endDate,
        isCurrent: row.isCurrent,
        description: row.description,
        highlights: List.unmodifiable(highlights),
      );

  Skill _mapSkill(drift_db.Skill row) => Skill(
    id: row.id,
    name: row.name,
    category: row.category,
    level: row.level,
  );

  Education _mapEducation(drift_db.Education row) => Education(
    id: row.id,
    school: row.school,
    degree: row.degree,
    fieldOfStudy: row.fieldOfStudy,
    location: row.location,
    startDate: row.startDate,
    endDate: row.endDate,
    description: row.description,
  );

  Project _mapProject(drift_db.Project row) => Project(
    id: row.id,
    name: row.name,
    description: row.description,
    techStack: List.unmodifiable(_splitTechStack(row.techStack)),
    url: row.url,
  );

  static List<String> _splitTechStack(String raw) => [
    for (final part in raw.split(','))
      if (part.trim().isNotEmpty) part.trim(),
  ];
}

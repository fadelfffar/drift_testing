import 'cv_models.dart';

/// Read/write boundary between the UI and the persistence layer.
///
/// The UI only depends on this interface and the plain models in
/// `cv_models.dart`; Drift types never leak into widgets.
abstract interface class CvRepository {
  /// Emits the single résumé profile, or `null` when none exists.
  Stream<Profile?> watchProfile();

  /// Emits experiences with their highlights embedded, ordered for display.
  Stream<List<Experience>> watchExperiences();

  /// Emits every skill, ordered for display.
  Stream<List<Skill>> watchSkills();

  /// Emits every education entry, ordered for display.
  Stream<List<Education>> watchEducations();

  /// Emits every project, ordered for display.
  Stream<List<Project>> watchProjects();

  /// Persists the "open to work" availability flag.
  Future<void> setOpenToWork(bool value);

  /// Wipes local content and restores the bundled résumé.
  Future<void> resetCvData();
}

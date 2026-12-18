import 'package:flutter/material.dart';

import '../domain/cv_models.dart';
import '../domain/cv_repository.dart';
import '../widgets/centered_message.dart';
import '../widgets/education_section.dart';
import '../widgets/experience_section.dart';
import '../widgets/profile_header.dart';
import '../widgets/projects_section.dart';
import '../widgets/skills_section.dart';
import '../widgets/summary_section.dart';

/// Home screen of the résumé app.
///
/// The screen only orchestrates layout and profile state; each section owns its
/// own subscription and the repository hides the Drift implementation.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.repository});

  final CvRepository repository;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: StreamBuilder<Profile?>(
          stream: repository.watchProfile(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return CenteredMessage(
                icon: Icons.error_outline,
                title: 'Could not load your résumé',
                message: '${snapshot.error}',
              );
            }

            final profile = snapshot.data;
            if (profile == null) {
              return const CenteredMessage(
                icon: Icons.description_outlined,
                title: 'No résumé yet',
                message: 'Add a profile to see it here.',
              );
            }

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
              children: [
                ProfileHeader(
                  profile: profile,
                  onOpenToWorkChanged: repository.setOpenToWork,
                  onReset: repository.resetCvData,
                ),
                const SizedBox(height: 24),
                SummarySection(summary: profile.summary),
                const SizedBox(height: 26),
                ExperienceSection(repository: repository),
                const SizedBox(height: 26),
                SkillsSection(repository: repository),
                const SizedBox(height: 26),
                EducationSection(repository: repository),
                const SizedBox(height: 26),
                ProjectsSection(repository: repository),
                const SizedBox(height: 30),
                Center(
                  child: Text(
                    'Stored locally with Drift + SQLite',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: Theme.of(context).colorScheme.outline,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

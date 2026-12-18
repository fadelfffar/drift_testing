import 'package:flutter/material.dart';

import '../domain/cv_models.dart';
import '../domain/cv_repository.dart';
import 'empty_hint.dart';
import 'section_header.dart';
import 'surface_card.dart';

/// Portfolio projects with their tech stack.
class ProjectsSection extends StatelessWidget {
  const ProjectsSection({super.key, required this.repository});

  final CvRepository repository;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          icon: Icons.folder_open_outlined,
          title: 'Projects',
        ),
        StreamBuilder<List<Project>>(
          stream: repository.watchProjects(),
          builder: (context, snapshot) {
            final items = snapshot.data ?? const <Project>[];
            if (items.isEmpty) {
              return const EmptyHint('No projects added yet.');
            }
            return Column(
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i != 0) const SizedBox(height: 12),
                  _ProjectCard(project: items[i]),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.folder_special_outlined,
                size: 18,
                color: scheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  project.name,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            project.description,
            style: TextStyle(
              fontSize: 13,
              height: 1.5,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final item in project.techStack)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    item,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: scheme.primary,
                    ),
                  ),
                ),
            ],
          ),
          if (project.url != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  Icons.link,
                  size: 14,
                  color: scheme.onSurfaceVariant.withValues(alpha: 0.75),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    project.url!,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: scheme.onSurfaceVariant.withValues(alpha: 0.85),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

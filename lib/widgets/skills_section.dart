import 'package:flutter/material.dart';

import '../domain/cv_models.dart';
import '../domain/cv_repository.dart';
import 'empty_hint.dart';
import 'section_header.dart';
import 'surface_card.dart';

/// Skills grouped by their category.
class SkillsSection extends StatelessWidget {
  const SkillsSection({super.key, required this.repository});

  final CvRepository repository;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(icon: Icons.auto_awesome_outlined, title: 'Skills'),
        StreamBuilder<List<Skill>>(
          stream: repository.watchSkills(),
          builder: (context, snapshot) {
            final skills = snapshot.data ?? const <Skill>[];
            if (skills.isEmpty) {
              return const EmptyHint('No skills added yet.');
            }

            final grouped = <String, List<Skill>>{};
            for (final skill in skills) {
              grouped.putIfAbsent(skill.category, () => []).add(skill);
            }
            final categories = grouped.keys.toList();

            return SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var c = 0; c < categories.length; c++) ...[
                    Text(
                      categories[c].toUpperCase(),
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: scheme.onSurfaceVariant.withValues(alpha: 0.75),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final skill in grouped[categories[c]]!)
                          _SkillPill(skill: skill),
                      ],
                    ),
                    if (c != categories.length - 1) const SizedBox(height: 16),
                  ],
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _SkillPill extends StatelessWidget {
  const _SkillPill({required this.skill});

  final Skill skill;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            skill.name,
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
          ),
          const SizedBox(width: 8),
          for (var i = 0; i < 5; i++)
            Container(
              width: 4,
              height: 4,
              margin: const EdgeInsets.only(right: 2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i < skill.level
                    ? scheme.primary
                    : scheme.outlineVariant.withValues(alpha: 0.9),
              ),
            ),
        ],
      ),
    );
  }
}

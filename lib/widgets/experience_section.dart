import 'package:flutter/material.dart';

import '../domain/cv_models.dart';
import '../domain/cv_repository.dart';
import '../utils/formatters.dart';
import 'empty_hint.dart';
import 'section_header.dart';
import 'surface_card.dart';

/// Experience timeline. Highlights come embedded in each [Experience], so a
/// single stream drives the whole section.
class ExperienceSection extends StatelessWidget {
  const ExperienceSection({super.key, required this.repository});

  final CvRepository repository;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(icon: Icons.work_outline, title: 'Experience'),
        StreamBuilder<List<Experience>>(
          stream: repository.watchExperiences(),
          builder: (context, snapshot) {
            final items = snapshot.data ?? const <Experience>[];
            if (items.isEmpty) {
              return const EmptyHint('No experience added yet.');
            }
            return Column(
              children: [
                for (var i = 0; i < items.length; i++)
                  _ExperienceTile(
                    experience: items[i],
                    isLast: i == items.length - 1,
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _ExperienceTile extends StatelessWidget {
  const _ExperienceTile({required this.experience, required this.isLast});

  final Experience experience;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final muted = scheme.onSurfaceVariant.withValues(alpha: 0.8);

    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 20,
              child: Column(
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 20),
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: experience.isCurrent
                          ? const Color(0xFF16A34A)
                          : scheme.primary,
                      border: Border.all(
                        color: const Color(0xFFF4F6FB),
                        width: 2.5,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      width: 2,
                      color: isLast
                          ? Colors.transparent
                          : scheme.outlineVariant.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            experience.role,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              height: 1.3,
                            ),
                          ),
                        ),
                        if (experience.isCurrent)
                          Container(
                            margin: const EdgeInsets.only(left: 8, top: 1),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(
                                0xFF16A34A,
                              ).withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'Current',
                              style: TextStyle(
                                color: Color(0xFF15803D),
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      [
                        experience.company,
                        if (experience.location != null) experience.location!,
                      ].join(' · '),
                      style: TextStyle(
                        color: scheme.primary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 12,
                          color: muted,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          formatDateRange(
                            experience.startDate,
                            experience.endDate,
                          ),
                          style: TextStyle(
                            fontSize: 11.5,
                            color: muted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      experience.description,
                      style: TextStyle(
                        fontSize: 13.5,
                        height: 1.5,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    _Highlights(highlights: experience.highlights),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Highlights extends StatelessWidget {
  const _Highlights({required this.highlights});

  final List<String> highlights;

  @override
  Widget build(BuildContext context) {
    if (highlights.isEmpty) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < highlights.length; i++)
            Padding(
              padding: EdgeInsets.only(
                bottom: i == highlights.length - 1 ? 0 : 6,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 6),
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: scheme.primary.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      highlights[i],
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.45,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

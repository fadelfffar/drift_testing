import 'package:flutter/material.dart';

import '../domain/cv_models.dart';
import '../domain/cv_repository.dart';
import '../utils/formatters.dart';
import 'empty_hint.dart';
import 'section_header.dart';
import 'surface_card.dart';

/// Education history.
class EducationSection extends StatelessWidget {
  const EducationSection({super.key, required this.repository});

  final CvRepository repository;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(icon: Icons.school_outlined, title: 'Education'),
        StreamBuilder<List<Education>>(
          stream: repository.watchEducations(),
          builder: (context, snapshot) {
            final items = snapshot.data ?? const <Education>[];
            if (items.isEmpty) {
              return const EmptyHint('No education added yet.');
            }
            return Column(
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i != 0) const SizedBox(height: 12),
                  _EducationCard(education: items[i]),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

class _EducationCard extends StatelessWidget {
  const _EducationCard({required this.education});

  final Education education;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final muted = scheme.onSurfaceVariant.withValues(alpha: 0.8);
    final qualification = [
      education.degree,
      if (education.fieldOfStudy != null) 'in ${education.fieldOfStudy}',
    ].join(' ');

    return SurfaceCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.school_outlined, size: 20, color: scheme.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  education.school,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  qualification,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Icon(Icons.calendar_today_outlined, size: 12, color: muted),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        formatDateRange(education.startDate, education.endDate),
                        style: TextStyle(
                          fontSize: 11.5,
                          color: muted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                if (education.description != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    education.description!,
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.45,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

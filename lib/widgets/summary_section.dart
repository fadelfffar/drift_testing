import 'package:flutter/material.dart';

import 'section_header.dart';
import 'surface_card.dart';

/// The "About" section containing the profile summary.
class SummarySection extends StatelessWidget {
  const SummarySection({super.key, required this.summary});

  final String summary;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(icon: Icons.person_outline, title: 'About'),
        SurfaceCard(
          child: Text(
            summary,
            style: TextStyle(
              fontSize: 14,
              height: 1.55,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

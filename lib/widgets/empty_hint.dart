import 'package:flutter/material.dart';

import 'surface_card.dart';

/// Placeholder shown when a section has no content yet.
class EmptyHint extends StatelessWidget {
  const EmptyHint(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Text(
        message,
        style: TextStyle(
          fontSize: 13.5,
          color: Theme.of(context).colorScheme.outline,
        ),
      ),
    );
  }
}

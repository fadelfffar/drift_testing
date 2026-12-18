import 'package:flutter/material.dart';

import '../domain/cv_models.dart';
import '../utils/formatters.dart';

/// Hero card at the top of the résumé with identity, contact details and the
/// availability toggle.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.profile,
    required this.onOpenToWorkChanged,
    required this.onReset,
  });

  final Profile profile;

  /// Called when the user toggles the availability chip.
  final ValueChanged<bool> onOpenToWorkChanged;

  /// Restores the bundled résumé data.
  final Future<void> Function() onReset;

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset résumé data?'),
        content: const Text(
          'This replaces the locally stored résumé with the original bundled '
          'content.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await onReset();
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Résumé restored')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF16307A), Color(0xFF2F6FED)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2F6FED).withValues(alpha: 0.28),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          const Positioned(
            top: -70,
            right: -50,
            child: _Bubble(size: 190, opacity: 0.10),
          ),
          const Positioned(
            bottom: -80,
            left: -40,
            child: _Bubble(size: 160, opacity: 0.07),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 20, 12, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: Colors.white,
                      child: Text(
                        initialsOf(profile.fullName),
                        style: const TextStyle(
                          color: Color(0xFF16307A),
                          fontWeight: FontWeight.w800,
                          fontSize: 21,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profile.fullName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 23,
                                fontWeight: FontWeight.w800,
                                height: 1.15,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              profile.headline,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.88),
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 7),
                            Row(
                              children: [
                                const Icon(
                                  Icons.place_outlined,
                                  size: 14,
                                  color: Colors.white70,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    profile.location,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => _confirmReset(context),
                      tooltip: 'Reset résumé data',
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(
                        Icons.restart_alt,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _ContactPill(
                      icon: Icons.mail_outline,
                      label: profile.email,
                    ),
                    _ContactPill(
                      icon: Icons.phone_outlined,
                      label: profile.phone,
                    ),
                    if (profile.website != null)
                      _ContactPill(
                        icon: Icons.language,
                        label: profile.website!,
                      ),
                    if (profile.github != null)
                      _ContactPill(icon: Icons.code, label: profile.github!),
                    if (profile.linkedin != null)
                      _ContactPill(
                        icon: Icons.business_center_outlined,
                        label: profile.linkedin!,
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                FilterChip(
                  selected: profile.openToWork,
                  onSelected: onOpenToWorkChanged,
                  showCheckmark: false,
                  avatar: Icon(
                    profile.openToWork
                        ? Icons.check_circle
                        : Icons.schedule_outlined,
                    size: 16,
                    color: Colors.white,
                  ),
                  label: Text(
                    profile.openToWork
                        ? 'Open to opportunities'
                        : 'Not looking right now',
                  ),
                  labelStyle: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  backgroundColor: Colors.white.withValues(alpha: 0.12),
                  selectedColor: Colors.white.withValues(alpha: 0.24),
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.28)),
                  shape: const StadiumBorder(),
                  elevation: 0,
                  pressElevation: 0,
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: opacity),
      ),
    );
  }
}

class _ContactPill extends StatelessWidget {
  const _ContactPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: Colors.white70),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

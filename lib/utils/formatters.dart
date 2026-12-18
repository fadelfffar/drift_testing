import 'package:intl/intl.dart';

/// Initials shown in the profile avatar, e.g. "Fadel Farinsqi" -> "FF".
String initialsOf(String fullName) {
  final parts = fullName
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) return parts.first[0].toUpperCase();
  return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
}

/// Formats a date range like "Mar 2022 – Present".
String formatDateRange(DateTime start, DateTime? end) {
  final format = DateFormat('MMM yyyy');
  final startLabel = format.format(start);
  final endLabel = end == null ? 'Present' : format.format(end);
  return '$startLabel – $endLabel';
}

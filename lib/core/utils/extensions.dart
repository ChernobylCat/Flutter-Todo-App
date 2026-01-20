/// Utility functions and extensions.
library;

import 'package:intl/intl.dart';

/// Extension methods for [DateTime].
extension DateTimeExtension on DateTime {
  /// Formats the date as 'MMM d, yyyy' (e.g., 'Jan 8, 2026').
  String get formattedDate => DateFormat('MMM d, yyyy').format(this);

  /// Formats the date as 'MMM d' (e.g., 'Jan 8').
  String get shortDate => DateFormat('MMM d').format(this);

  /// Formats the time as 'h:mm a' (e.g., '3:30 PM').
  String get formattedTime => DateFormat('h:mm a').format(this);

  /// Formats the date and time as 'MMM d, yyyy at h:mm a'.
  String get formattedDateTime => DateFormat('MMM d, yyyy \'at\' h:mm a').format(this);

  /// Returns a human-readable relative date string.
  String get relativeDate {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateOnly = DateTime(year, month, day);

    final difference = dateOnly.difference(today).inDays;

    if (difference == 0) return 'Today';
    if (difference == 1) return 'Tomorrow';
    if (difference == -1) return 'Yesterday';
    if (difference > 1 && difference <= 7) {
      return DateFormat('EEEE').format(this);
    }
    return formattedDate;
  }

  /// Returns true if this date is today.
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  /// Returns true if this date is tomorrow.
  bool get isTomorrow {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return year == tomorrow.year && month == tomorrow.month && day == tomorrow.day;
  }

  /// Returns true if this date is in the past (before today).
  bool get isPast {
    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);
    final thisDateOnly = DateTime(year, month, day);
    return thisDateOnly.isBefore(todayOnly);
  }
}

/// Extension methods for [String].
extension StringExtension on String {
  /// Returns true if the string is blank (empty or whitespace only).
  bool get isBlank => trim().isEmpty;

  /// Returns true if the string is not blank.
  bool get isNotBlank => !isBlank;

  /// Capitalizes the first letter of the string.
  String get capitalize {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  /// Truncates the string to the specified length with ellipsis.
  String truncate(int maxLength, {String ellipsis = '...'}) {
    if (length <= maxLength) return this;
    return '${substring(0, maxLength - ellipsis.length)}$ellipsis';
  }
}

/// Extension methods for nullable types.
extension NullableExtension<T> on T? {
  /// Returns the value if not null, otherwise returns the result of [fallback].
  T orElse(T Function() fallback) => this ?? fallback();
}

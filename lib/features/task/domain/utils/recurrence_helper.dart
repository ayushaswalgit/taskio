/// Helper class for calculating recurrence due dates (Daily, Weekly, Monthly).
class RecurrenceHelper {
  /// Calculates the next due date based on [baseDate] and [recurrenceType].
  ///
  /// Recurrence Rules:
  /// - Daily: baseDate + 1 day
  /// - Weekly: baseDate + 7 days
  /// - Monthly: same day next month (safely handling month overflow, e.g., Jan 31 -> Feb 28/29)
  static DateTime calculateNextDueDate(DateTime baseDate, String recurrenceType) {
    final type = recurrenceType.trim().toLowerCase();

    switch (type) {
      case 'daily':
        return baseDate.add(const Duration(days: 1));

      case 'weekly':
        return baseDate.add(const Duration(days: 7));

      case 'monthly':
        final nextMonth = baseDate.month == 12 ? 1 : baseDate.month + 1;
        final nextYear = baseDate.month == 12 ? baseDate.year + 1 : baseDate.year;

        // Safely determine maximum days in target month
        final daysInNextMonth = DateTime(nextYear, nextMonth + 1, 0).day;
        final safeDay = baseDate.day > daysInNextMonth ? daysInNextMonth : baseDate.day;

        return DateTime(
          nextYear,
          nextMonth,
          safeDay,
          baseDate.hour,
          baseDate.minute,
          baseDate.second,
          baseDate.millisecond,
          baseDate.microsecond,
        );

      default:
        return baseDate;
    }
  }

  /// Formats recurrence type for display (e.g. '🔁 Daily', '🔁 Weekly', '🔁 Monthly').
  static String? formatLabel(String recurrenceType) {
    switch (recurrenceType.trim().toLowerCase()) {
      case 'daily':
        return '🔁 Daily';
      case 'weekly':
        return '🔁 Weekly';
      case 'monthly':
        return '🔁 Monthly';
      default:
        return null;
    }
  }
}

class DateFormatter {
  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  /// Formats DateTime into a readable string: e.g. "Aug 10, 2026 at 2:30 PM" or "Aug 10, 2026"
  static String formatDateTime(DateTime? dateTime) {
    if (dateTime == null) return '';

    final local = dateTime.toLocal();
    final month = _months[local.month - 1];
    final day = local.day;
    final year = local.year;

    final hour = local.hour == 0 ? 12 : (local.hour > 12 ? local.hour - 12 : local.hour);
    final minute = local.minute.toString().padLeft(2, '0');
    final period = local.hour >= 12 ? 'PM' : 'AM';

    if (local.hour == 0 && local.minute == 0) {
      return '$month $day, $year';
    }

    return '$month $day, $year at $hour:$minute $period';
  }

  /// Formats DateTime into short date format: e.g. "Aug 10, 2:30 PM"
  static String formatShort(DateTime? dateTime) {
    if (dateTime == null) return '';

    final local = dateTime.toLocal();
    final month = _months[local.month - 1];
    final day = local.day;

    final hour = local.hour == 0 ? 12 : (local.hour > 12 ? local.hour - 12 : local.hour);
    final minute = local.minute.toString().padLeft(2, '0');
    final period = local.hour >= 12 ? 'PM' : 'AM';

    if (local.hour == 0 && local.minute == 0) {
      return '$month $day';
    }

    return '$month $day, $hour:$minute $period';
  }
}

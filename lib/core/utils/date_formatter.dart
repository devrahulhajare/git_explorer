abstract final class DateFormatter {
  static String relative(DateTime dateTime, {DateTime? now}) {
    final current = now ?? DateTime.now().toUtc();
    final date = dateTime.toUtc();
    final difference = current.difference(date);

    if (difference.isNegative || difference.inSeconds < 60) {
      return 'just now';
    }
    if (difference.inMinutes < 60) {
      return _plural(difference.inMinutes, 'minute');
    }
    if (difference.inHours < 24) {
      return _plural(difference.inHours, 'hour');
    }
    if (difference.inDays < 7) {
      return _plural(difference.inDays, 'day');
    }
    if (difference.inDays < 30) {
      return _plural((difference.inDays / 7).floor(), 'week');
    }
    if (difference.inDays < 365) {
      return _plural((difference.inDays / 30).floor(), 'month');
    }
    return _plural((difference.inDays / 365).floor(), 'year');
  }

  static String _plural(int count, String unit) {
    final suffix = count == 1 ? unit : '${unit}s';
    return '$count $suffix ago';
  }
}

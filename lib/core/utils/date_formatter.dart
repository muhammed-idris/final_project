/// Pure Dart date and number formatters for TMDB movie metadata.
abstract final class DateFormatter {
  static const List<String> _fullMonths = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const List<String> _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  /// Formats `YYYY-MM-DD` as `"15, March, 2020"` to match the Figma banner.
  static String formatFullDate(String rawDate) {
    final parsed = _parseIsoDate(rawDate);
    if (parsed == null) return 'TBA';
    final month = _fullMonths[parsed.month - 1];
    return '${parsed.day}, $month, ${parsed.year}';
  }

  /// Formats `YYYY-MM-DD` as `"15 Mar 2020"`.
  static String formatShortDate(String rawDate) {
    final parsed = _parseIsoDate(rawDate);
    if (parsed == null) return 'TBA';
    final month = _shortMonths[parsed.month - 1];
    final day = parsed.day.toString().padLeft(2, '0');
    return '$day $month ${parsed.year}';
  }

  /// Extracts the 4-digit year from `YYYY-MM-DD`, or `"TBA"` if unavailable.
  static String extractYear(String rawDate) {
    final parsed = _parseIsoDate(rawDate);
    return parsed != null ? '${parsed.year}' : 'TBA';
  }

  /// Formats counts concisely (e.g. `1420` -> `"1.4k"`).
  static String formatCompactCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    }
    if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}k';
    }
    return '$count';
  }

  static DateTime? _parseIsoDate(String rawDate) {
    final trimmed = rawDate.trim();
    if (trimmed.isEmpty) return null;
    final parts = trimmed.split('-');
    if (parts.length != 3) return null;
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);
    if (year == null || month == null || day == null) return null;
    if (month < 1 || month > 12 || day < 1 || day > 31) return null;
    return DateTime(year, month, day);
  }
}

const List<String> _months = [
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

const List<String> _weekdays = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> _fullMonths = [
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

/// 75 -> "01:15", 3725 -> "62:05" (timer style, never wraps hours).
String formatClock(int totalSeconds) {
  final safe = totalSeconds < 0 ? 0 : totalSeconds;
  final minutes = safe ~/ 60;
  final seconds = safe % 60;
  return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
}

/// Compact label for durations in summaries.
String formatDurationLabel(int totalSeconds) {
  final safe = totalSeconds < 0 ? 0 : totalSeconds;
  if (safe < 60) return '${safe}s';
  final minutes = safe ~/ 60;
  final seconds = safe % 60;
  if (minutes < 60) {
    return seconds == 0 ? '${minutes}m' : '${minutes}m ${seconds}s';
  }
  final hours = minutes ~/ 60;
  final restMinutes = minutes % 60;
  return restMinutes == 0 ? '${hours}h' : '${hours}h ${restMinutes}m';
}

/// Total training time for stat tiles, e.g. "1h 24m" or "12m".
String formatTotalTime(int totalSeconds) {
  final minutes = totalSeconds ~/ 60;
  if (minutes < 60) return '${minutes}m';
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  return rest == 0 ? '${hours}h' : '${hours}h ${rest}m';
}

String formatDayLabel(DateTime date) =>
    '${_weekdays[date.weekday - 1]}, ${_months[date.month - 1]} ${date.day}';

String formatShortDate(DateTime date) =>
    '${_months[date.month - 1]} ${date.day}, ${date.year}';

String formatWeekdayShort(DateTime date) => _weekdays[date.weekday - 1];

/// "Today", "Yesterday" or a short date for session history.
String formatRelativeDate(DateTime date, {DateTime? now}) {
  final today = now ?? DateTime.now();
  final day = DateTime(date.year, date.month, date.day);
  final todayDay = DateTime(today.year, today.month, today.day);
  final difference = todayDay.difference(day).inDays;
  if (difference == 0) return 'Today';
  if (difference == 1) return 'Yesterday';
  return '${_months[date.month - 1]} ${date.day}';
}

String formatTimeOfDay(DateTime date) {
  final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final minute = date.minute.toString().padLeft(2, '0');
  return '$hour:$minute ${date.hour < 12 ? 'AM' : 'PM'}';
}

/// "December 2026"
String formatMonthYear(DateTime date) =>
    '${_fullMonths[date.month - 1]} ${date.year}';

/// "Dec"
String formatMonthShort(DateTime date) => _months[date.month - 1];

/// "Dec 27"
String formatMonthDay(DateTime date) =>
    '${_months[date.month - 1]} ${date.day}';

/// 78.40 -> "78.4", 78.00 -> "78".
String formatMetricNumber(double value, {int decimals = 1}) {
  var text = value.toStringAsFixed(decimals);
  if (text.contains('.')) {
    text = text.replaceFirst(RegExp(r'0+$'), '');
    text = text.replaceFirst(RegExp(r'\.$'), '');
  }
  return text;
}

/// "+1.2 kg", "-0.8 kg" or "0 kg" with normal rounding.
String formatSignedMetric(double value, {int decimals = 1, String unit = ''}) {
  final rounded = double.parse(value.toStringAsFixed(decimals));
  final suffix = unit.isEmpty ? '' : ' $unit';
  if (rounded == 0) return '0$suffix';
  final sign = rounded > 0 ? '+' : '-';
  return '$sign${formatMetricNumber(rounded.abs(), decimals: decimals)}$suffix';
}

/// "01:15" or "1:02:05" for long timestamps in compact spaces.
String formatLongClock(int totalSeconds) {
  final safe = totalSeconds < 0 ? 0 : totalSeconds;
  final hours = safe ~/ 3600;
  final minutes = (safe % 3600) ~/ 60;
  final seconds = safe % 60;
  if (hours == 0) return formatClock(safe);
  return '$hours:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
}

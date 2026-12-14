const List<String> _months = <String>[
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

/// "Dec 13, 2026"
String formatDate(DateTime d) => '${_months[d.month - 1]} ${d.day}, ${d.year}';

/// "2026-12-13" - used as the key for the daily checklist.
String dateKey(DateTime d) {
  final String m = d.month.toString().padLeft(2, '0');
  final String day = d.day.toString().padLeft(2, '0');
  return '${d.year}-$m-$day';
}

/// Day of the year (1-366). Used to rotate the daily affirmation and tips.
int dayOfYear(DateTime d) {
  final DateTime start = DateTime.utc(d.year, 1, 1);
  final DateTime today = DateTime.utc(d.year, d.month, d.day);
  return today.difference(start).inDays + 1;
}

/// Whole calendar days between [from] and [to] (ignores time of day).
int daysBetween(DateTime from, DateTime to) {
  final DateTime a = DateTime.utc(from.year, from.month, from.day);
  final DateTime b = DateTime.utc(to.year, to.month, to.day);
  return b.difference(a).inDays;
}

/// "Today", "Yesterday", "3 days ago", "2 weeks ago" or a full date.
String timeAgo(DateTime date, {DateTime? now}) {
  final int days = daysBetween(date, now ?? DateTime.now());
  if (days <= 0) return 'Today';
  if (days == 1) return 'Yesterday';
  if (days < 7) return '$days days ago';
  if (days < 30) {
    final int weeks = days ~/ 7;
    return weeks == 1 ? '1 week ago' : '$weeks weeks ago';
  }
  return formatDate(date);
}

String greetingFor(DateTime now) {
  if (now.hour < 12) return 'Good morning';
  if (now.hour < 18) return 'Good afternoon';
  return 'Good evening';
}

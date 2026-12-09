/// Calendar days in Asia/Hong_Kong. Hong Kong does not observe daylight saving.
const Duration hkOffset = Duration(hours: 8);

DateTime hkNow([DateTime? clock]) => (clock ?? DateTime.now()).toUtc().add(hkOffset);

/// The Hong Kong calendar day of [clock], stored as a UTC date with no time.
DateTime hkToday([DateTime? clock]) {
  final hk = hkNow(clock);
  return DateTime.utc(hk.year, hk.month, hk.day);
}

DateTime dateOnly(DateTime value) =>
    DateTime.utc(value.year, value.month, value.day);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

bool isHkToday(DateTime day, [DateTime? clock]) =>
    isSameDay(dateOnly(day), hkToday(clock));

bool isAfterHkToday(DateTime day, [DateTime? clock]) =>
    dateOnly(day).isAfter(hkToday(clock));

String isoDate(DateTime day) {
  final date = dateOnly(day);
  final month = date.month.toString().padLeft(2, '0');
  final dayOfMonth = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$dayOfMonth';
}

DateTime parseIsoDate(String value) {
  final parts = value.split('-');
  return DateTime.utc(
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]),
  );
}

/// Inclusive window ending on the Hong Kong today. Index 0 is the oldest day.
List<DateTime> windowEndingToday(int days, [DateTime? clock]) {
  final today = hkToday(clock);
  return [
    for (var i = days - 1; i >= 0; i--) today.subtract(Duration(days: i)),
  ];
}

const List<String> _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _months = [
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

String weekdayName(DateTime day) => _weekdays[day.weekday - 1];

String monthName(DateTime day) => _months[day.month - 1];

/// THURSDAY, MAY 14
String eyebrowDate(DateTime day) =>
    '${weekdayName(day).toUpperCase()}, ${monthName(day).toUpperCase()} ${day.day}';

/// Wednesday, May 13
String longDate(DateTime day) =>
    '${weekdayName(day)}, ${monthName(day)} ${day.day}';

/// May 2026
String monthLabel(DateTime day) => '${monthName(day)} ${day.year}';

/// 8–14 Dec 2026, or 25 Nov – 1 Dec 2026 when the window crosses a month.
String rangeLabel(DateTime start, DateTime end) {
  String shortMonth(DateTime day) => monthName(day).substring(0, 3);
  if (start.year == end.year && start.month == end.month) {
    return '${start.day}–${end.day} ${shortMonth(end)} ${end.year}';
  }
  if (start.year == end.year) {
    return '${start.day} ${shortMonth(start)} – ${end.day} ${shortMonth(end)} ${end.year}';
  }
  return '${start.day} ${shortMonth(start)} ${start.year} – ${end.day} ${shortMonth(end)} ${end.year}';
}

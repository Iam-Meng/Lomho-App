import 'package:intl/intl.dart';

DateTime _dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// "Monday, 9 November"
String formatLongDate(DateTime date) {
  return DateFormat('EEEE, d MMMM').format(date);
}

/// "November 2026"
String formatMonthYear(DateTime date) {
  return DateFormat('MMMM yyyy').format(date);
}

/// "Today, 7:45 AM" / "Yesterday, 9:12 PM" / "3 Nov, 2:00 PM"
String formatRecordTime(DateTime when, {DateTime? now}) {
  final DateTime today = _dayOnly(now ?? DateTime.now());
  final int diff = today.difference(_dayOnly(when)).inDays;
  final String time = DateFormat('h:mm a').format(when);
  if (diff == 0) return 'Today, $time';
  if (diff == 1) return 'Yesterday, $time';
  return '${DateFormat('d MMM').format(when)}, $time';
}

/// "9 days left" / "Last day" / "Ended". The end day is included.
String daysLeftLabel(DateTime end, {DateTime? now}) {
  final DateTime today = _dayOnly(now ?? DateTime.now());
  final int left = _dayOnly(end).difference(today).inDays + 1;
  if (left <= 0) return 'Ended';
  if (left == 1) return 'Last day';
  return '$left days left';
}

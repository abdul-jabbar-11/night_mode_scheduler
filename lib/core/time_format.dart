import 'package:flutter/material.dart';

const weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const weekdayShort = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

extension TimeOfDayX on TimeOfDay {
  int get totalMinutes => hour * 60 + minute;

  /// "10:30 PM"
  String get label {
    final h = hourOfPeriod == 0 ? 12 : hourOfPeriod;
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m ${period == DayPeriod.am ? 'AM' : 'PM'}';
  }

  static TimeOfDay fromMinutes(int minutes) =>
      TimeOfDay(hour: minutes ~/ 60 % 24, minute: minutes % 60);
}

/// Time from [bed] until [wake], always positive (wraps over midnight).
Duration sleepDuration(TimeOfDay bed, TimeOfDay wake) {
  final diff = (wake.totalMinutes - bed.totalMinutes) % (24 * 60);
  return Duration(minutes: diff == 0 ? 24 * 60 : diff);
}

/// "7h 30m"
String formatDuration(Duration d) {
  final m = (d.inMinutes % 60).toString().padLeft(2, '0');
  return '${d.inHours}h ${m}m';
}

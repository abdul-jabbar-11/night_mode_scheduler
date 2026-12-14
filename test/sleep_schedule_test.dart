import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:night_mode_scheduler/core/time_format.dart';
import 'package:night_mode_scheduler/models/sleep_schedule.dart';

void main() {
  test('repeat label is human readable', () {
    expect(SleepSchedule.defaults[0].repeatLabel, 'Monday – Friday');
    expect(SleepSchedule.defaults[1].repeatLabel, 'Saturday');
    expect(SleepSchedule.defaults[2].repeatLabel, 'Sunday');
  });

  test('time label uses 12-hour clock', () {
    expect(const TimeOfDay(hour: 22, minute: 30).label, '10:30 PM');
    expect(const TimeOfDay(hour: 0, minute: 5).label, '12:05 AM');
  });

  test('sleep duration wraps over midnight', () {
    final d = sleepDuration(
      const TimeOfDay(hour: 22, minute: 30),
      const TimeOfDay(hour: 6, minute: 30),
    );
    expect(formatDuration(d), '8h 00m');
  });

  test('json round trip keeps data', () {
    final original = SleepSchedule.defaults[0];
    final copy = SleepSchedule.fromJson(original.toJson());
    expect(copy.bedtime, original.bedtime);
    expect(copy.days, original.days);
    expect(copy.enabled, original.enabled);
  });
}

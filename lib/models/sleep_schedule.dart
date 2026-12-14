import 'package:flutter/material.dart';

import '../core/time_format.dart';

/// One sleep routine: when to go to bed, when to wake up and on which days.
/// [days] uses [DateTime.monday] (1) … [DateTime.sunday] (7).
@immutable
class SleepSchedule {
  const SleepSchedule({
    required this.id,
    required this.bedtime,
    required this.wakeUp,
    required this.days,
    this.enabled = true,
  });

  final int id;
  final TimeOfDay bedtime;
  final TimeOfDay wakeUp;
  final Set<int> days;
  final bool enabled;

  /// Example data shown on first launch.
  static const defaults = <SleepSchedule>[
    SleepSchedule(
      id: 1,
      bedtime: TimeOfDay(hour: 22, minute: 30),
      wakeUp: TimeOfDay(hour: 6, minute: 30),
      days: {1, 2, 3, 4, 5},
    ),
    SleepSchedule(
      id: 2,
      bedtime: TimeOfDay(hour: 23, minute: 0),
      wakeUp: TimeOfDay(hour: 7, minute: 0),
      days: {6},
    ),
    SleepSchedule(
      id: 3,
      bedtime: TimeOfDay(hour: 22, minute: 0),
      wakeUp: TimeOfDay(hour: 6, minute: 0),
      days: {7},
      enabled: false,
    ),
  ];

  SleepSchedule copyWith({
    TimeOfDay? bedtime,
    TimeOfDay? wakeUp,
    Set<int>? days,
    bool? enabled,
  }) =>
      SleepSchedule(
        id: id,
        bedtime: bedtime ?? this.bedtime,
        wakeUp: wakeUp ?? this.wakeUp,
        days: days ?? this.days,
        enabled: enabled ?? this.enabled,
      );

  /// "Monday – Friday", "Saturday", "Sat, Sun", "Every day".
  String get repeatLabel {
    final sorted = days.toList()..sort();
    if (sorted.isEmpty) return 'Never';
    if (sorted.length == 7) return 'Every day';
    if (sorted.length == 1) return weekdayNames[sorted.first - 1];
    final contiguous = sorted.last - sorted.first == sorted.length - 1;
    if (contiguous && sorted.length >= 3) {
      return '${weekdayNames[sorted.first - 1]} – '
          '${weekdayNames[sorted.last - 1]}';
    }
    return sorted.map((d) => weekdayShort[d - 1]).join(', ');
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'bed': bedtime.totalMinutes,
        'wake': wakeUp.totalMinutes,
        'days': (days.toList()..sort()),
        'on': enabled,
      };

  factory SleepSchedule.fromJson(Map<String, dynamic> json) => SleepSchedule(
        id: json['id'] as int,
        bedtime: TimeOfDayX.fromMinutes(json['bed'] as int),
        wakeUp: TimeOfDayX.fromMinutes(json['wake'] as int),
        days: (json['days'] as List).cast<int>().toSet(),
        enabled: json['on'] as bool,
      );
}

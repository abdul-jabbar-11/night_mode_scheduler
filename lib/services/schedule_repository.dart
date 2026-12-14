import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/sleep_schedule.dart';

/// Stores the schedules locally as a single JSON string.
class ScheduleRepository {
  static const _key = 'sleep_schedules_v1';

  /// Returns `null` when nothing has been saved yet (or the data is corrupt).
  Future<List<SleepSchedule>?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return null;
    try {
      return (jsonDecode(raw) as List)
          .map((e) => SleepSchedule.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Could not read saved schedules: $e');
      return null;
    }
  }

  Future<void> save(List<SleepSchedule> schedules) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(schedules.map((s) => s.toJson()).toList()),
    );
  }
}

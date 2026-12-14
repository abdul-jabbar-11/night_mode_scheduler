import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/sleep_schedule.dart';
import '../services/notification_service.dart';
import '../services/schedule_repository.dart';

/// Holds the list of schedules, saves them and keeps reminders in sync.
class ScheduleController extends ChangeNotifier {
  ScheduleController({
    required ScheduleRepository repository,
    required NotificationService notifications,
  })  : _repository = repository,
        _notifications = notifications;

  final ScheduleRepository _repository;
  final NotificationService _notifications;

  List<SleepSchedule> _schedules = [];
  List<SleepSchedule> get schedules => List.unmodifiable(_schedules);

  Future<void> load() async {
    _schedules = await _repository.load() ?? List.of(SleepSchedule.defaults);
    notifyListeners();
    unawaited(_syncReminders());
  }

  int get nextId =>
      _schedules.fold<int>(0, (max, s) => s.id > max ? s.id : max) + 1;

  /// Asks for notification permission and, once granted, schedules the
  /// reminders of the schedules that are already saved.
  Future<bool> requestPermissions() async {
    final granted = await _notifications.requestPermissions();
    if (granted) await _syncReminders();
    return granted;
  }

  /// Adds a new schedule or replaces the one with the same id.
  Future<void> save(SleepSchedule schedule) async {
    if (schedule.enabled) await _notifications.requestPermissions();
    final index = _schedules.indexWhere((s) => s.id == schedule.id);
    if (index == -1) {
      _schedules.add(schedule);
    } else {
      _schedules[index] = schedule;
    }
    _schedules.sort((a, b) => a.id.compareTo(b.id));
    await _commit();
  }

  Future<void> setEnabled(SleepSchedule schedule, bool enabled) =>
      save(schedule.copyWith(enabled: enabled));

  Future<void> remove(int id) async {
    _schedules.removeWhere((s) => s.id == id);
    await _commit();
  }

  Future<void> _commit() async {
    notifyListeners();
    await _repository.save(_schedules);
    await _syncReminders();
  }

  Future<void> _syncReminders() async {
    try {
      await _notifications.sync(_schedules);
    } catch (e) {
      // Reminders failing must never break the UI.
      debugPrint('Could not schedule reminders: $e');
    }
  }
}

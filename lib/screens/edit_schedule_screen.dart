import 'package:flutter/material.dart';

import '../controllers/schedule_scope.dart';
import '../core/app_colors.dart';
import '../core/time_format.dart';
import '../models/sleep_schedule.dart';
import '../widgets/day_selector.dart';
import '../widgets/moon_art.dart';
import '../widgets/neon_buttons.dart';
import '../widgets/screen_header.dart';

/// Add a new schedule, or edit [initial] when it is given.
class EditScheduleScreen extends StatefulWidget {
  const EditScheduleScreen({super.key, this.initial, required this.defaultDay});

  final SleepSchedule? initial;

  /// Day pre-selected for a new schedule.
  final int defaultDay;

  @override
  State<EditScheduleScreen> createState() => _EditScheduleScreenState();
}

class _EditScheduleScreenState extends State<EditScheduleScreen> {
  late TimeOfDay _bedtime =
      widget.initial?.bedtime ?? const TimeOfDay(hour: 22, minute: 30);
  late TimeOfDay _wakeUp =
      widget.initial?.wakeUp ?? const TimeOfDay(hour: 6, minute: 30);
  late final Set<int> _days =
      widget.initial?.days.toSet() ?? {widget.defaultDay};

  bool get _isEditing => widget.initial != null;

  Future<void> _pickTime({required bool bedtime}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: bedtime ? _bedtime : _wakeUp,
      helpText: bedtime ? 'BEDTIME' : 'WAKE UP',
    );
    if (picked == null) return;
    setState(() {
      if (bedtime) {
        _bedtime = picked;
      } else {
        _wakeUp = picked;
      }
    });
  }

  void _toggleDay(int day) =>
      setState(() => _days.contains(day) ? _days.remove(day) : _days.add(day));

  Future<void> _save() async {
    final controller = ScheduleScope.of(context);
    final schedule = SleepSchedule(
      id: widget.initial?.id ?? controller.nextId,
      bedtime: _bedtime,
      wakeUp: _wakeUp,
      days: Set.of(_days),
      enabled: widget.initial?.enabled ?? true,
    );
    await controller.save(schedule);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    await ScheduleScope.of(context).remove(widget.initial!.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: ScreenHeader(
                title: _isEditing ? 'Edit schedule' : 'New schedule',
                subtitle: 'Set your bedtime and wake-up time',
                leading: HeaderIconButton(
                  icon: Icons.chevron_left_rounded,
                  tooltip: 'Back',
                  color: AppColors.textPrimary,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    const MoonArt(),
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.limeSoft,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${formatDuration(sleepDuration(_bedtime, _wakeUp))} of sleep',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.lime,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: _TimeTile(
                            icon: Icons.nightlight_round,
                            label: 'Bedtime',
                            time: _bedtime,
                            onTap: () => _pickTime(bedtime: true),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _TimeTile(
                            icon: Icons.wb_sunny_rounded,
                            label: 'Wake up',
                            time: _wakeUp,
                            onTap: () => _pickTime(bedtime: false),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Repeat',
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 12),
                    DaySelector(
                      isSelected: _days.contains,
                      onTap: _toggleDay,
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  NeonPillButton(
                    label: 'Save schedule',
                    onPressed: _days.isEmpty ? null : _save,
                  ),
                  if (_isEditing)
                    TextButton(
                      style: TextButton.styleFrom(
                          foregroundColor: AppColors.danger),
                      onPressed: _delete,
                      child: const Text('Delete schedule'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimeTile extends StatelessWidget {
  const _TimeTile({
    required this.icon,
    required this.label,
    required this.time,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final TimeOfDay time;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  time.label,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppColors.lime,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

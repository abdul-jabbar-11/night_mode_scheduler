import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/time_format.dart';
import '../models/sleep_schedule.dart';

/// Compact card showing one [SleepSchedule] with its on/off switch.
class ScheduleCard extends StatelessWidget {
  const ScheduleCard({
    super.key,
    required this.schedule,
    required this.onTap,
    required this.onToggle,
    this.dimmed = false,
  });

  final SleepSchedule schedule;
  final VoidCallback onTap;
  final ValueChanged<bool> onToggle;

  /// Fades the card, e.g. when it does not repeat on the selected day.
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final active = schedule.enabled;
    return AnimatedOpacity(
      opacity: dimmed ? 0.5 : 1,
      duration: const Duration(milliseconds: 200),
      child: Material(
        color: AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
            child: Row(
              children: [
                _MoonBadge(active: active),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _TimeBlock(
                              label: 'Bedtime', value: schedule.bedtime.label),
                          const SizedBox(width: 20),
                          _TimeBlock(
                              label: 'Wake up', value: schedule.wakeUp.label),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.repeat_rounded,
                              size: 14, color: AppColors.muted),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              schedule.repeatLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Semantics(
                  label: 'Turn schedule on or off',
                  child: Switch(value: active, onChanged: onToggle),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MoonBadge extends StatelessWidget {
  const _MoonBadge({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: active ? AppColors.limeSoft : AppColors.background,
      ),
      child: Icon(
        Icons.nightlight_round,
        size: 20,
        color: active ? AppColors.lime : AppColors.muted,
      ),
    );
  }
}

class _TimeBlock extends StatelessWidget {
  const _TimeBlock({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

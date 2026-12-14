import 'package:flutter/material.dart';

import '../controllers/schedule_controller.dart';
import '../controllers/schedule_scope.dart';
import '../core/app_colors.dart';
import '../core/time_format.dart';
import '../models/sleep_schedule.dart';
import '../widgets/day_selector.dart';
import '../widgets/neon_buttons.dart';
import '../widgets/schedule_card.dart';
import '../widgets/screen_header.dart';
import 'edit_schedule_screen.dart';

/// Screen 1 – "My Schedule".
class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  int _selectedDay = DateTime.now().weekday;

  @override
  void initState() {
    super.initState();
    // Ask for notification permission once the first frame is on screen.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ScheduleScope.of(context).requestPermissions();
    });
  }

  void _openEditor([SleepSchedule? schedule]) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            EditScheduleScreen(initial: schedule, defaultDay: _selectedDay),
      ),
    );
  }

  void _delete(ScheduleController controller, SleepSchedule schedule) {
    controller.remove(schedule.id);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: const Text('Schedule deleted'),
          action: SnackBarAction(
            label: 'UNDO',
            onPressed: () => controller.save(schedule),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final controller = ScheduleScope.of(context);

    return SafeArea(
      bottom: false,
      child: Stack(
        children: [
          ListenableBuilder(
            listenable: controller,
            builder: (context, _) {
              final schedules = controller.schedules;
              return CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ScreenHeader(
                            title: 'My Schedule',
                            subtitle: 'Manage your sleep routine',
                            trailing: HeaderIconButton(
                              icon: Icons.calendar_today_rounded,
                              tooltip: 'Jump to today',
                              onPressed: () => setState(
                                  () => _selectedDay = DateTime.now().weekday),
                            ),
                          ),
                          const SizedBox(height: 20),
                          DaySelector(
                            showDates: true,
                            isSelected: (d) => d == _selectedDay,
                            onTap: (d) => setState(() => _selectedDay = d),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            '${weekdayNames[_selectedDay - 1]} schedules',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),
                  ),
                  if (schedules.isEmpty)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: _EmptyState(),
                    )
                  else
                    SliverPadding(
                      // Extra bottom space so the last card clears the button.
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                      sliver: SliverList.separated(
                        itemCount: schedules.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, i) {
                          final s = schedules[i];
                          return Dismissible(
                            key: ValueKey(s.id),
                            direction: DismissDirection.endToStart,
                            background: const _DeleteBackground(),
                            onDismissed: (_) => _delete(controller, s),
                            child: ScheduleCard(
                              schedule: s,
                              dimmed: !s.days.contains(_selectedDay),
                              onTap: () => _openEditor(s),
                              onToggle: (v) => controller.setEnabled(s, v),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              );
            },
          ),
          Positioned(
            right: 20,
            bottom: 16,
            child: NeonCircleButton(
              icon: Icons.add_rounded,
              tooltip: 'Add schedule',
              onPressed: _openEditor,
            ),
          ),
        ],
      ),
    );
  }
}

class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 24),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.danger),
      ),
      child: const Icon(Icons.delete_outline_rounded, color: AppColors.danger),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(bottom: 100),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.nightlight_round, size: 40, color: AppColors.muted),
            SizedBox(height: 12),
            Text(
              'No schedules yet',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 4),
            Text(
              'Tap + to plan your first bedtime.',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

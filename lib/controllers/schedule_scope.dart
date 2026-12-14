import 'package:flutter/widgets.dart';

import 'schedule_controller.dart';

/// Makes the [ScheduleController] reachable from any screen without
/// extra packages. Listen to it with a [ListenableBuilder].
class ScheduleScope extends InheritedWidget {
  const ScheduleScope({
    super.key,
    required this.controller,
    required super.child,
  });

  final ScheduleController controller;

  static ScheduleController of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<ScheduleScope>();
    assert(scope != null, 'No ScheduleScope found in the widget tree');
    return scope!.controller;
  }

  @override
  bool updateShouldNotify(ScheduleScope oldWidget) => false;
}

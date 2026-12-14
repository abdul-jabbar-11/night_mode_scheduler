import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'controllers/schedule_controller.dart';
import 'controllers/schedule_scope.dart';
import 'core/app_colors.dart';
import 'core/app_theme.dart';
import 'screens/home_shell.dart';
import 'services/notification_service.dart';
import 'services/schedule_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Portrait, edge-to-edge, light status-bar icons on the dark background.
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.light,
    systemNavigationBarContrastEnforced: false,
  ));

  await NotificationService.instance.init();
  final controller = ScheduleController(
    repository: ScheduleRepository(),
    notifications: NotificationService.instance,
  );
  await controller.load();

  runApp(NightModeApp(controller: controller));
}

class NightModeApp extends StatelessWidget {
  const NightModeApp({super.key, required this.controller});

  final ScheduleController controller;

  @override
  Widget build(BuildContext context) {
    return ScheduleScope(
      controller: controller,
      child: MaterialApp(
        title: 'Night Mode Scheduler',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        color: AppColors.background,
        home: const HomeShell(),
      ),
    );
  }
}

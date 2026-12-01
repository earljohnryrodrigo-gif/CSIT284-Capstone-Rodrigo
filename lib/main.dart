import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'screens/student_home_screen.dart';
import 'services/attendance_service.dart';
import 'services/firestore_attendance_service.dart';
import 'theme/app_theme.dart';
import 'theme/theme_controller.dart';
import 'utils/app_constants.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final controller = ThemeController();
  await controller.load();

  final AttendanceService service = FirestoreAttendanceService();
  runApp(AttendanceApp(service: service, themeController: controller));
}

class AttendanceApp extends StatelessWidget {
  final AttendanceService service;
  final ThemeController themeController;

  const AttendanceApp({
    super.key,
    required this.service,
    required this.themeController,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: themeController,
      builder: (context, _) {
        return MaterialApp(
          title: kAppName,
          debugShowCheckedModeBanner: false,
      theme: AppTheme.light(themeController.accentColor),
      darkTheme: AppTheme.dark(themeController.accentColor),
      themeMode: themeController.mode,
          home: StudentHomeScreen(service: service, themeController: themeController),
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import 'screens/splash_screen.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await _initApp();

  runApp(const TodoApp());
}

Future<void> _initApp() async {
  await NotificationService.init();

  // 🔔 Android 13+ notification permission
  await Permission.notification.request();

  // ⚠️ IMPORTANT: scheduleExactAlarm is NOT always available via permission_handler
  // So we guard it safely
  final exactAlarmStatus = await Permission.scheduleExactAlarm.status;
  if (!exactAlarmStatus.isGranted) {
    await Permission.scheduleExactAlarm.request();
  }
}

class TodoApp extends StatelessWidget {
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Todo App',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: const SplashScreen(),
    );
  }
}
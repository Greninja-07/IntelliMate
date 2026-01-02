import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'logic/automation_provider.dart';
import 'ui/screens/dashboard_screen.dart';
import 'utils/permission_helper.dart';
import 'services/notifications/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await PermissionHelper.requestRequiredPermissions();

  await NotificationService.init();

  // Create provider instance
  final automationProvider = AutomationProvider();

  // Initialize Hive and ML services

  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider.value(value: automationProvider)],
      child: const IntelliMateApp(),
    ),
  );

  automationProvider.init();
}

class IntelliMateApp extends StatelessWidget {
  const IntelliMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'IntelliMate Pro',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const DashboardScreen(),
    );
  }
}

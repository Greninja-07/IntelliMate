import 'package:workmanager/workmanager.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter/foundation.dart';
import '../../data/models/automation_rule.dart';
import '../notifications/notification_service.dart';

// Const task name
const String simplePeriodicTask = "com.intellimate.periodic_check";

// --- The Top-Level Function ---
// This MUST be outside any class. It runs in a separate Isolate.
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      // 1. Initialize dependencies in this new Isolate
      await Hive.initFlutter();
      
      // 2. Register Adapters (Must match main.dart)
      if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(TriggerTypeAdapter());
      if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(ActionTypeAdapter());
      if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(AutomationRuleAdapter());

      // 3. Open the Database
      final box = await Hive.openBox<AutomationRule>('automations');
      final rules = box.values.where((r) => r.isActive).toList();

      if (rules.isEmpty) return Future.value(true);

      // 4. Initialize Notifications
      final notifService = NotificationService();
      await notifService.init();

      // 5. The Engine Loop
      final now = DateTime.now();
      final currentTimeStr = "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";
      
      for (var rule in rules) {
        bool shouldTrigger = false;

        // --- TRIGGER LOGIC ---
        if (rule.triggerType == TriggerType.time) {
          // Simple string match: "08:30" == "08:30"
          // Note: Workmanager runs every 15m min on Android. 
          // For exact time, we'd check if time is within a window.
          if (rule.triggerData == currentTimeStr) {
            shouldTrigger = true;
          }
        } 
        // Add other trigger checks here (Location, etc.)

        // --- ACTION LOGIC ---
        if (shouldTrigger) {
           await notifService.showNotification(
             "Automation Executed", 
             "Running: ${rule.name}"
           );
           
           // If Action is 'smartReply', run ML logic here
        }
      }

      return Future.value(true);

    } catch (e) {
      if (kDebugMode) print("Background Error: $e");
      return Future.value(false);
    }
  });
}

// --- Manager Class for UI to call ---
class BackgroundEngine {
  static Future<void> init() async {
    await Workmanager().initialize(
      callbackDispatcher,
      isInDebugMode: kDebugMode, // Prints logs to console
    );
  }

  static Future<void> registerPeriodicTask() async {
    await Workmanager().registerPeriodicTask(
      "1", // Unique Name
      simplePeriodicTask,
      frequency: const Duration(minutes: 15), // Android minimum is 15 mins
      constraints: Constraints(
        networkType: NetworkType.connected, // Only run if online (optional)
      ),
    );
  }
}

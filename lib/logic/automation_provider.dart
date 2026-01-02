import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'dart:async';

import '../data/models/automation_rule.dart';
import '../services/notifications/notification_service.dart';

class AutomationProvider extends ChangeNotifier {
  late Box<AutomationRule> _box;
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;

  // ---------------- INIT ----------------
  Future<void> init() async {
    if (_isInitialized) return;

    await Hive.initFlutter();

    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(TriggerTypeAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(ActionTypeAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(AutomationRuleAdapter());
    }

    _box = await Hive.openBox<AutomationRule>('automations');

    _isInitialized = true;
    notifyListeners();

    _startAutomationLoop();
  }

  // ---------------- DATA ----------------
  List<AutomationRule> get rules {
    if (!_isInitialized) return [];
    return _box.values.toList();
  }

  Future<void> addRule(AutomationRule rule) async {
    debugPrint("✅ addRule called: ${rule.name}");
    await _box.put(rule.id, rule);
    notifyListeners();
  }

  Future<void> deleteRule(String id) async {
    await _box.delete(id);
    notifyListeners();
  }

  Future<void> toggleRule(String id) async {
    final rule = _box.get(id);
    if (rule == null) return;

    rule.isActive = !rule.isActive;
    await rule.save();
    notifyListeners();
  }

  // ---------------- AUTOMATION LOOP ----------------
  void _startAutomationLoop() {
    Timer.periodic(const Duration(minutes: 1), (_) {
      final now = DateTime.now();
      final currentTime =
          "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";

      for (final rule in rules) {
        if (!rule.isActive) continue;

        if (rule.triggerType == TriggerType.time &&
            rule.triggerData == currentTime) {
          _executeRule(rule);
        }
      }
    });
  }

  // ---------------- ACTION EXECUTION ----------------
  void _executeRule(AutomationRule rule) {
    debugPrint(" Executing rule: ${rule.name}");

    if (rule.actionType == ActionType.notification) {
      NotificationService.showNotification(
        title: "IntelliMate",
        body: rule.name,
      );
    }
  }
}

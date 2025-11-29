import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../data/models/automation_rule.dart';

class AutomationProvider extends ChangeNotifier {
  late Box<AutomationRule> _box;
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;

  // --- Initialization ---
  Future<void> init() async {
    if (_isInitialized) return;
    
    // Register Adapters (Ensure you ran build_runner)
    Hive.registerAdapter(AutomationRuleAdapter());
    Hive.registerAdapter(TriggerTypeAdapter());
    Hive.registerAdapter(ActionTypeAdapter());

    // Open Box
    await Hive.initFlutter();
    _box = await Hive.openBox<AutomationRule>('automations');
    
    _isInitialized = true;
    notifyListeners();
  }

  // --- CRUD Operations ---
  List<AutomationRule> get rules => _box.values.toList();

  Future<void> addRule(AutomationRule rule) async {
    await _box.put(rule.id, rule);
    notifyListeners();
  }

  Future<void> deleteRule(String id) async {
    await _box.delete(id);
    notifyListeners();
  }

  Future<void> toggleRule(String id) async {
    final rule = _box.get(id);
    if (rule != null) {
      rule.isActive = !rule.isActive;
      rule.save(); // HiveObject convenient save method
      notifyListeners();
    }
  }

  // --- Engine Logic ---
  // In a real app, this is called by a Background Service
  void checkTriggers() {
    // Example: Check time triggers
    final now = DateTime.now();
    final timeString = "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";

    for (var rule in rules) {
      if (rule.isActive && rule.triggerType == TriggerType.time) {
        if (rule.triggerData == timeString) {
          if (kDebugMode) print("⚡ Executing Rule: ${rule.name}");
          // Here you would call executeAction(rule);
        }
      }
    }
  }
}

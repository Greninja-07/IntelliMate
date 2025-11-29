import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'automation_rule.g.dart'; // Run 'flutter pub run build_runner build' to generate this

@HiveType(typeId: 0)
enum TriggerType {
  @HiveField(0) time,
  @HiveField(1) location,
  @HiveField(2) clipboard,
  @HiveField(3) voice,
  @HiveField(4) battery,
  @HiveField(5) wifi
}

@HiveType(typeId: 1)
enum ActionType {
  @HiveField(0) notification,
  @HiveField(1) smartReply,
  @HiveField(2) classifyText
}

@HiveType(typeId: 2)
class AutomationRule extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  bool isActive;

  @HiveField(3)
  TriggerType triggerType;

  @HiveField(4)
  ActionType actionType;

  @HiveField(5)
  String? triggerData; // Stores time like "08:00" or location coords

  AutomationRule({
    String? id,
    required this.name,
    this.isActive = true,
    required this.triggerType,
    required this.actionType,
    this.triggerData,
  }) : id = id ?? const Uuid().v4();

  // 1. Convert Rule to Map
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'isActive': isActive,
      'triggerType': triggerType.index, // Save enum index
      'actionType': actionType.index,
      'triggerData': triggerData,
    };
  }

  // 2. Create Rule from Map
  factory AutomationRule.fromMap(Map<String, dynamic> map) {
    return AutomationRule(
      name: map['name'],
      isActive: map['isActive'] ?? true,
      triggerType: TriggerType.values[map['triggerType']],
      actionType: ActionType.values[map['actionType']],
      triggerData: map['triggerData'],
    );
  }

  // 3. ENCODE: Rule -> Base64 String (The "Secret Code")
  String toEncodedString() {
    final jsonString = jsonEncode(toMap());
    final bytes = utf8.encode(jsonString);
    final base64Str = base64Encode(bytes);
    return "INTM8_RULE::$base64Str::END"; // Custom wrapper
  }

  // 4. DECODE: Base64 String -> Rule
  static AutomationRule? fromEncodedString(String text) {
    try {
      // Find the pattern INTM8_RULE::...::END
      final regex = RegExp(r'INTM8_RULE::(.*)::END');
      final match = regex.firstMatch(text);
      
      if (match != null) {
        final base64Str = match.group(1)!;
        // Clean up whitespace that OCR might have added
        final cleanBase64 = base64Str.replaceAll(RegExp(r'\s+'), '');
        
        final bytes = base64Decode(cleanBase64);
        final jsonString = utf8.decode(bytes);
        final map = jsonDecode(jsonString);
        return AutomationRule.fromMap(map);
      }
    } catch (e) {
      debugPrint("Decoding error: $e");
    }
    return null;
  }
}

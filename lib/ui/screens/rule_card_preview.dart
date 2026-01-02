import 'package:flutter/material.dart';
import '../../data/models/automation_rule.dart';
import 'package:flutter/services.dart';


class RuleCardPreview extends StatelessWidget {
  final AutomationRule rule;

  const RuleCardPreview({super.key, required this.rule});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("IntelliCard")),
      body: Center(
        child: RepaintBoundary(
          child: Container(
            width: 320,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(blurRadius: 8, color: Colors.black12),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(rule.name,
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text("Trigger: ${rule.triggerType.name}"),
                Text("Action: ${rule.actionType.name}"),
                const SizedBox(height: 12),
                Text(
                  rule.toEncodedString(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 10),
                ),
                const SizedBox(height: 12),
                const Text(
                  "Share this card to import automation",
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 8),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.share, size: 18, color: Colors.blue),
                      SizedBox(width: 6),
                      Text(
                        "Share IntelliCard",
                        style: TextStyle(
                          color: Colors.blue,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

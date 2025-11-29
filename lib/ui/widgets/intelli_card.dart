import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/models/automation_rule.dart';

class IntelliCardWidget extends StatelessWidget {
  final AutomationRule rule;

  const IntelliCardWidget({super.key, required this.rule});

  @override
  Widget build(BuildContext context) {
    // Determine Icons based on rule
    IconData triggerIcon = _getTriggerIcon(rule.triggerType);
    IconData actionIcon = _getActionIcon(rule.actionType);

    return Container(
      width: 350,
      height: 500,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF2C3E50), // Charcoal
            Color(0xFF4C5E70), // Lighter Charcoal
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFD4AF37), width: 4), // Gold Border
      ),
      child: Stack(
        children: [
          // Background Decor
          Positioned(
            right: -50,
            top: -50,
            child: Icon(triggerIcon, size: 250, color: Colors.white.withOpacity(0.05)),
          ),

          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("INTELLIMATE", style: GoogleFonts.oswald(color: const Color(0xFFD4AF37), fontSize: 18, letterSpacing: 2)),
                    const Icon(Icons.nfc, color: Color(0xFFD4AF37)),
                  ],
                ),
                const SizedBox(height: 40),

                // Title
                Text(
                  rule.name.toUpperCase(),
                  style: GoogleFonts.playfairDisplay(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),

                // Flow Visual
                Row(
                  children: [
                    _buildIconCircle(triggerIcon),
                    const Expanded(child: Divider(color: Colors.white24, thickness: 2)),
                    _buildIconCircle(actionIcon),
                  ],
                ),
                
                const Spacer(),

                // THE SECRET SAUCE: The Data String
                // We display this cleanly so OCR can read it.
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("DIGITAL SIGNATURE:", style: GoogleFonts.shareTechMono(color: Colors.grey, fontSize: 10)),
                      const SizedBox(height: 4),
                      Text(
                        rule.toEncodedString(),
                        style: GoogleFonts.shareTechMono(color: const Color(0xFFD4AF37), fontSize: 12),
                        textAlign: TextAlign.justify,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIconCircle(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFD4AF37)),
      ),
      child: Icon(icon, color: Colors.white, size: 30),
    );
  }

  IconData _getTriggerIcon(TriggerType t) {
    switch(t) {
      case TriggerType.time: return Icons.access_time;
      case TriggerType.location: return Icons.location_on;
      case TriggerType.battery: return Icons.battery_charging_full;
      case TriggerType.wifi: return Icons.wifi;
      default: return Icons.smart_toy;
    }
  }

  IconData _getActionIcon(ActionType a) {
    switch(a) {
      case ActionType.notification: return Icons.notifications;
      case ActionType.smartReply: return Icons.message;
      default: return Icons.bolt;
    }
  }
}

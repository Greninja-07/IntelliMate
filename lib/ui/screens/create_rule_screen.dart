import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/automation_rule.dart';
import '../../logic/automation_provider.dart';
import '../widgets/glass_card.dart';

class CreateRuleScreen extends StatefulWidget {
  const CreateRuleScreen({super.key});

  @override
  State<CreateRuleScreen> createState() => _CreateRuleScreenState();
}

class _CreateRuleScreenState extends State<CreateRuleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  // Dynamic State
  TriggerType _selectedTrigger = TriggerType.time;
  ActionType _selectedAction = ActionType.notification;
  String? _triggerData;

  // Trigger Data Holders
  TimeOfDay _selectedTime = const TimeOfDay(hour: 8, minute: 0);
  final _triggerDataController =
      TextEditingController(); // For clipboard/voice text
  double _batteryLevel = 20.0; // Default battery threshold

  // Action Data Holders
  final _actionDataController =
      TextEditingController(); // For notification message

  @override
  void dispose() {
    _nameController.dispose();
    _triggerDataController.dispose();
    _actionDataController.dispose();
    super.dispose();
  }

  void _saveRule() {
    if (_formKey.currentState!.validate()) {
      // 1. Prepare Trigger Data based on type
      String finalTriggerData = "";

      switch (_selectedTrigger) {
        case TriggerType.time:
          final hour = _selectedTime.hour.toString().padLeft(2, '0');
          final minute = _selectedTime.minute.toString().padLeft(2, '0');
          finalTriggerData = "$hour:$minute";
          break;
        case TriggerType.battery:
          finalTriggerData = _batteryLevel.toInt().toString();
          break;
        case TriggerType.wifi:
        case TriggerType.voice:
        case TriggerType.location:
          finalTriggerData = _triggerDataController.text;
          break;
        case TriggerType.clipboard:
          finalTriggerData = "ANY"; // Default for clipboard
          break;
      }

      // 2. Create Object
      final newRule = AutomationRule(
        name: _nameController.text,
        triggerType: _selectedTrigger,
        actionType: _selectedAction,
        triggerData: finalTriggerData,
        // For simplicity, we store action message in a hypothetical 'actionData'
        // In a real app, you'd add an 'actionData' field to your AutomationRule model.
        // For now, we assume the Rule model has it or we just use it for the name.
      );
      debugPrint("🟢 Rule created: ${newRule.name}");

      // 3. Save via Provider
      debugPrint("🟡 Calling addRule()");

      Provider.of<AutomationProvider>(context, listen: false).addRule(newRule);

      ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Automation created successfully"),
        behavior: SnackBarBehavior.floating,
      ),
    );


      // 4. Close
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Automation Created Successfully"),
          backgroundColor: AppTheme.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text("New Automation", style: AppTheme.textTheme.displayMedium),
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppTheme.primary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- SECTION 1: IDENTITY ---
              Text("Name your rule", style: AppTheme.textTheme.bodyMedium),
              const SizedBox(height: 10),
              TextFormField(
                controller: _nameController,
                style: AppTheme.textTheme.bodyLarge,
                decoration: _inputDecoration("E.g., Morning Briefing"),
                validator: (val) => val!.isEmpty ? "Please enter a name" : null,
              ),

              const SizedBox(height: 30),

              // --- SECTION 2: TRIGGER ---
              _buildSectionHeader("When this happens...", Icons.flash_on),
              const SizedBox(height: 15),
              GlassCard(
                padding: 20,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButtonFormField<TriggerType>(
                      value: _selectedTrigger,
                      decoration: _inputDecoration("Select Trigger"),
                      items: TriggerType.values.map((type) {
                        return DropdownMenuItem(
                          value: type,
                          child: Text(_formatEnum(type.name)),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedTrigger = val!;

                          // Battery trigger default setup
                          if (_selectedTrigger == TriggerType.battery) {
                            _triggerData = "20"; // battery threshold %
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 20),
                    // Dynamic Trigger Input
                    AnimatedSwitcher(
                      duration: 300.ms,
                      child: _buildDynamicTriggerInput(),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // --- SECTION 3: ACTION ---
              _buildSectionHeader("Then do this...", Icons.play_circle_fill),
              const SizedBox(height: 15),
              GlassCard(
                padding: 20,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButtonFormField<ActionType>(
                      value: _selectedAction,
                      decoration: _inputDecoration("Select Action"),
                      items: ActionType.values.map((type) {
                        return DropdownMenuItem(
                          value: type,
                          child: Text(_formatEnum(type.name)),
                        );
                      }).toList(),
                      onChanged: (val) =>
                          setState(() => _selectedAction = val!),
                    ),
                    const SizedBox(height: 20),
                    // Dynamic Action Input
                    TextFormField(
                      controller: _actionDataController,
                      decoration: _inputDecoration(
                        _selectedAction == ActionType.notification
                            ? "Message to display"
                            : "Configuration details",
                      ),
                      validator: (val) => val!.isEmpty ? "Required" : null,
                      maxLines: 2,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 50),

              // --- SAVE BUTTON ---
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _saveRule,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 5,
                  ),
                  child: Text(
                    "Create Automation",
                    style: AppTheme.textTheme.labelLarge?.copyWith(
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  // --- Helpers ---

  Widget _buildDynamicTriggerInput() {
    // This Key ensures the widget rebuilds completely when type changes
    final key = ValueKey(_selectedTrigger);

    switch (_selectedTrigger) {
      case TriggerType.time:
        return InkWell(
          key: key,
          onTap: () async {
            final time = await showTimePicker(
              context: context,
              initialTime: _selectedTime,
            );
            if (time != null) setState(() => _selectedTime = time);
          },
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade400),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Time: ${_selectedTime.format(context)}",
                  style: AppTheme.textTheme.bodyLarge,
                ),
                const Icon(Icons.access_time, color: AppTheme.primary),
              ],
            ),
          ),
        );

      case TriggerType.battery:
        return Column(
          key: key,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Trigger when battery is below: ${_batteryLevel.toInt()}%"),
            Slider(
              value: _batteryLevel,
              min: 5,
              max: 100,
              divisions: 19,
              activeColor: AppTheme.primary,
              label: "${_batteryLevel.toInt()}%",
              onChanged: (val) => setState(() => _batteryLevel = val),
            ),
          ],
        );

      case TriggerType.wifi:
        return TextFormField(
          key: key,
          controller: _triggerDataController,
          decoration: _inputDecoration("Enter Wi-Fi Name (SSID)"),
          validator: (val) => val!.isEmpty ? "Required" : null,
        );

      case TriggerType.clipboard:
        return Container(
          key: key,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.secondary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Row(
            children: [
              Icon(Icons.info_outline, size: 20, color: AppTheme.secondary),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  "Automation runs when you copy text matching a specific pattern (AI).",
                ),
              ),
            ],
          ),
        );

      case TriggerType.voice:
      case TriggerType.location:
        return TextFormField(
          key: key,
          controller: _triggerDataController,
          decoration: _inputDecoration(
            _selectedTrigger == TriggerType.voice
                ? "Voice Command (e.g., 'Good Morning')"
                : "Location Coordinates (lat,lng)",
          ),
          validator: (val) => val!.isEmpty ? "Required" : null,
        );
    }
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.secondary, size: 24),
        const SizedBox(width: 10),
        Text(
          title,
          style: AppTheme.textTheme.displayMedium?.copyWith(fontSize: 20),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      labelText: hint,
      filled: true,
      fillColor: Colors.white.withOpacity(0.5),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppTheme.primary, width: 2),
      ),
    );
  }

  String _formatEnum(String s) => "${s[0].toUpperCase()}${s.substring(1)}";
}

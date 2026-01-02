import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:widgets_to_image/widgets_to_image.dart';

// Project Imports
import '../../core/utils/permission_manager.dart';
import '../../services/ai/ml_services.dart';
import '../../ui/screens/create_rule_screen.dart';
import '../../logic/automation_provider.dart';
import '../../core/theme/app_theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/intelli_card.dart';
import '../../data/models/automation_rule.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // *******************************
  // WIDGETS-TO-IMAGE CONTROLLERS
  // *******************************
  final WidgetsToImageController _imageController = WidgetsToImageController();
  AutomationRule? _captureRule; // Temp rule to render off-screen
  final GlobalKey _cardKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      PermissionManager.requestInitialPermissions(context);
    });
  }

  // ***************************************
  // 1. SAVE RULE AS INTELLICARD IMAGE
  // ***************************************
  Future<void> _imagenizeRule(AutomationRule rule) async {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Generating IntelliCard..."),
        duration: Duration(seconds: 1),
      ),
    );

    try {
      // Attach rule
      setState(() => _captureRule = rule);
      await WidgetsBinding.instance.endOfFrame;

      // Wait until painted
      RenderRepaintBoundary? boundary =
          _cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      int retry = 0;
      while (boundary == null || boundary.debugNeedsPaint) {
        if (retry > 10) break;
        await Future.delayed(const Duration(milliseconds: 50));
        boundary =
            _cardKey.currentContext?.findRenderObject()
                as RenderRepaintBoundary?;
        retry++;
      }

      // Capture image
      final Uint8List? bytes = await _imageController.capture();

      if (bytes != null) {
        await ImageGallerySaverPlus.saveImage(
          bytes,
          quality: 100,
          name: "IntelliCard_${rule.name.replaceAll(' ', '_')}",
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Card Saved to Gallery!"),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        debugPrint("Error saving card: $e");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error saving card: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _captureRule = null);
    }
  }

  // ***************************************
  // 2. SCAN AI IMAGE + AUTO IMPORT RULE
  // ***************************************
  Future<void> _handleSmartScan() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image == null) return;
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Processing Image with AI...")),
    );

    try {
      final inputImage = InputImage.fromFilePath(image.path);
      final extractedText = await MLService().extractText(inputImage);

      if (!mounted) return;

      final AutomationRule? recoveredRule = AutomationRule.fromEncodedString(
        extractedText,
      );

      if (recoveredRule != null) {
        _showImportDialog(recoveredRule);
      } else {
        showAIResultDialog(extractedText);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Scan failed: $e"), backgroundColor: Colors.red),
      );
    }
  }

  // ***************************************
  // IMPORT DIALOG
  // ***************************************
  void _showImportDialog(AutomationRule rule) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2C3E50),
        title: const Text(
          "IntelliCard Detected",
          style: TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Icon(Icons.verified, color: Color(0xFFD4AF37), size: 48),
            ),

            if (rule.isActive)
            const Padding(
              padding: EdgeInsets.only(top: 4),
              child: Text(
                "ACTIVE",
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ),

            const SizedBox(height: 16),
            Text(
              "Rule Name: ${rule.name}",
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Trigger: ${rule.triggerType.name.toUpperCase()}",
              style: const TextStyle(color: Colors.grey),
            ),
            Text(
              "Action: ${rule.actionType.name.toUpperCase()}",
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              "Cancel",
              style: TextStyle(color: Colors.white54),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD4AF37),
            ),
            onPressed: () {
              Provider.of<AutomationProvider>(
                context,
                listen: false,
              ).addRule(rule);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Automation Imported Successfully!"),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text(
              "Import Rule",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  // ***************************************
  // AI RESULT DIALOG
  // ***************************************
  void showAIResultDialog(String text) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("AI Analysis"),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Extracted Text:",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              SelectableText(text.isEmpty ? "No text found." : text),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CreateRuleScreen()),
              );
            },
            child: const Text("Create Rule"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Close"),
          ),
        ],
      ),
    );
  }

  // ***************************************
  // MAIN UI
  // ***************************************
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AutomationProvider>();

    return Scaffold(
      body: Stack(
        children: [
          // Hidden Off-Screen Renderer
          if (_captureRule != null)
            WidgetsToImage(
              controller: _imageController,
              child: RepaintBoundary(
                key: _cardKey,
                child: Material(child: IntelliCardWidget(rule: _captureRule!)),
              ),
            ),

          // Background Bubble
          Positioned(
            top: -50,
            right: -50,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                color: AppTheme.secondary.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  Text(
                    "My Automations",
                    style: AppTheme.textTheme.displayMedium,
                  ),
                  Text(
                    "Active Rules: ${provider.rules.where((r) => r.isActive).length}",
                    style: AppTheme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 30),

                  // ML Scanner Card
                  GlassCard(
                    onTap: _handleSmartScan,
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.primary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.auto_fix_high,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "ML Scanner",
                                style: AppTheme.textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                "Tap to scan an IntelliCard or read text.",
                                style: AppTheme.textTheme.bodyMedium?.copyWith(
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ).animate().scale(delay: 200.ms),

                  const SizedBox(height: 30),

                  Expanded(
                    child: provider.rules.isEmpty
                        ? _buildEmptyState()
                        : ListView.builder(
                            itemCount: provider.rules.length,
                            itemBuilder: (ctx, index) {
                              final rule = provider.rules[index];
                              return Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: 16.0,
                                    ),
                                    child: _buildRuleTile(ctx, rule, provider),
                                  )
                                  .animate()
                                  .fadeIn(delay: (100 * index).ms)
                                  .slideX();
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CreateRuleScreen()),
        ),
        label: const Text("New Rule"),
        icon: const Icon(Icons.add),
        backgroundColor: AppTheme.primary,
      ),
    );
  }

  // ***************************************
  // RULE TILE
  // ***************************************
  Widget _buildRuleTile(
    BuildContext context,
    AutomationRule rule,
    AutomationProvider provider,
  ) {
    return GlassCard(
      isActive: rule.isActive,
      padding: 16,
      child: Row(
        children: [
          Icon(
            rule.triggerType == TriggerType.time
                ? Icons.schedule
                : Icons.smart_toy,
            color: AppTheme.primary,
          ),
          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rule.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  "${rule.triggerType.name.toUpperCase()} -> ${rule.actionType.name.toUpperCase()}",
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),

          // Save as IntelliCard
          IconButton(
            icon: const Icon(Icons.image_outlined, color: Colors.blueAccent),
            tooltip: "Save as IntelliCard",
            onPressed: () => _imagenizeRule(rule),
          ),

          // Toggle Activation
          Switch.adaptive(
            value: rule.isActive,
            activeColor: AppTheme.secondary,
            onChanged: (_) => provider.toggleRule(rule.id),
          ),

          // Delete
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppTheme.error),
            onPressed: () => provider.deleteRule(rule.id),
          ),
        ],
      ),
    );
  }

  // ***************************************
  // EMPTY STATE
  // ***************************************
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.dashboard_customize, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          const Text("No automations yet."),
        ],
      ),
    );
  }
}

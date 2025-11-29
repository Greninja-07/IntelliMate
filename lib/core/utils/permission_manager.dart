import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/material.dart';

class PermissionManager {
  
  /// Requests all necessary permissions for the app to function
  static Future<bool> requestInitialPermissions(BuildContext context) async {
    // 1. Notification Permission (Android 13+)
    PermissionStatus notificationStatus = await Permission.notification.status;
    if (!notificationStatus.isGranted) {
      notificationStatus = await Permission.notification.request();
    }
    
    if (notificationStatus.isDenied || notificationStatus.isPermanentlyDenied) {
      if(context.mounted) _showDialog(context, "Notifications are required to alert you when automations run.");
      return false;
    }

    return true;
  }

  /// Requests Camera access (only when needed)
  static Future<bool> requestCamera(BuildContext context) async {
    var status = await Permission.camera.request();
    if (!status.isGranted) {
      if(context.mounted) _showDialog(context, "Camera access is needed for AI Text Recognition.");
      return false;
    }
    return true;
  }

  static void _showDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Permission Required"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              openAppSettings(); // Open phone settings
            },
            child: const Text("Open Settings"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
        ],
      ),
    );
  }
}

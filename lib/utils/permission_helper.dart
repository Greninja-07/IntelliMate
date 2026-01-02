import 'package:permission_handler/permission_handler.dart';

class PermissionHelper {
  static Future<void> requestRequiredPermissions() async {
    await Permission.notification.request();
  }
}

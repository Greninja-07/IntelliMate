import 'package:geolocator/geolocator.dart';
import 'package:battery_plus/battery_plus.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class SensorManager {
  final Battery _battery = Battery();
  final Connectivity _connectivity = Connectivity();

  /// 1. Check Location (Simple Radius Check)
  /// Returns true if user is within [radiusMeters] of [targetLat, targetLong]
  Future<bool> isAtLocation(double targetLat, double targetLong, {double radiusMeters = 100}) async {
    try {
      // Check permission first (Assume handled by PermissionManager in UI, but good to check)
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) return false;

      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high
      );

      double distance = Geolocator.distanceBetween(
        position.latitude, 
        position.longitude, 
        targetLat, 
        targetLong
      );

      return distance <= radiusMeters;
    } catch (e) {
      return false; // GPS failed or disabled
    }
  }

  /// 2. Check Battery Level
  /// Returns true if battery is below specific percentage
  Future<bool> isBatteryLow(int threshold) async {
    int currentLevel = await _battery.batteryLevel;
    return currentLevel <= threshold;
  }

  /// 3. Check Connectivity
  /// Returns true if connected to WiFi
  Future<bool> isWifiConnected() async {
    final List<ConnectivityResult> connectivityResult = await _connectivity.checkConnectivity();
    return connectivityResult.contains(ConnectivityResult.wifi);
  }
}

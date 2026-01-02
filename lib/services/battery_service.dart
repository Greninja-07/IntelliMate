import 'package:battery_plus/battery_plus.dart';

class BatteryService {
  final Battery _battery = Battery();

  Future<int> getBatteryLevel() async {
    return await _battery.batteryLevel;
  }

  Future<bool> isBelowThreshold(int threshold) async {
    final level = await getBatteryLevel();
    return level <= threshold;
  }
}

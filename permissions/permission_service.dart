import 'package:permission_handler/permission_handler.dart';

import 'native_bridge.dart';

enum AppPermission { usageAccess, overlay, sms, phone, notifications, battery }

class PermissionService {
  /// Without these the app cannot measure or enforce anything.
  /// SMS and SIM info are optional because manual entry is the fallback.
  static const required = [AppPermission.usageAccess, AppPermission.overlay];

  static Future<bool> isGranted(AppPermission p) {
    switch (p) {
      case AppPermission.usageAccess:
        return NativeBridge.isUsageAccessGranted();
      case AppPermission.overlay:
        return Permission.systemAlertWindow.isGranted;
      case AppPermission.sms:
        return Permission.sms.isGranted;
      case AppPermission.phone:
        return Permission.phone.isGranted;
      case AppPermission.notifications:
        return Permission.notification.isGranted;
      case AppPermission.battery:
        return Permission.ignoreBatteryOptimizations.isGranted;
    }
  }

  static Future<void> request(AppPermission p) async {
    switch (p) {
      case AppPermission.usageAccess:
        await NativeBridge.openUsageAccessSettings();
        break;
      case AppPermission.overlay:
        await Permission.systemAlertWindow.request();
        break;
      case AppPermission.sms:
        await Permission.sms.request();
        break;
      case AppPermission.phone:
        await Permission.phone.request();
        break;
      case AppPermission.notifications:
        await Permission.notification.request();
        break;
      case AppPermission.battery:
        await Permission.ignoreBatteryOptimizations.request();
        break;
    }
  }

  static Future<bool> requiredGranted() async {
    for (final p in required) {
      if (!await isGranted(p)) return false;
    }
    return true;
  }
}

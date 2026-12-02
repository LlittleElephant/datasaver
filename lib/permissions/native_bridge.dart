import 'package:flutter/services.dart';

import '../data/models.dart';

/// Calls into Kotlin (MainActivity) for things plugins don't cover.
class NativeBridge {
  static const _channel = MethodChannel('com.familydata.datasaver/native');

  static Future<bool> isUsageAccessGranted() async =>
      (await _channel.invokeMethod<bool>('isUsageAccessGranted')) ?? false;

  static Future<void> openUsageAccessSettings() =>
      _channel.invokeMethod('openUsageAccessSettings');

  /// Needed for "Allow restricted settings" on sideloaded apps.
  static Future<void> openAppInfo() => _channel.invokeMethod('openAppInfo');

  /// Active SIM cards. Empty if the phone permission isn't granted.
  static Future<List<SimInfo>> getSims() async {
    final raw = await _channel.invokeMethod<List<dynamic>>('getSims') ?? [];
    return raw.map((e) => SimInfo.fromMap(e as Map)).toList();
  }
}

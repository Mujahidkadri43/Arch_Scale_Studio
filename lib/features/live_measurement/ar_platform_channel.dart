import 'package:flutter/services.dart';

class DeviceArCapabilities {
  final bool arSupported;
  final bool hasLidar;
  final bool hasArDepth;
  final bool hasRoomPlan;
  final String activeModeLabel;

  const DeviceArCapabilities({
    required this.arSupported,
    required this.hasLidar,
    required this.hasArDepth,
    required this.hasRoomPlan,
    required this.activeModeLabel,
  });

  factory DeviceArCapabilities.fromMap(Map<dynamic, dynamic> map) {
    final hasLidar = map['hasLidar'] == true;
    final hasDepth = map['hasArDepth'] == true;
    final arSupported = map['arSupported'] == true;
    final mode = hasLidar
        ? 'LiDAR Depth (ARKit)'
        : (hasDepth
            ? 'AR Depth API'
            : (arSupported ? 'Camera-Based AR Tracking' : 'Manual Photo Fallback (AR Unsupported)'));
    return DeviceArCapabilities(
      arSupported: arSupported,
      hasLidar: hasLidar,
      hasArDepth: hasDepth,
      hasRoomPlan: map['hasRoomPlan'] == true,
      activeModeLabel: mode,
    );
  }
}

class ArPlatformChannel {
  static const _channel = MethodChannel('com.scalestudio.app/ar_bridge');

  static Future<DeviceArCapabilities> detectCapabilities() async {
    try {
      final res = await _channel.invokeMapMethod<dynamic, dynamic>('detectCapabilities');
      if (res != null) return DeviceArCapabilities.fromMap(res);
    } on MissingPluginException {
      // Fallback when running on unsupported desktop/test host
    }
    return const DeviceArCapabilities(
      arSupported: false,
      hasLidar: false,
      hasArDepth: false,
      hasRoomPlan: false,
      activeModeLabel: 'Manual Photo Fallback (No Native AR Sensor Detected)',
    );
  }

  static Future<Map<String, dynamic>> startArMeasurementSession() async {
    try {
      final res = await _channel.invokeMapMethod<String, dynamic>('startArSession');
      return res ?? {'status': 'unavailable'};
    } on MissingPluginException {
      return {'status': 'unavailable', 'reason': 'Native AR plugin unavailable on this device.'};
    }
  }
}
